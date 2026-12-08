import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

class AppStrings {
  const AppStrings(this.locale);

  final Locale locale;

  static const LocalizationsDelegate<AppStrings> delegate =
      _AppStringsDelegate();
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ru'),
    Locale('en'),
  ];

  static AppStrings of(BuildContext context) {
    final AppStrings? strings = Localizations.of<AppStrings>(
      context,
      AppStrings,
    );
    assert(strings != null, 'AppStrings не добавлен в MaterialApp');
    return strings!;
  }

  bool get _isRussian => locale.languageCode == 'ru';

  String get appName => _isRussian ? 'Урожай' : 'Harvest';
  String get today => _isRussian ? 'Сегодня' : 'Today';
  String get selectDate => _isRussian ? 'Выберите дату' : 'Select date';
  String get previousDay => _isRussian ? 'Предыдущий день' : 'Previous day';
  String get nextDay => _isRussian ? 'Следующий день' : 'Next day';
  String get selectRegion => _isRussian ? 'Выберите регион' : 'Select region';
  String get searchRegion => _isRussian ? 'Найти регион' : 'Search region';
  String get regions => _isRussian ? 'Регион огорода' : 'Garden region';
  String get dayPlan => _isRussian ? 'План на день' : 'Plan for the day';
  String get gardenTasks => _isRussian ? 'Работы' : 'Tasks';
  String get allDone =>
      _isRussian ? 'Все дела выполнены' : 'Everything is done';
  String get moon => _isRussian ? 'Луна' : 'Moon';
  String get weather => _isRussian ? 'Погода' : 'Weather';
  String get weatherLoading =>
      _isRussian ? 'Загружаем актуальную погоду' : 'Loading current weather';
  String get weatherUnavailable =>
      _isRussian ? 'Погода недоступна' : 'Weather is unavailable';
  String get retry => _isRussian ? 'Повторить' : 'Retry';
  String get precipitation => _isRussian ? 'Осадки' : 'Precipitation';
  String get wind => _isRussian ? 'Ветер' : 'Wind';
  String get dataSource => _isRussian ? 'Данные' : 'Data';
  String get fertilizerAdvice =>
      _isRussian ? 'Диагностика питания' : 'Plant nutrition diagnostics';
  String get symptom =>
      _isRussian ? 'Что случилось с растением?' : 'What happened to the plant?';
  String get probableCause =>
      _isRussian ? 'Вероятная причина' : 'Probable cause';
  String get whatToDo => _isRussian ? 'Что делать' : 'What to do';
  String get safety => _isRussian ? 'Важно' : 'Important';
  String get completed => _isRussian ? 'Выполнено' : 'Completed';
  String get moonAccuracyNote => _isRussian
      ? 'Рекомендация носит справочный характер'
      : 'This recommendation is informational';

  String progress(int completed, int total) => _isRussian
      ? '$completed из $total выполнено'
      : '$completed of $total completed';

  String temperature(double value) => '${value.round()}°';

  String taskType(String code) {
    const Map<String, String> ru = <String, String>{
      'sow': 'Посев',
      'transplant': 'Высадка',
      'water': 'Полив',
      'fertilize': 'Подкормка',
      'treat': 'Обработка',
      'prune': 'Обрезка',
      'mulch': 'Мульчирование',
      'harvest': 'Сбор урожая',
    };
    const Map<String, String> en = <String, String>{
      'sow': 'Sowing',
      'transplant': 'Transplanting',
      'water': 'Watering',
      'fertilize': 'Fertilizing',
      'treat': 'Treatment',
      'prune': 'Pruning',
      'mulch': 'Mulching',
      'harvest': 'Harvesting',
    };
    return (_isRussian ? ru : en)[code] ?? code;
  }

  String moonPhase(String code) {
    const Map<String, String> ru = <String, String>{
      'newMoon': 'Новолуние',
      'waxingCrescent': 'Растущий серп',
      'firstQuarter': 'Первая четверть',
      'waxingGibbous': 'Растущая Луна',
      'fullMoon': 'Полнолуние',
      'waningGibbous': 'Убывающая Луна',
      'lastQuarter': 'Последняя четверть',
      'waningCrescent': 'Убывающий серп',
    };
    const Map<String, String> en = <String, String>{
      'newMoon': 'New moon',
      'waxingCrescent': 'Waxing crescent',
      'firstQuarter': 'First quarter',
      'waxingGibbous': 'Waxing gibbous',
      'fullMoon': 'Full moon',
      'waningGibbous': 'Waning gibbous',
      'lastQuarter': 'Last quarter',
      'waningCrescent': 'Waning crescent',
    };
    return (_isRussian ? ru : en)[code] ?? code;
  }
}

class _AppStringsDelegate extends LocalizationsDelegate<AppStrings> {
  const _AppStringsDelegate();

  @override
  bool isSupported(Locale locale) {
    return AppStrings.supportedLocales.any(
      (Locale supported) => supported.languageCode == locale.languageCode,
    );
  }

  @override
  Future<AppStrings> load(Locale locale) {
    return SynchronousFuture<AppStrings>(AppStrings(locale));
  }

  @override
  bool shouldReload(_AppStringsDelegate old) => false;
}
