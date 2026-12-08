import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:urozhay/features/calendar/domain/weather_snapshot.dart';
import 'package:urozhay/features/regions/domain/garden_region.dart';

abstract interface class WeatherService {
  Future<WeatherSnapshot> getDailyWeather({
    required GardenRegion region,
    required DateTime date,
  });
}

class WeatherServiceException implements Exception {
  const WeatherServiceException(this.message);

  final String message;

  @override
  String toString() => message;
}

class OpenMeteoWeatherService implements WeatherService {
  OpenMeteoWeatherService(this._client);

  final http.Client _client;

  @override
  Future<WeatherSnapshot> getDailyWeather({
    required GardenRegion region,
    required DateTime date,
  }) async {
    final DateTime normalizedDate = DateTime(date.year, date.month, date.day);
    final String dateKey = _dateKey(normalizedDate);
    final Uri uri = Uri.https(
      'api.open-meteo.com',
      '/v1/forecast',
      <String, String>{
        'latitude': region.latitude.toString(),
        'longitude': region.longitude.toString(),
        'daily': <String>[
          'weather_code',
          'temperature_2m_max',
          'temperature_2m_min',
          'precipitation_probability_max',
          'precipitation_sum',
          'wind_speed_10m_max',
        ].join(','),
        'wind_speed_unit': 'ms',
        'timezone': region.timeZone,
        'start_date': dateKey,
        'end_date': dateKey,
      },
    );

    try {
      final http.Response response = await _client
          .get(
            uri,
            headers: const <String, String>{'Accept': 'application/json'},
          )
          .timeout(const Duration(seconds: 12));
      if (response.statusCode != 200) {
        throw WeatherServiceException(
          'Сервис погоды вернул код ${response.statusCode}.',
        );
      }

      final Object? decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is! Map<String, dynamic>) {
        throw const WeatherServiceException(
          'Получен некорректный ответ погоды.',
        );
      }
      final Object? dailyValue = decoded['daily'];
      if (dailyValue is! Map<String, dynamic>) {
        throw const WeatherServiceException('В ответе нет дневного прогноза.');
      }

      final int weatherCode = _firstNumber(dailyValue, 'weather_code').round();
      final double temperatureMax = _firstNumber(
        dailyValue,
        'temperature_2m_max',
      );
      final double temperatureMin = _firstNumber(
        dailyValue,
        'temperature_2m_min',
      );
      final int precipitationProbability = _firstNumber(
        dailyValue,
        'precipitation_probability_max',
        fallback: 0,
      ).round();
      final double precipitation = _firstNumber(
        dailyValue,
        'precipitation_sum',
        fallback: 0,
      );
      final double windSpeed = _firstNumber(
        dailyValue,
        'wind_speed_10m_max',
        fallback: 0,
      );

      return WeatherSnapshot(
        date: normalizedDate,
        temperatureMaxCelsius: temperatureMax,
        temperatureMinCelsius: temperatureMin,
        description: _descriptionFor(weatherCode),
        weatherCode: weatherCode,
        precipitationProbability: precipitationProbability
            .clamp(0, 100)
            .toInt(),
        precipitationMillimeters: precipitation,
        windSpeedMetersPerSecond: windSpeed,
        updatedAt: DateTime.now(),
        source: 'Open-Meteo',
        alert: _buildAlert(
          temperatureMax: temperatureMax,
          temperatureMin: temperatureMin,
          precipitation: precipitation,
          windSpeed: windSpeed,
        ),
      );
    } on TimeoutException {
      throw const WeatherServiceException('Сервис погоды не ответил вовремя.');
    } on FormatException {
      throw const WeatherServiceException(
        'Не удалось прочитать данные погоды.',
      );
    } on WeatherServiceException {
      rethrow;
    } catch (_) {
      throw const WeatherServiceException(
        'Не удалось загрузить актуальную погоду.',
      );
    }
  }

  double _firstNumber(
    Map<String, dynamic> daily,
    String key, {
    double? fallback,
  }) {
    final Object? value = daily[key];
    if (value is List<dynamic> && value.isNotEmpty && value.first is num) {
      return (value.first! as num).toDouble();
    }
    if (fallback != null) {
      return fallback;
    }
    throw WeatherServiceException('В прогнозе отсутствует поле $key.');
  }

  String _descriptionFor(int code) {
    return switch (code) {
      0 => 'Ясно',
      1 => 'Преимущественно ясно',
      2 => 'Переменная облачность',
      3 => 'Пасмурно',
      45 || 48 => 'Туман',
      51 || 53 || 55 => 'Морось',
      56 || 57 => 'Ледяная морось',
      61 || 63 || 65 => 'Дождь',
      66 || 67 => 'Ледяной дождь',
      71 || 73 || 75 || 77 => 'Снег',
      80 || 81 || 82 => 'Ливни',
      85 || 86 => 'Снегопад',
      95 || 96 || 99 => 'Гроза',
      _ => 'Погодные условия уточняются',
    };
  }

  WeatherAlert? _buildAlert({
    required double temperatureMax,
    required double temperatureMin,
    required double precipitation,
    required double windSpeed,
  }) {
    if (temperatureMin <= 2) {
      return WeatherAlert(
        title: temperatureMin <= 0
            ? 'Ожидаются заморозки'
            : 'Холодная ночь: +${temperatureMin.round()}°',
        description: 'Укройте рассаду и теплолюбивые культуры до вечера.',
      );
    }
    if (temperatureMax >= 30) {
      return const WeatherAlert(
        title: 'Жаркая погода',
        description: 'Поливайте утром и притените чувствительные растения.',
      );
    }
    if (windSpeed >= 15) {
      return const WeatherAlert(
        title: 'Сильный ветер',
        description: 'Закрепите опоры, теплицу и укрывной материал.',
      );
    }
    if (precipitation >= 15) {
      return const WeatherAlert(
        title: 'Ожидаются сильные осадки',
        description: 'Отложите полив и проверьте отвод воды с грядок.',
      );
    }
    return null;
  }

  String _dateKey(DateTime date) {
    return '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }
}
