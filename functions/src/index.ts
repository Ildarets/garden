import {initializeApp} from "firebase-admin/app";
import {
  DocumentData,
  DocumentReference,
  FieldValue,
  Firestore,
  Timestamp,
  getFirestore,
} from "firebase-admin/firestore";
import {getMessaging} from "firebase-admin/messaging";
import {logger} from "firebase-functions";
import {onSchedule} from "firebase-functions/v2/scheduler";

import {
  addDaysToDateKey,
  dateKeyInTimeZone,
  dateKeyToUtcDate,
} from "./date";

initializeApp();

const db = getFirestore();
const CRON_TIME_ZONE = "Europe/Moscow";
const READ_CHUNK_SIZE = 250;
const WRITE_BATCH_SIZE = 400;
const FCM_BATCH_SIZE = 500;

interface FertilizerScheduleEntry {
  id: string;
  phase: string;
  days_after_planting: number;
  fertilizer_id: string;
  dose_multiplier: number;
  method: "root" | "foliar";
  note: string;
}

interface PlantingData {
  uid: string;
  plant_id: string;
  planting_date: string;
  active: boolean;
  next_fertilizer_on: string | null;
}

interface PlantData {
  name: Record<string, string>;
  fertilizer_schedule: FertilizerScheduleEntry[];
}

interface TaskCandidate {
  id: string;
  uid: string;
  plantName: string;
  data: DocumentData;
}

interface WriteOperation {
  ref: DocumentReference<DocumentData>;
  data: DocumentData;
  merge: boolean;
}

export const generateDailyFertilizerTasks = onSchedule(
  {
    schedule: "0 5 * * *",
    timeZone: CRON_TIME_ZONE,
    region: "europe-west1",
    retryCount: 3,
    memory: "512MiB",
    timeoutSeconds: 540,
  },
  async () => {
    const todayKey = dateKeyInTimeZone(new Date(), CRON_TIME_ZONE);
    const plantingSnapshot = await db
      .collectionGroup("plantings")
      .where("active", "==", true)
      .where("next_fertilizer_on", "<=", todayKey)
      .get();

    if (plantingSnapshot.empty) {
      logger.info("Посадок с подкормкой на сегодня нет.", {todayKey});
      return;
    }

    const plantIds = new Set<string>();
    for (const document of plantingSnapshot.docs) {
      const planting = document.data() as PlantingData;
      plantIds.add(planting.plant_id);
    }

    const plants = await loadPlants(db, plantIds);
    const candidates = new Map<string, TaskCandidate>();
    const plantingUpdates: WriteOperation[] = [];

    for (const plantingDocument of plantingSnapshot.docs) {
      const planting = plantingDocument.data() as PlantingData;
      const plant = plants.get(planting.plant_id);
      if (!plant) {
        logger.error("Не найден справочник культуры.", {
          plantingId: plantingDocument.id,
          plantId: planting.plant_id,
        });
        continue;
      }

      const schedule = normalizeSchedule(plant.fertilizer_schedule);
      const dueEntries = schedule
        .map((entry) => ({
          entry,
          plannedDate: addDaysToDateKey(
            planting.planting_date,
            entry.days_after_planting,
          ),
        }))
        .filter(({plannedDate}) => plannedDate <= todayKey);

      for (const {entry, plannedDate} of dueEntries) {
        const taskId = [
          planting.uid,
          plantingDocument.id,
          "fertilize",
          entry.id,
          plannedDate,
        ].join("_");
        const plantName = plant.name.ru ?? plant.name.en ?? planting.plant_id;
        candidates.set(taskId, {
          id: taskId,
          uid: planting.uid,
          plantName,
          data: {
            uid: planting.uid,
            planting_id: plantingDocument.id,
            plant_id: planting.plant_id,
            date: Timestamp.fromDate(dateKeyToUtcDate(todayKey)),
            date_key: todayKey,
            type: "fertilize",
            description: entry.note || `Подкормить: ${plantName}`,
            lunar_status: null,
            priority: "high",
            priority_rank: 2,
            fertilizer_ref: entry.fertilizer_id,
            schedule_entry_id: entry.id,
            completed_at: null,
            rescheduled_from: plannedDate < todayKey ? plannedDate : null,
            source: "system",
            created_at: FieldValue.serverTimestamp(),
            updated_at: FieldValue.serverTimestamp(),
          },
        });
      }

      const nextDate = nextFertilizerDate(
        planting.planting_date,
        schedule,
        todayKey,
      );
      plantingUpdates.push({
        ref: plantingDocument.ref,
        data: {
          next_fertilizer_on: nextDate,
          updated_at: FieldValue.serverTimestamp(),
        },
        merge: true,
      });
    }

    const newCandidates = await withoutExistingTasks(
      db,
      [...candidates.values()],
    );
    const taskWrites: WriteOperation[] = newCandidates.map((candidate) => ({
      ref: db.collection("tasks").doc(candidate.id),
      data: candidate.data,
      merge: true,
    }));
    await commitWrites(db, [...taskWrites, ...plantingUpdates]);
    await sendFertilizerNotifications(db, newCandidates, todayKey);

    logger.info("Ежедневные задачи подкормки обработаны.", {
      todayKey,
      duePlantings: plantingSnapshot.size,
      generatedTasks: newCandidates.length,
    });
  },
);

