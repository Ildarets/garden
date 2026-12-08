import 'package:urozhay/features/calendar/domain/garden_task.dart';
import 'package:urozhay/features/calendar/domain/lunar_day_info.dart';
import 'package:urozhay/features/calendar/domain/weather_snapshot.dart';
import 'package:urozhay/features/regions/domain/garden_region.dart';

class DailyPlanService {
  const DailyPlanService();

  List<GardenTask> generate({
    required DateTime date,
    required GardenRegion region,
    required LunarDayInfo lunarDay,
    WeatherSnapshot? weather,
  }) {
    final DateTime day = DateTime(date.year, date.month, date.day);
    final DateTime seasonalDay = day.subtract(
      Duration(days: region.seasonShiftDays),
    );
    final String prefix = '${region.id}-${_dateKey(day)}';
    final List<GardenTask> tasks = <GardenTask>[
      _task(
        id: '$prefix-daily-inspection',
        date: day,
        plantId: 'garden',
        plantName: 'Участок',
        type: GardenTaskType.treat,
        description: 'Осмотрите грядки, почву и укрытия перед началом работ.',
      ),
      ..._seasonalTasks(
        date: day,
        seasonalDay: seasonalDay,
        prefix: prefix,
        lunarDay: lunarDay,
      ),
    ];

    if (weather != null) {
      _applyWeatherRules(
        tasks: tasks,
        date: day,
        prefix: prefix,
        weather: weather,
      );
    }

    tasks.sort(
      (GardenTask first, GardenTask second) =>
          second.priority.index.compareTo(first.priority.index),
    );
    return List<GardenTask>.unmodifiable(tasks);
  }

  List<GardenTask> _seasonalTasks({
    required DateTime date,
    required DateTime seasonalDay,
    required String prefix,
    required LunarDayInfo lunarDay,
  }) {
    final int month = seasonalDay.month;
    if (month == 12 || month <= 2) {
      return <GardenTask>[
        _task(
          id: '$prefix-winter-orchard',
          date: date,
          plantId: 'orchard',
          plantName: 'Плодовые деревья',
          type: GardenTaskType.treat,
          description: 'Проверьте защиту стволов и стряхните тяжёлый мокрый снег с ветвей.',
        ),
      ];
    }
    if (month == 3) {
      return <GardenTask>[
        _task(
          id: '$prefix-sow-seedlings',
          date: date,
          plantId: 'tomato-pepper',
          plantName: 'Томаты и перец',
          type: GardenTaskType.sow,
          description: 'Посейте рассаду или проверьте всходы и досветку.',
          priority: TaskPriority.high,
        ),
      ];
    }
    if (month == 4) {
      return <GardenTask>[
        _task(
          id: '$prefix-harden-seedlings',
          date: date,
          plantId: 'seedlings',
          plantName: 'Рассада',
          type: GardenTaskType.transplant,
          description:
              'Закаляйте рассаду 1–2 часа в защищённом от ветра месте.',
        ),
      ];
    }
    if (month == 5) {
      return <GardenTask>[
        _task(
          id: '$prefix-transplant-tomato',
          date: date,
          plantId: 'tomato',
          plantName: 'Томаты',
          type: GardenTaskType.transplant,
          description:
              'Подготовьте лунки; высаживайте только в прогретую почву.',
          priority: TaskPriority.high,
        ),
        _task(
          id: '$prefix-mulch-strawberry',
          date: date,
          plantId: 'strawberry',
          plantName: 'Клубника',
          type: GardenTaskType.mulch,
          description: 'Обновите чистый слой мульчи до 5 см.',
        ),
      ];
    }
    if (month == 6) {
      return <GardenTask>[
        _task(
          id: '$prefix-prune-tomato',
          date: date,
          plantId: 'tomato',
          plantName: 'Томаты',
          type: GardenTaskType.prune,
          description:
              'Удалите пасынки утром в сухую погоду и подвяжите стебли.',
        ),
        _fertilizerTask(prefix, date, lunarDay),
      ];
    }
    if (month == 7) {
      return <GardenTask>[
        _task(
          id: '$prefix-harvest-cucumber',
          date: date,
          plantId: 'cucumber',
          plantName: 'Огурцы',
          type: GardenTaskType.harvest,
          description: 'Соберите плоды утром, не повреждая плети.',
        ),
        _fertilizerTask(prefix, date, lunarDay),
      ];
    }
    if (month == 8) {
      return <GardenTask>[
        _task(
          id: '$prefix-harvest-tomato',
          date: date,
          plantId: 'tomato',
          plantName: 'Томаты',
          type: GardenTaskType.harvest,
          description: 'Снимите созревшие плоды и удалите повреждённые листья.',
        ),
      ];
    }
    if (month == 9) {
      return <GardenTask>[
        _task(
          id: '$prefix-sow-siderates',
          date: date,
          plantId: 'siderates',
          plantName: 'Сидераты',
          type: GardenTaskType.sow,
          description: 'Засейте освободившиеся грядки фацелией или горчицей.',
        ),
        _task(
          id: '$prefix-harvest-roots',
          date: date,
          plantId: 'root-crops',
          plantName: 'Корнеплоды',
          type: GardenTaskType.harvest,
          description: 'Уберите зрелые корнеплоды в сухую погоду.',
        ),
      ];
    }
    if (month == 10) {
      return <GardenTask>[
        _task(
          id: '$prefix-autumn-soil',
          date: date,
          plantId: 'soil',
          plantName: 'Почва',
          type: GardenTaskType.fertilize,
          description: 'Внесите зрелый компост на свободные грядки без перекорма азотом.',
          fertilizerRef: 'mature-compost',
        ),
      ];
    }
    return <GardenTask>[
      _task(
        id: '$prefix-winter-cover',
        date: date,
        plantId: 'perennials',
        plantName: 'Многолетники',
        type: GardenTaskType.mulch,
        description: 'Проверьте мульчу и укрытия перед устойчивыми морозами.',
      ),
    ];
  }

