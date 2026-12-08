import 'package:urozhay/features/fertilizers/domain/fertilizer.dart';
import 'package:urozhay/features/fertilizers/domain/fertilizer_schedule.dart';

class FertilizerService {
  const FertilizerService();

  List<ScheduledFertilizing> generateSchedule({
    required DateTime plantingDate,
    required List<FertilizerSchedule> schedules,
  }) {
    final DateTime localPlantingDate = DateTime(
      plantingDate.year,
      plantingDate.month,
      plantingDate.day,
    );
    final List<ScheduledFertilizing> result = schedules
        .map(
          (FertilizerSchedule schedule) => ScheduledFertilizing(
            date: localPlantingDate.add(
              Duration(days: schedule.daysAfterPlanting),
            ),
            schedule: schedule,
          ),
        )
        .toList(growable: false);

    result.sort(
      (ScheduledFertilizing first, ScheduledFertilizing second) =>
          first.date.compareTo(second.date),
    );
    return List<ScheduledFertilizing>.unmodifiable(result);
  }

  double calculateDose({
    required Fertilizer fertilizer,
    required double areaSquareMeters,
    double doseMultiplier = 1,
  }) {
    if (!areaSquareMeters.isFinite || areaSquareMeters <= 0) {
      throw ArgumentError.value(
        areaSquareMeters,
        'areaSquareMeters',
        'Площадь должна быть конечным положительным числом.',
      );
    }
    if (!doseMultiplier.isFinite || doseMultiplier <= 0) {
      throw ArgumentError.value(
        doseMultiplier,
        'doseMultiplier',
        'Коэффициент дозы должен быть конечным положительным числом.',
      );
    }

    return fertilizer.dosagePerSquareMeter * areaSquareMeters * doseMultiplier;
  }

  FertilizerCompatibility checkCompatibility(Iterable<Fertilizer> fertilizers) {
    final Map<String, Fertilizer> unique = <String, Fertilizer>{
      for (final Fertilizer fertilizer in fertilizers)
        fertilizer.id: fertilizer,
    };
    final List<Fertilizer> items = unique.values.toList(growable: false);
    final List<FertilizerConflict> conflicts = <FertilizerConflict>[];

    for (int firstIndex = 0; firstIndex < items.length; firstIndex++) {
      for (
        int secondIndex = firstIndex + 1;
        secondIndex < items.length;
        secondIndex++
      ) {
        final Fertilizer first = items[firstIndex];
        final Fertilizer second = items[secondIndex];
        final bool hasConflict =
            first.incompatibleWith.contains(second.id) ||
            second.incompatibleWith.contains(first.id);
        if (hasConflict) {
          conflicts.add(FertilizerConflict(first: first, second: second));
        }
      }
    }

    return FertilizerCompatibility(
      List<FertilizerConflict>.unmodifiable(conflicts),
    );
  }
}
