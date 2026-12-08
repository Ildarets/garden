import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:urozhay/features/calendar/domain/weather_snapshot.dart';
import 'package:urozhay/features/regions/domain/garden_region.dart';
import 'package:urozhay/features/weather/application/open_meteo_weather_service.dart';

void main() {
  test('загружает и преобразует дневной прогноз Open-Meteo', () async {
    late Uri requestedUri;
    final MockClient client = MockClient((http.Request request) async {
      requestedUri = request.url;
      return http.Response(
        '''
        {
          "daily": {
            "time": ["2026-06-15"],
            "weather_code": [61],
            "temperature_2m_max": [24.4],
            "temperature_2m_min": [12.1],
            "precipitation_probability_max": [80],
            "precipitation_sum": [6.5],
            "wind_speed_10m_max": [9.2]
          }
        }
        ''',
        200,
        headers: const <String, String>{'content-type': 'application/json'},
      );
    });
    final OpenMeteoWeatherService service = OpenMeteoWeatherService(client);

    final WeatherSnapshot result = await service.getDailyWeather(
      region: GardenRegions.moscow,
      date: DateTime(2026, 6, 15),
    );

    expect(requestedUri.host, 'api.open-meteo.com');
    expect(requestedUri.queryParameters['start_date'], '2026-06-15');
    expect(requestedUri.queryParameters['timezone'], 'Europe/Moscow');
    expect(requestedUri.queryParameters['wind_speed_unit'], 'ms');
    expect(result.temperatureMaxCelsius, 24.4);
    expect(result.temperatureMinCelsius, 12.1);
    expect(result.precipitationProbability, 80);
    expect(result.precipitationMillimeters, 6.5);
    expect(result.windSpeedMetersPerSecond, 9.2);
    expect(result.description, 'Дождь');
    expect(result.source, 'Open-Meteo');
  });

  test('сообщает об ошибке внешнего сервиса', () async {
    final MockClient client = MockClient(
      (http.Request request) async => http.Response('Unavailable', 503),
    );
    final OpenMeteoWeatherService service = OpenMeteoWeatherService(client);

    expect(
      () => service.getDailyWeather(
        region: GardenRegions.moscow,
        date: DateTime(2026, 6, 15),
      ),
      throwsA(isA<WeatherServiceException>()),
    );
  });
}
