import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:urozhay/features/advice/application/garden_advice_service.dart';
import 'package:urozhay/features/advice/domain/garden_advice.dart';
import 'package:urozhay/features/calendar/application/daily_plan_service.dart';
import 'package:urozhay/features/calendar/application/lunar_calendar_service.dart';
import 'package:urozhay/features/calendar/domain/garden_task.dart';
import 'package:urozhay/features/calendar/domain/lunar_day_info.dart';
import 'package:urozhay/features/calendar/domain/weather_snapshot.dart';
import 'package:urozhay/features/fertilizers/domain/fertilizer_advice.dart';
import 'package:urozhay/features/regions/domain/garden_region.dart';
import 'package:urozhay/features/weather/application/open_meteo_weather_service.dart';

const Object _notProvided = Object();

class TodayState {
  const TodayState({
    required this.date,
    required this.region,
    required this.lunarDay,
    required this.weather,
    required this.isWeatherLoading,
    required this.weatherError,
    required this.tasks,
    required this.gardenAdvices,
    required this.advices,
    required this.selectedAdviceId,
  });

  final DateTime date;
  final GardenRegion region;
  final LunarDayInfo lunarDay;
  final WeatherSnapshot? weather;
  final bool isWeatherLoading;
  final String? weatherError;
  final List<GardenTask> tasks;
  final List<GardenAdvice> gardenAdvices;
  final List<FertilizerAdvice> advices;
  final String selectedAdviceId;

  int get completedTaskCount =>
      tasks.where((GardenTask task) => task.isCompleted).length;

  FertilizerAdvice get selectedAdvice => advices.firstWhere(
    (FertilizerAdvice advice) => advice.id == selectedAdviceId,
  );

  TodayState copyWith({
    DateTime? date,
    GardenRegion? region,
    LunarDayInfo? lunarDay,
    Object? weather = _notProvided,
    bool? isWeatherLoading,
    Object? weatherError = _notProvided,
    List<GardenTask>? tasks,
    List<GardenAdvice>? gardenAdvices,
    String? selectedAdviceId,
  }) {
    return TodayState(
      date: date ?? this.date,
      region: region ?? this.region,
      lunarDay: lunarDay ?? this.lunarDay,
      weather: identical(weather, _notProvided)
          ? this.weather
          : weather as WeatherSnapshot?,
      isWeatherLoading: isWeatherLoading ?? this.isWeatherLoading,
      weatherError: identical(weatherError, _notProvided)
          ? this.weatherError
          : weatherError as String?,
      tasks: tasks ?? this.tasks,
      gardenAdvices: gardenAdvices ?? this.gardenAdvices,
      advices: advices,
      selectedAdviceId: selectedAdviceId ?? this.selectedAdviceId,
    );
  }
}

class TodayController extends StateNotifier<TodayState> {
  TodayController({
    required LunarCalendarService lunarCalendarService,
    required WeatherService weatherService,
    required DailyPlanService dailyPlanService,
    GardenAdviceService gardenAdviceService = const GardenAdviceService(),
    DateTime? initialDate,
    GardenRegion initialRegion = GardenRegions.moscow,
  }) : _lunarCalendarService = lunarCalendarService,
       _weather = weatherService,
       _dailyPlanService = dailyPlanService,
       _gardenAdviceService = gardenAdviceService,
       super(
         _initialState(
           lunarCalendarService: lunarCalendarService,
           dailyPlanService: dailyPlanService,
           gardenAdviceService: gardenAdviceService,
           date: initialDate ?? DateTime.now(),
           region: initialRegion,
         ),
       ) {
    unawaited(refreshWeather());
  }

  final LunarCalendarService _lunarCalendarService;
  final WeatherService _weather;
  final DailyPlanService _dailyPlanService;
  final GardenAdviceService _gardenAdviceService;
  final Set<String> _completedTaskIds = <String>{};
  int _weatherRequest = 0;

