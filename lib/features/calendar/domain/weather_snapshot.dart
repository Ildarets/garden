class WeatherAlert {
  const WeatherAlert({required this.title, required this.description});

  final String title;
  final String description;
}

class WeatherSnapshot {
  const WeatherSnapshot({
    required this.date,
    required this.temperatureMaxCelsius,
    required this.temperatureMinCelsius,
    required this.description,
    required this.weatherCode,
    required this.precipitationProbability,
    required this.precipitationMillimeters,
    required this.windSpeedMetersPerSecond,
    required this.updatedAt,
    required this.source,
    this.alert,
  });

  final DateTime date;
  final double temperatureMaxCelsius;
  final double temperatureMinCelsius;
  final String description;
  final int weatherCode;
  final int precipitationProbability;
  final double precipitationMillimeters;
  final double windSpeedMetersPerSecond;
  final DateTime updatedAt;
  final String source;
  final WeatherAlert? alert;
}
