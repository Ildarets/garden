import 'package:urozhay/features/advice/domain/garden_advice.dart';
import 'package:urozhay/features/calendar/domain/weather_snapshot.dart';
import 'package:urozhay/features/regions/domain/garden_region.dart';

class GardenAdviceService {
  const GardenAdviceService();

  static const String _umnWateringUrl =
      'https://extension.umn.edu/planting-and-growing-guides/'
      'watering-vegetable-garden';
  static const String _umnMulchingUrl =
      'https://extension.umn.edu/yard-and-garden-news/mulching-garden';
  static const String _umnCompostingUrl =
      'https://extension.umn.edu/managing-soil-and-nutrients/'
      'composting-home-gardens';
  static const String _epaIpmUrl =
      'https://www.epa.gov/safepestcontrol/'
      'integrated-pest-management-ipm-principles';
  static const String _rhsHardeningUrl =
      'https://www.rhs.org.uk/prevention-protection/'
      'hardening-off-tender-plants';

  List<GardenAdvice> generate({
    required DateTime date,
    required GardenRegion region,
    WeatherSnapshot? weather,
  }) {
    final DateTime day = DateTime(date.year, date.month, date.day);
    final DateTime seasonalDay = day.subtract(
      Duration(days: region.seasonShiftDays),
    );
    final List<GardenAdvice> result = <GardenAdvice>[
      if (weather != null) ..._weatherAdvice(weather),
      _seasonalAdvice(seasonalDay.month),
      _ipmAdvice,
      _soilAdvice(seasonalDay.month),
      if (seasonalDay.month >= 4 && seasonalDay.month <= 9) _wateringAdvice,
    ];

    return List<GardenAdvice>.unmodifiable(result);
  }

  List<GardenAdvice> _weatherAdvice(WeatherSnapshot weather) {
    final List<GardenAdvice> result = <GardenAdvice>[];

    if (weather.temperatureMinCelsius <= 2) {
      result.add(
        const GardenAdvice(
          id: 'weather-frost',
          category: GardenAdviceCategory.weather,
          title: 'Защитите растения от заморозка',
          description:
              'До вечера укройте теплолюбивые культуры дышащим материалом. '
              'Не кладите плёнку прямо на листья и снимите укрытие после '
              'повышения температуры.',
          sourceName: 'RHS',
          sourceUrl: _rhsHardeningUrl,
          isUrgent: true,
        ),
      );
    }
    if (weather.temperatureMaxCelsius >= 30) {
      result.add(
        const GardenAdvice(
          id: 'weather-heat',
          category: GardenAdviceCategory.watering,
          title: 'Поливайте утром и проверяйте глубину увлажнения',
          description:
              'В жару поливайте реже, но глубоко, направляя воду к почве, '
              'а не на листья. Перед поливом проверьте влажность на глубине '
              'корней.',
          sourceName: 'University of Minnesota Extension',
          sourceUrl: _umnWateringUrl,
          isUrgent: true,
        ),
      );
    }
    final bool heavyRain =
        weather.precipitationMillimeters >= 5 ||
        weather.precipitationProbability >= 75;
    if (heavyRain) {
      result.add(
        const GardenAdvice(
          id: 'weather-rain',
          category: GardenAdviceCategory.soil,
          title: 'Отложите работы по мокрой почве',
          description:
              'Не перекапывайте и не уплотняйте переувлажнённые грядки. '
              'Проверьте отвод воды и вернитесь к обработке, когда почва '
              'перестанет липнуть к инструменту.',
          sourceName: 'University of Minnesota Extension',
          sourceUrl: _umnMulchingUrl,
          isUrgent: true,
        ),
      );
    }
    if (weather.windSpeedMetersPerSecond >= 12) {
      result.add(
        const GardenAdvice(
          id: 'weather-wind',
          category: GardenAdviceCategory.weather,
          title: 'Закрепите опоры и укрытия',
          description:
              'Проверьте подвязки, дуги и края укрывного материала. '
              'Обработки распылением перенесите: ветер ухудшает точность '
              'нанесения и повышает риск сноса препарата.',
          sourceName: 'EPA',
          sourceUrl: _epaIpmUrl,
          isUrgent: true,
        ),
      );
    }

    return result;
  }