  void selectDate(DateTime date) {
    final DateTime normalized = DateTime(date.year, date.month, date.day);
    if (_sameDay(normalized, state.date)) {
      return;
    }
    _applySelection(date: normalized, region: state.region);
  }

  void selectRegion(GardenRegion region) {
    if (region.id == state.region.id) {
      return;
    }
    _applySelection(date: state.date, region: region);
  }

  Future<void> refreshWeather() async {
    final int request = ++_weatherRequest;
    state = state.copyWith(
      weather: null,
      isWeatherLoading: true,
      weatherError: null,
      tasks: _buildTasks(
        date: state.date,
        region: state.region,
        lunarDay: state.lunarDay,
      ),
      gardenAdvices: _buildGardenAdvices(
        date: state.date,
        region: state.region,
      ),
    );

    try {
      final WeatherSnapshot weather = await _weather.getDailyWeather(
        region: state.region,
        date: state.date,
      );
      if (!mounted || request != _weatherRequest) {
        return;
      }
      state = state.copyWith(
        weather: weather,
        isWeatherLoading: false,
        weatherError: null,
        tasks: _buildTasks(
          date: state.date,
          region: state.region,
          lunarDay: state.lunarDay,
          weather: weather,
        ),
        gardenAdvices: _buildGardenAdvices(
          date: state.date,
          region: state.region,
          weather: weather,
        ),
      );
    } on WeatherServiceException catch (error) {
      if (!mounted || request != _weatherRequest) {
        return;
      }
      state = state.copyWith(
        weather: null,
        isWeatherLoading: false,
        weatherError: error.message,
      );
    } catch (_) {
      if (!mounted || request != _weatherRequest) {
        return;
      }
      state = state.copyWith(
        weather: null,
        isWeatherLoading: false,
        weatherError: 'Не удалось загрузить актуальную погоду.',
      );
    }
  }

  void toggleTask(String taskId, {required bool isCompleted}) {
    if (isCompleted) {
      _completedTaskIds.add(taskId);
    } else {
      _completedTaskIds.remove(taskId);
    }
    final List<GardenTask> updatedTasks = state.tasks
        .map(
          (GardenTask task) => task.id == taskId
              ? task.withCompletion(isCompleted: isCompleted)
              : task,
        )
        .toList(growable: false);
    state = state.copyWith(tasks: updatedTasks);
  }

  void selectAdvice(String adviceId) {
    if (state.advices.any((FertilizerAdvice advice) => advice.id == adviceId)) {
      state = state.copyWith(selectedAdviceId: adviceId);
    }
  }

  void _applySelection({required DateTime date, required GardenRegion region}) {
    final LunarDayInfo lunarDay = _lunarCalendarService.forDate(date);
    state = state.copyWith(
      date: date,
      region: region,
      lunarDay: lunarDay,
      weather: null,
      isWeatherLoading: true,
      weatherError: null,
      tasks: _buildTasks(date: date, region: region, lunarDay: lunarDay),
      gardenAdvices: _buildGardenAdvices(date: date, region: region),
    );
    unawaited(refreshWeather());
  }

  List<GardenTask> _buildTasks({
    required DateTime date,
    required GardenRegion region,
    required LunarDayInfo lunarDay,
    WeatherSnapshot? weather,
  }) {
    return _dailyPlanService
        .generate(
          date: date,
          region: region,
          lunarDay: lunarDay,
          weather: weather,
        )
        .map(
          (GardenTask task) => _completedTaskIds.contains(task.id)
              ? task.withCompletion(isCompleted: true)
              : task,
        )
        .toList(growable: false);
  }

  List<GardenAdvice> _buildGardenAdvices({
    required DateTime date,
    required GardenRegion region,
    WeatherSnapshot? weather,
  }) {
    return _gardenAdviceService.generate(
      date: date,
      region: region,
      weather: weather,
    );
  }

