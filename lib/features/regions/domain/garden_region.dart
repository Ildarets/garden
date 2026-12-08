import 'package:material_ui/material_ui.dart';

class GardenRegion {
  const GardenRegion({
    required this.id,
    required this.nameRu,
    required this.nameEn,
    required this.latitude,
    required this.longitude,
    required this.timeZone,
    required this.seasonShiftDays,
  });

  final String id;
  final String nameRu;
  final String nameEn;
  final double latitude;
  final double longitude;
  final String timeZone;

  /// Сдвиг сезонных работ относительно средней полосы России.
  final int seasonShiftDays;

  String localizedName(Locale locale) {
    return locale.languageCode == 'ru' ? nameRu : nameEn;
  }
}

abstract final class GardenRegions {
  static const GardenRegion moscow = GardenRegion(
    id: 'moscow',
    nameRu: 'Москва и Московская область',
    nameEn: 'Moscow and Moscow Region',
    latitude: 55.7558,
    longitude: 37.6173,
    timeZone: 'Europe/Moscow',
    seasonShiftDays: 0,
  );

  static const List<GardenRegion> all = <GardenRegion>[
    moscow,
    GardenRegion(
      id: 'saint-petersburg',
      nameRu: 'Санкт-Петербург и Ленинградская область',
      nameEn: 'Saint Petersburg and Leningrad Region',
      latitude: 59.9343,
      longitude: 30.3351,
      timeZone: 'Europe/Moscow',
      seasonShiftDays: 14,
    ),
    GardenRegion(
      id: 'kaliningrad',
      nameRu: 'Калининградская область',
      nameEn: 'Kaliningrad Region',
      latitude: 54.7104,
      longitude: 20.4522,
      timeZone: 'Europe/Kaliningrad',
      seasonShiftDays: 3,
    ),
    GardenRegion(
      id: 'krasnodar',
      nameRu: 'Краснодарский край',
      nameEn: 'Krasnodar Region',
      latitude: 45.0355,
      longitude: 38.9753,
      timeZone: 'Europe/Moscow',
      seasonShiftDays: -28,
    ),
    GardenRegion(
      id: 'rostov',
      nameRu: 'Ростовская область',
      nameEn: 'Rostov Region',
      latitude: 47.2357,
      longitude: 39.7015,
      timeZone: 'Europe/Moscow',
      seasonShiftDays: -21,
    ),
    GardenRegion(
      id: 'stavropol',
      nameRu: 'Ставропольский край',
      nameEn: 'Stavropol Region',
      latitude: 45.0428,
      longitude: 41.9734,
      timeZone: 'Europe/Moscow',
      seasonShiftDays: -20,
    ),
    GardenRegion(
      id: 'tatarstan',
      nameRu: 'Республика Татарстан',
      nameEn: 'Republic of Tatarstan',
      latitude: 55.7963,
      longitude: 49.1088,
      timeZone: 'Europe/Moscow',
      seasonShiftDays: 5,
    ),
    GardenRegion(
      id: 'nizhny-novgorod',
      nameRu: 'Нижегородская область',
      nameEn: 'Nizhny Novgorod Region',
      latitude: 56.2965,
      longitude: 43.9361,
      timeZone: 'Europe/Moscow',
      seasonShiftDays: 7,
    ),
    GardenRegion(
      id: 'bashkortostan',
      nameRu: 'Республика Башкортостан',
      nameEn: 'Republic of Bashkortostan',
      latitude: 54.7388,
      longitude: 55.9721,
      timeZone: 'Asia/Yekaterinburg',
      seasonShiftDays: 9,
    ),
    GardenRegion(
      id: 'sverdlovsk',
      nameRu: 'Свердловская область',
      nameEn: 'Sverdlovsk Region',
      latitude: 56.8389,
      longitude: 60.6057,
      timeZone: 'Asia/Yekaterinburg',
      seasonShiftDays: 16,
    ),
    GardenRegion(
      id: 'perm',
      nameRu: 'Пермский край',
      nameEn: 'Perm Region',
      latitude: 58.0105,
      longitude: 56.2502,
      timeZone: 'Asia/Yekaterinburg',
      seasonShiftDays: 18,
    ),
    GardenRegion(
      id: 'novosibirsk',
      nameRu: 'Новосибирская область',
      nameEn: 'Novosibirsk Region',
      latitude: 55.0084,
      longitude: 82.9357,
      timeZone: 'Asia/Novosibirsk',
      seasonShiftDays: 20,
    ),
    GardenRegion(
      id: 'omsk',
      nameRu: 'Омская область',
      nameEn: 'Omsk Region',
      latitude: 54.9885,
      longitude: 73.3242,
      timeZone: 'Asia/Omsk',
      seasonShiftDays: 18,
    ),
    GardenRegion(
      id: 'krasnoyarsk',
      nameRu: 'Красноярский край',
      nameEn: 'Krasnoyarsk Region',
      latitude: 56.0153,
      longitude: 92.8932,
      timeZone: 'Asia/Krasnoyarsk',
      seasonShiftDays: 22,
    ),
    GardenRegion(
      id: 'irkutsk',
      nameRu: 'Иркутская область',
      nameEn: 'Irkutsk Region',
      latitude: 52.2869,
      longitude: 104.3050,
      timeZone: 'Asia/Irkutsk',
      seasonShiftDays: 21,
    ),
    GardenRegion(
      id: 'primorsky',
      nameRu: 'Приморский край',
      nameEn: 'Primorsky Region',
      latitude: 43.1155,
      longitude: 131.8855,
      timeZone: 'Asia/Vladivostok',
      seasonShiftDays: 14,
    ),
  ];
}
