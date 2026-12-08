import 'package:flutter_test/flutter_test.dart';
import 'package:urozhay/features/calendar/application/daily_plan_service.dart';
import 'package:urozhay/features/calendar/application/lunar_calendar_service.dart';
import 'package:urozhay/features/calendar/domain/garden_task.dart';
import 'package:urozhay/features/calendar/domain/lunar_day_info.dart';
import 'package:urozhay/features/calendar/domain/weather_snapshot.dart';
import 'package:urozhay/features/regions/domain/garden_region.dart';

void main() {
  const DailyPlanService service = DailyPlanService();
  const LunarCalendarService lunarService = LunarCalendarService();
  final DateTime summerDate = DateTime(2026, 6, 15);
  final LunarDayInfo lunarDay = lunarService.forDate(summerDate);

  test('добавляет полив в тёплый сухой день', () {
    final List<GardenTask> tasks = service.generate(
      date: summerDate,
      region: GardenRegions.moscow,
      lunarDay: lunarDay,
      weather: _weather(
        date: summerDate,
        temperatureMax: 26,
        temperatureMin: 14,
      ),
    );

    expect(
      tasks.where((GardenTask task) => task.type == GardenTaskType.water),
      isNotEmpty,
    );
  });

  test('отменяет полив и проверяет дренаж при сильном дожде', () {
    final List<GardenTask> tasks = service.generate(
      date: summerDate,
      region: GardenRegions.moscow,
      lunarDay: lunarDay,
      weather: _weather(
        date: summerDate,
        temperatureMax: 22,
        temperatureMin: 12,
        precipitationProbability: 90,
        precipitation: 12,
      ),
    );

    expect(
      tasks.where((GardenTask task) => task.type == GardenTaskType.water),
      isEmpty,
    );
    expect(
      tasks.any((GardenTask task) => task.id.endsWith('rain-drainage')),
      isTrue,
    );
  });

  test('ставит защиту от заморозка первым критическим делом', () {
    final List<GardenTask> tasks = service.generate(
      date: DateTime(2026, 5, 20),
      region: GardenRegions.moscow,
      lunarDay: lunarService.forDate(DateTime(2026, 5, 20)),
      weather: _weather(
        date: DateTime(2026, 5, 20),
        temperatureMax: 9,
        temperatureMin: -1,
      ),
    );

    expect(tasks.first.id, endsWith('frost-cover'));
    expect(tasks.first.priority, TaskPriority.critical);
  });

  test('региональный сдвиг меняет сезонные работы', () {
    final DateTime date = DateTime(2026, 5, 10);
    final LunarDayInfo lunar = lunarService.forDate(date);
    final List<GardenTask> central = service.generate(
      date: date,
      region: GardenRegions.moscow,
      lunarDay: lunar,
    );
    final GardenRegion krasnodar = GardenRegions.all.firstWhere(
      (GardenRegion region) => region.id == 'krasnodar',
    );
    final List<GardenTask> south = service.generate(
      date: date,
      region: krasnodar,
      lunarDay: lunar,
    );

    expect(
      central.any((GardenTask task) => task.id.endsWith('transplant-tomato')),
      isTrue,
    );
    expect(
      south.any((GardenTask task) => task.id.endsWith('prune-tomato')),
      isTrue,
    );
  });
}

WeatherSnapshot _weather({
  required DateTime date,
  required double temperatureMax,
  required double temperatureMin,
  int precipitationProbability = 10,
  double precipitation = 0,
  double wind = 3,
}) {
  return WeatherSnapshot(
    date: date,
    temperatureMaxCelsius: temperatureMax,
    temperatureMinCelsius: temperatureMin,
    description: 'Тестовая погода',
    weatherCode: 1,
    precipitationProbability: precipitationProbability,
    precipitationMillimeters: precipitation,
    windSpeedMetersPerSecond: wind,
    updatedAt: DateTime(2026, 1, 1),
    source: 'Тест',
  );
}
