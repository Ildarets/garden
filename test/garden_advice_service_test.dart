import 'package:flutter_test/flutter_test.dart';
import 'package:urozhay/features/advice/application/garden_advice_service.dart';
import 'package:urozhay/features/advice/domain/garden_advice.dart';
import 'package:urozhay/features/calendar/domain/weather_snapshot.dart';
import 'package:urozhay/features/regions/domain/garden_region.dart';

void main() {
  const GardenAdviceService service = GardenAdviceService();

  test('ставит срочный погодный совет первым', () {
    final List<GardenAdvice> advices = service.generate(
      date: DateTime(2026, 5, 20),
      region: GardenRegions.moscow,
      weather: _weather(
        date: DateTime(2026, 5, 20),
        temperatureMax: 8,
        temperatureMin: -1,
      ),
    );

    expect(advices.first.id, 'weather-frost');
    expect(advices.first.isUrgent, isTrue);
  });

  test('всегда показывает безопасный совет по защите растений', () {
    final List<GardenAdvice> advices = service.generate(
      date: DateTime(2026, 12, 6),
      region: GardenRegions.moscow,
    );

    expect(
      advices.any((GardenAdvice advice) => advice.id == 'plant-protection-ipm'),
      isTrue,
    );
  });

  test('меняет сезонный совет по месяцу', () {
    final List<GardenAdvice> spring = service.generate(
      date: DateTime(2026, 4, 15),
      region: GardenRegions.moscow,
    );
    final List<GardenAdvice> summer = service.generate(
      date: DateTime(2026, 7, 15),
      region: GardenRegions.moscow,
    );

    expect(
      spring.any((GardenAdvice advice) => advice.id == 'season-spring'),
      isTrue,
    );
    expect(
      summer.any((GardenAdvice advice) => advice.id == 'season-summer'),
      isTrue,
    );
  });

  test('учитывает региональный сдвиг сезона', () {
    final GardenRegion nizhnyNovgorod = GardenRegions.all.firstWhere(
      (GardenRegion region) => region.id == 'nizhny-novgorod',
    );
    final DateTime date = DateTime(2026, 6, 5);

    final List<GardenAdvice> moscow = service.generate(
      date: date,
      region: GardenRegions.moscow,
    );
    final List<GardenAdvice> nizhny = service.generate(
      date: date,
      region: nizhnyNovgorod,
    );

    expect(
      moscow.any((GardenAdvice advice) => advice.id == 'season-summer'),
      isTrue,
    );
    expect(
      nizhny.any((GardenAdvice advice) => advice.id == 'season-spring'),
      isTrue,
    );
  });

  test('каждый совет содержит проверяемый источник', () {
    final List<GardenAdvice> advices = service.generate(
      date: DateTime(2026, 7, 15),
      region: GardenRegions.moscow,
      weather: _weather(
        date: DateTime(2026, 7, 15),
        temperatureMax: 32,
        temperatureMin: 18,
      ),
    );

    for (final GardenAdvice advice in advices) {
      expect(advice.sourceName, isNotEmpty);
      expect(advice.sourceUrl, startsWith('https://'));
    }
  });
}

WeatherSnapshot _weather({
  required DateTime date,
  required double temperatureMax,
  required double temperatureMin,
}) {
  return WeatherSnapshot(
    date: date,
    temperatureMaxCelsius: temperatureMax,
    temperatureMinCelsius: temperatureMin,
    description: 'Тестовая погода',
    weatherCode: 1,
    precipitationProbability: 10,
    precipitationMillimeters: 0,
    windSpeedMetersPerSecond: 3,
    updatedAt: DateTime(2026, 1, 1),
    source: 'Тест',
  );
}
