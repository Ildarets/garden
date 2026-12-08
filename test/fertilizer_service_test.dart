import 'package:flutter_test/flutter_test.dart';
import 'package:urozhay/features/fertilizers/application/fertilizer_service.dart';
import 'package:urozhay/features/fertilizers/domain/fertilizer.dart';
import 'package:urozhay/features/fertilizers/domain/fertilizer_schedule.dart';

void main() {
  const FertilizerService service = FertilizerService();
  const Fertilizer baseFertilizer = Fertilizer(
    id: 'balanced',
    name: 'Сбалансированное удобрение',
    type: FertilizerType.mineral,
    npkRatio: NpkRatio(nitrogen: 10, phosphorus: 10, potassium: 10),
    applicationMethods: <FertilizerApplicationMethod>{
      FertilizerApplicationMethod.root,
    },
    dosagePerSquareMeter: 20,
    safetyNotes: 'Работать в перчатках.',
  );

  group('FertilizerService.generateSchedule', () {
    test('строит и сортирует график от даты посадки', () {
      const List<FertilizerSchedule> schedules = <FertilizerSchedule>[
        FertilizerSchedule(
          id: 'second',
          plantId: 'tomato',
          growthPhase: 'flowering',
          daysAfterPlanting: 20,
          fertilizerId: 'balanced',
          doseMultiplier: 1,
          applicationMethod: FertilizerApplicationMethod.root,
          note: 'Вторая подкормка',
        ),
        FertilizerSchedule(
          id: 'first',
          plantId: 'tomato',
          growthPhase: 'seedling',
          daysAfterPlanting: 7,
          fertilizerId: 'balanced',
          doseMultiplier: 0.5,
          applicationMethod: FertilizerApplicationMethod.root,
          note: 'Первая подкормка',
        ),
      ];

      final List<ScheduledFertilizing> result = service.generateSchedule(
        plantingDate: DateTime(2026, 5, 1, 18, 30),
        schedules: schedules,
      );

      expect(
        result.map((ScheduledFertilizing item) => item.schedule.id),
        <String>['first', 'second'],
      );
      expect(result.first.date, DateTime(2026, 5, 8));
      expect(result.last.date, DateTime(2026, 5, 21));
    });
  });

  group('FertilizerService.calculateDose', () {
    test('учитывает площадь и коэффициент фазы', () {
      final double grams = service.calculateDose(
        fertilizer: baseFertilizer,
        areaSquareMeters: 6,
        doseMultiplier: 0.75,
      );

      expect(grams, 90);
    });

    test('отклоняет нулевую площадь', () {
      expect(
        () => service.calculateDose(
          fertilizer: baseFertilizer,
          areaSquareMeters: 0,
        ),
        throwsArgumentError,
      );
    });
  });

  group('FertilizerService.checkCompatibility', () {
    test('находит односторонне объявленный конфликт', () {
      const Fertilizer calcium = Fertilizer(
        id: 'calcium',
        name: 'Кальциевая селитра',
        type: FertilizerType.mineral,
        npkRatio: NpkRatio(nitrogen: 15.5, phosphorus: 0, potassium: 0),
        applicationMethods: <FertilizerApplicationMethod>{
          FertilizerApplicationMethod.root,
        },
        dosagePerSquareMeter: 10,
        safetyNotes: 'Не смешивать с фосфатами.',
        incompatibleWith: <String>{'phosphate'},
      );
      const Fertilizer phosphate = Fertilizer(
        id: 'phosphate',
        name: 'Монофосфат калия',
        type: FertilizerType.mineral,
        npkRatio: NpkRatio(nitrogen: 0, phosphorus: 50, potassium: 33),
        applicationMethods: <FertilizerApplicationMethod>{
          FertilizerApplicationMethod.root,
        },
        dosagePerSquareMeter: 5,
        safetyNotes: 'Соблюдать дозировку.',
      );

      final FertilizerCompatibility result = service.checkCompatibility(
        <Fertilizer>[phosphate, calcium],
      );

      expect(result.isCompatible, isFalse);
      expect(result.conflicts, hasLength(1));
    });
  });
}
