import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:urozhay/app/app.dart';
import 'package:urozhay/features/advice/presentation/garden_advice_section.dart';
import 'package:urozhay/features/calendar/domain/weather_snapshot.dart';
import 'package:urozhay/features/fertilizers/presentation/fertilizer_advice_card.dart';
import 'package:urozhay/features/regions/domain/garden_region.dart';
import 'package:urozhay/features/today/application/today_controller.dart';
import 'package:urozhay/features/weather/application/open_meteo_weather_service.dart';

void main() {
  testWidgets('экран показывает актуальную погоду и отмечает задачу', (
    WidgetTester tester,
  ) async {
    final _FakeWeatherService weather = _FakeWeatherService();
    await tester.pumpWidget(_testApp(weather));
    await tester.pumpAndSettle();

    expect(find.text('План на день'), findsOneWidget);
    expect(find.text('Москва и Московская область'), findsOneWidget);
    expect(find.text('Open-Meteo · тест'), findsOneWidget);

    final DateTime now = DateTime.now();
    final String dateKey =
        '${now.year.toString().padLeft(4, '0')}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
    final Finder firstTaskCheckbox = find.byKey(
      ValueKey<String>('task-checkbox-moscow-$dateKey-daily-inspection'),
    );
    await tester.scrollUntilVisible(firstTaskCheckbox, 300);
    await tester.pumpAndSettle();

    final Checkbox firstCheckbox = tester.widget<Checkbox>(firstTaskCheckbox);
    expect(firstCheckbox.value, isFalse);
    await tester.tap(firstTaskCheckbox);
    await tester.pump();
    expect(tester.widget<Checkbox>(firstTaskCheckbox).value, isTrue);
  });

  testWidgets('смена даты и региона запрашивает новый прогноз', (
    WidgetTester tester,
  ) async {
    final _FakeWeatherService weather = _FakeWeatherService();
    await tester.pumpWidget(_testApp(weather));
    await tester.pumpAndSettle();
    final DateTime firstDate = weather.requests.last.date;

    await tester.tap(find.byKey(const ValueKey<String>('next-day')));
    await tester.pumpAndSettle();
    expect(weather.requests.last.date, firstDate.add(const Duration(days: 1)));

    await tester.tap(find.byKey(const ValueKey<String>('region-picker')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey<String>('region-search')),
      'Нижегородская',
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey<String>('region-nizhny-novgorod')),
    );
    await tester.pumpAndSettle();

    expect(weather.requests.last.region.id, 'nizhny-novgorod');
    expect(find.text('Нижегородская область'), findsOneWidget);
  });

  testWidgets('показывает проверенные советы и их источник', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_testApp(_FakeWeatherService()));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.byType(GardenAdviceSection), 400);
    await tester.pumpAndSettle();

    expect(find.text('Советы дня'), findsOneWidget);
    expect(find.textContaining('Источник: EPA'), findsOneWidget);
  });

  testWidgets('карточка меняет диагноз по выбранному симптому', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_testApp(_FakeWeatherService()));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.byType(FertilizerAdviceCard), 400);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Листья стали фиолетовыми').last);
    await tester.pumpAndSettle();

    expect(find.textContaining('дефицит фосфора'), findsOneWidget);
  });
}

Widget _testApp(_FakeWeatherService weather) {
  return ProviderScope(
    overrides: <Override>[weatherServiceProvider.overrideWithValue(weather)],
    child: const UrozhayApp(locale: Locale('ru')),
  );
}

class _WeatherRequest {
  const _WeatherRequest({required this.region, required this.date});

  final GardenRegion region;
  final DateTime date;
}

class _FakeWeatherService implements WeatherService {
  final List<_WeatherRequest> requests = <_WeatherRequest>[];

  @override
  Future<WeatherSnapshot> getDailyWeather({
    required GardenRegion region,
    required DateTime date,
  }) async {
    requests.add(_WeatherRequest(region: region, date: date));
    return WeatherSnapshot(
      date: date,
      temperatureMaxCelsius: 22,
      temperatureMinCelsius: 11,
      description: 'Переменная облачность',
      weatherCode: 2,
      precipitationProbability: 20,
      precipitationMillimeters: 0.3,
      windSpeedMetersPerSecond: 3.5,
      updatedAt: DateTime(2026, 1, 1),
      source: 'Open-Meteo · тест',
    );
  }
}