  static TodayState _initialState({
    required LunarCalendarService lunarCalendarService,
    required DailyPlanService dailyPlanService,
    required GardenAdviceService gardenAdviceService,
    required DateTime date,
    required GardenRegion region,
  }) {
    final DateTime day = DateTime(date.year, date.month, date.day);
    final LunarDayInfo lunarDay = lunarCalendarService.forDate(day);
    const List<FertilizerAdvice> advices = <FertilizerAdvice>[
      FertilizerAdvice(
        id: 'yellow-lower-leaves',
        symptom: 'Желтеют нижние листья',
        probableCause:
            'Возможен дефицит азота или естественное старение листа.',
        recommendation: 'Проверьте влажность и pH. Если желтизна распространяется, внесите половинную дозу азотной подкормки по инструкции.',
        safetyNote: 'Не подкармливайте сухую почву и не превышайте дозировку производителя.',
        suggestedFertilizerId: 'balanced-organic',
      ),
      FertilizerAdvice(
        id: 'purple-leaves',
        symptom: 'Листья стали фиолетовыми',
        probableCause: 'Возможен дефицит фосфора, переохлаждение корней или неподходящий pH.',
        recommendation: 'Сначала исключите холод и переувлажнение. При устойчивом симптоме используйте фосфорную подкормку по графику культуры.',
        safetyNote:
            'Не смешивайте фосфаты с кальциевой селитрой в одном растворе.',
        suggestedFertilizerId: 'phosphorus-mix',
      ),
      FertilizerAdvice(
        id: 'brown-leaf-edges',
        symptom: 'Буреют края листьев',
        probableCause:
            'Возможен дефицит калия, солевой ожог или нерегулярный полив.',
        recommendation: 'Выровняйте полив и проверьте недавние подкормки. Калий вносите только после исключения солевого ожога.',
        safetyNote: 'При подозрении на передозировку не добавляйте удобрения, а промойте почву.',
        suggestedFertilizerId: 'potassium-mix',
      ),
    ];

    return TodayState(
      date: day,
      region: region,
      lunarDay: lunarDay,
      weather: null,
      isWeatherLoading: true,
      weatherError: null,
      tasks: dailyPlanService.generate(
        date: day,
        region: region,
        lunarDay: lunarDay,
      ),
      gardenAdvices: gardenAdviceService.generate(date: day, region: region),
      advices: advices,
      selectedAdviceId: advices.first.id,
    );
  }

  static bool _sameDay(DateTime first, DateTime second) {
    return first.year == second.year &&
        first.month == second.month &&
        first.day == second.day;
  }
}

final Provider<LunarCalendarService> lunarCalendarServiceProvider =
    Provider<LunarCalendarService>((Ref ref) => const LunarCalendarService());

final Provider<DailyPlanService> dailyPlanServiceProvider =
    Provider<DailyPlanService>((Ref ref) => const DailyPlanService());

final Provider<GardenAdviceService> gardenAdviceServiceProvider =
    Provider<GardenAdviceService>((Ref ref) => const GardenAdviceService());

final Provider<http.Client> weatherHttpClientProvider = Provider<http.Client>((
  Ref ref,
) {
  final http.Client client = http.Client();
  ref.onDispose(client.close);
  return client;
});

final Provider<WeatherService> weatherServiceProvider =
    Provider<WeatherService>(
      (Ref ref) =>
          OpenMeteoWeatherService(ref.watch(weatherHttpClientProvider)),
    );

final StateNotifierProvider<TodayController, TodayState>
todayControllerProvider = StateNotifierProvider<TodayController, TodayState>(
  (Ref ref) => TodayController(
    lunarCalendarService: ref.watch(lunarCalendarServiceProvider),
    weatherService: ref.watch(weatherServiceProvider),
    dailyPlanService: ref.watch(dailyPlanServiceProvider),
    gardenAdviceService: ref.watch(gardenAdviceServiceProvider),
  ),
);