  GardenTask _fertilizerTask(
    String prefix,
    DateTime date,
    LunarDayInfo lunarDay,
  ) {
    return _task(
      id: '$prefix-feed-cucumber',
      date: date,
      plantId: 'cucumber',
      plantName: 'Огурцы',
      type: GardenTaskType.fertilize,
      description:
          'Проведите корневую подкормку по фазе роста и влажной почве.',
      priority: TaskPriority.high,
      lunarStatus: lunarDay.fertilizerRecommendation,
      fertilizerRef: 'balanced-organic',
    );
  }

  void _applyWeatherRules({
    required List<GardenTask> tasks,
    required DateTime date,
    required String prefix,
    required WeatherSnapshot weather,
  }) {
    final bool heavyRain =
        weather.precipitationMillimeters >= 5 ||
        weather.precipitationProbability >= 75;
    if (heavyRain) {
      tasks.removeWhere((GardenTask task) => task.type == GardenTaskType.water);
      tasks.add(
        _task(
          id: '$prefix-rain-drainage',
          date: date,
          plantId: 'garden',
          plantName: 'Грядки',
          type: GardenTaskType.treat,
          description:
              'Полив отменён: ожидается ${weather.precipitationMillimeters.toStringAsFixed(1)} мм осадков. Проверьте дренаж.',
          priority: TaskPriority.high,
        ),
      );
    } else if (weather.temperatureMaxCelsius >= 14 &&
        weather.precipitationMillimeters < 2) {
      tasks.add(
        _task(
          id: '$prefix-water-tomato',
          date: date,
          plantId: 'tomato',
          plantName: 'Томаты',
          type: GardenTaskType.water,
          description: weather.temperatureMaxCelsius >= 30
              ? 'Полейте под корень рано утром; днём ожидается жара до ${weather.temperatureMaxCelsius.round()}°.'
              : 'Проверьте влажность и при сухой почве полейте под корень.',
          priority: weather.temperatureMaxCelsius >= 30
              ? TaskPriority.high
              : TaskPriority.normal,
        ),
      );
    }

    if (weather.temperatureMinCelsius <= 2) {
      tasks.add(
        _task(
          id: '$prefix-frost-cover',
          date: date,
          plantId: 'warm-season-crops',
          plantName: 'Теплолюбивые культуры',
          type: GardenTaskType.treat,
          description:
              'До вечера установите укрытие: минимум ${weather.temperatureMinCelsius.round()}°.',
          priority: TaskPriority.critical,
        ),
      );
    }
    if (weather.windSpeedMetersPerSecond >= 12) {
      tasks.add(
        _task(
          id: '$prefix-secure-supports',
          date: date,
          plantId: 'supports',
          plantName: 'Опоры и укрытия',
          type: GardenTaskType.treat,
          description:
              'Закрепите конструкции: порывы до ${weather.windSpeedMetersPerSecond.toStringAsFixed(1)} м/с.',
          priority: TaskPriority.high,
        ),
      );
    }
  }

  GardenTask _task({
    required String id,
    required DateTime date,
    required String plantId,
    required String plantName,
    required GardenTaskType type,
    required String description,
    TaskPriority priority = TaskPriority.normal,
    String? lunarStatus,
    String? fertilizerRef,
  }) {
    return GardenTask(
      id: id,
      plantId: plantId,
      plantName: plantName,
      date: date,
      type: type,
      description: description,
      priority: priority,
      lunarStatus: lunarStatus,
      fertilizerRef: fertilizerRef,
    );
  }

  String _dateKey(DateTime date) {
    return '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }
}