  GardenAdvice _seasonalAdvice(int month) {
    if (month == 12 || month <= 2) {
      return const GardenAdvice(
        id: 'season-winter',
        category: GardenAdviceCategory.seasonal,
        title: 'Проверьте зимнюю защиту сада',
        description:
            'После снегопада аккуратно снимайте тяжёлый мокрый снег с ветвей '
            'и проверяйте, не оголилась ли мульча у многолетников.',
        sourceName: 'RHS',
        sourceUrl: _rhsHardeningUrl,
      );
    }
    if (month >= 3 && month <= 5) {
      return const GardenAdvice(
        id: 'season-spring',
        category: GardenAdviceCategory.seasonal,
        title: 'Закаляйте рассаду постепенно',
        description:
            'Начинайте с короткого пребывания в защищённом месте, затем '
            'постепенно увеличивайте время на улице. Не высаживайте рассаду '
            'сразу после тёплого помещения.',
        sourceName: 'RHS',
        sourceUrl: _rhsHardeningUrl,
      );
    }
    if (month >= 6 && month <= 8) {
      return const GardenAdvice(
        id: 'season-summer',
        category: GardenAdviceCategory.plantHealth,
        title: 'Осматривайте растения регулярно',
        description:
            'Проверяйте обе стороны листьев и отмечайте, где появился '
            'симптом. Единичные повреждения не требуют обработки всего '
            'участка.',
        sourceName: 'EPA',
        sourceUrl: _epaIpmUrl,
      );
    }
    return const GardenAdvice(
      id: 'season-autumn',
      category: GardenAdviceCategory.seasonal,
      title: 'Уберите больные остатки и спланируйте севооборот',
      description:
          'Удалите явно поражённые остатки, очистите опоры и отметьте '
          'размещение культур, чтобы в следующем сезоне не повторять '
          'родственные растения на той же грядке.',
      sourceName: 'EPA',
      sourceUrl: _epaIpmUrl,
    );
  }

  GardenAdvice _soilAdvice(int month) {
    if (month >= 9 || month <= 2) {
      return const GardenAdvice(
        id: 'soil-compost',
        category: GardenAdviceCategory.soil,
        title: 'Используйте только зрелый компост',
        description:
            'Готовый компост имеет однородную рассыпчатую структуру и '
            'землистый запах. Явно больные растения и сорняки с семенами '
            'не добавляйте в домашнюю холодную кучу.',
        sourceName: 'University of Minnesota Extension',
        sourceUrl: _umnCompostingUrl,
      );
    }
    return const GardenAdvice(
      id: 'soil-mulch',
      category: GardenAdviceCategory.soil,
      title: 'Мульчируйте без контакта со стеблями',
      description:
          'Распределите умеренный слой органической мульчи по влажной '
          'почве и оставьте свободное пространство вокруг стеблей. '
          'Слишком толстый слой может удерживать лишнюю влагу.',
      sourceName: 'University of Minnesota Extension',
      sourceUrl: _umnMulchingUrl,
    );
  }

  static const GardenAdvice _ipmAdvice = GardenAdvice(
    id: 'plant-protection-ipm',
    category: GardenAdviceCategory.plantProtection,
    title: 'Сначала определите проблему',
    description:
        'Наблюдайте за растением, уточните причину повреждения и начните '
        'с механических и агротехнических мер. Препарат применяйте только '
        'при необходимости и строго по этикетке.',
    sourceName: 'EPA: интегрированная защита растений',
    sourceUrl: _epaIpmUrl,
  );

  static const GardenAdvice _wateringAdvice = GardenAdvice(
    id: 'watering-check-soil',
    category: GardenAdviceCategory.watering,
    title: 'Поливайте по состоянию почвы, а не по календарю',
    description:
        'Проверьте влажность в корнеобитаемом слое. Поливайте медленно у '
        'основания растения и корректируйте объём с учётом осадков, типа '
        'почвы и возраста культуры.',
    sourceName: 'University of Minnesota Extension',
    sourceUrl: _umnWateringUrl,
  );
}