async function loadPlants(
  firestore: Firestore,
  ids: Set<string>,
): Promise<Map<string, PlantData>> {
  const references = [...ids].map((id) => firestore.collection("plants").doc(id));
  const result = new Map<string, PlantData>();

  for (const group of chunk(references, READ_CHUNK_SIZE)) {
    const snapshots = await firestore.getAll(...group);
    for (const snapshot of snapshots) {
      if (snapshot.exists) {
        result.set(snapshot.id, snapshot.data() as PlantData);
      }
    }
  }
  return result;
}

function normalizeSchedule(
  source: FertilizerScheduleEntry[] | undefined,
): FertilizerScheduleEntry[] {
  if (!Array.isArray(source)) {
    return [];
  }
  return source
    .filter(
      (entry) =>
        typeof entry.id === "string" &&
        Number.isInteger(entry.days_after_planting) &&
        entry.days_after_planting >= 0 &&
        typeof entry.fertilizer_id === "string",
    )
    .sort((first, second) => first.days_after_planting - second.days_after_planting);
}

function nextFertilizerDate(
  plantingDate: string,
  schedule: FertilizerScheduleEntry[],
  currentDate: string,
): string | null {
  for (const entry of schedule) {
    const plannedDate = addDaysToDateKey(
      plantingDate,
      entry.days_after_planting,
    );
    if (plannedDate > currentDate) {
      return plannedDate;
    }
  }
  return null;
}

async function withoutExistingTasks(
  firestore: Firestore,
  candidates: TaskCandidate[],
): Promise<TaskCandidate[]> {
  const missing: TaskCandidate[] = [];
  for (const group of chunk(candidates, READ_CHUNK_SIZE)) {
    const references = group.map((candidate) =>
      firestore.collection("tasks").doc(candidate.id),
    );
    const snapshots = await firestore.getAll(...references);
    snapshots.forEach((snapshot, index) => {
      const candidate = group[index];
      if (!snapshot.exists && candidate) {
        missing.push(candidate);
      }
    });
  }
  return missing;
}

async function commitWrites(
  firestore: Firestore,
  operations: WriteOperation[],
): Promise<void> {
  for (const group of chunk(operations, WRITE_BATCH_SIZE)) {
    const batch = firestore.batch();
    for (const operation of group) {
      batch.set(operation.ref, operation.data, {merge: operation.merge});
    }
    await batch.commit();
  }
}

async function sendFertilizerNotifications(
  firestore: Firestore,
  candidates: TaskCandidate[],
  todayKey: string,
): Promise<void> {
  const byUser = new Map<string, TaskCandidate[]>();
  for (const candidate of candidates) {
    const userTasks = byUser.get(candidate.uid) ?? [];
    userTasks.push(candidate);
    byUser.set(candidate.uid, userTasks);
  }

  for (const [uid, userTasks] of byUser) {
    const devices = await firestore
      .collection("users")
      .doc(uid)
      .collection("devices")
      .where("notifications_enabled", "==", true)
      .get();
    const tokenDocuments = devices.docs.filter(
      (document) => typeof document.data().token === "string",
    );
    const body = userTasks.length === 1
      ? `Сегодня по графику: ${userTasks[0]?.plantName ?? "подкормка"}.`
      : `На сегодня запланировано подкормок: ${userTasks.length}.`;

    for (const group of chunk(tokenDocuments, FCM_BATCH_SIZE)) {
      const response = await getMessaging().sendEachForMulticast({
        tokens: group.map((document) => document.data().token as string),
        notification: {
          title: "Пора подкормить растения",
          body,
        },
        data: {
          type: "fertilizer",
          date_key: todayKey,
        },
        android: {
          priority: "high",
          notification: {channelId: "garden_tasks"},
        },
        apns: {
          payload: {aps: {sound: "default"}},
        },
      });

      const invalidReferences: DocumentReference<DocumentData>[] = [];
      response.responses.forEach((item, index) => {
        const code = item.error?.code;
        if (
          code === "messaging/registration-token-not-registered" ||
          code === "messaging/invalid-registration-token"
        ) {
          const document = group[index];
          if (document) {
            invalidReferences.push(document.ref);
          }
        }
      });
      await deleteDocuments(firestore, invalidReferences);
    }
  }
}

async function deleteDocuments(
  firestore: Firestore,
  references: DocumentReference<DocumentData>[],
): Promise<void> {
  for (const group of chunk(references, WRITE_BATCH_SIZE)) {
    const batch = firestore.batch();
    for (const reference of group) {
      batch.delete(reference);
    }
    await batch.commit();
  }
}

function chunk<T>(items: T[], size: number): T[][] {
  const result: T[][] = [];
  for (let index = 0; index < items.length; index += size) {
    result.push(items.slice(index, index + size));
  }
  return result;
}

