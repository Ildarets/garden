const DATE_KEY_PATTERN = /^\d{4}-\d{2}-\d{2}$/;

export function addDaysToDateKey(dateKey: string, days: number): string {
  if (!DATE_KEY_PATTERN.test(dateKey)) {
    throw new Error(`Некорректная календарная дата: ${dateKey}`);
  }
  if (!Number.isInteger(days)) {
    throw new Error("Смещение даты должно быть целым числом.");
  }

  const [yearText, monthText, dayText] = dateKey.split("-");
  const year = Number(yearText);
  const month = Number(monthText);
  const day = Number(dayText);
  const source = new Date(Date.UTC(year, month - 1, day));

  // Повторная проверка не позволяет JavaScript нормализовать 31 февраля.
  if (
    source.getUTCFullYear() !== year ||
    source.getUTCMonth() !== month - 1 ||
    source.getUTCDate() !== day
  ) {
    throw new Error(`Несуществующая календарная дата: ${dateKey}`);
  }

  source.setUTCDate(source.getUTCDate() + days);
  return source.toISOString().slice(0, 10);
}

export function dateKeyInTimeZone(
  date: Date,
  timeZone: string,
): string {
  const parts = new Intl.DateTimeFormat("en-CA", {
    timeZone,
    year: "numeric",
    month: "2-digit",
    day: "2-digit",
  }).formatToParts(date);
  const values = Object.fromEntries(
    parts.map((part) => [part.type, part.value]),
  );
  return `${values.year}-${values.month}-${values.day}`;
}

export function dateKeyToUtcDate(dateKey: string): Date {
  if (!DATE_KEY_PATTERN.test(dateKey)) {
    throw new Error(`Некорректная календарная дата: ${dateKey}`);
  }
  const result = new Date(`${dateKey}T00:00:00.000Z`);
  if (Number.isNaN(result.getTime()) || result.toISOString().slice(0, 10) !== dateKey) {
    throw new Error(`Несуществующая календарная дата: ${dateKey}`);
  }
  return result;
}

