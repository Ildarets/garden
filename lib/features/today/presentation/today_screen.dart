import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:urozhay/app/theme/app_theme.dart';
import 'package:urozhay/core/l10n/app_strings.dart';
import 'package:urozhay/features/advice/presentation/garden_advice_section.dart';
import 'package:urozhay/features/calendar/domain/garden_task.dart';
import 'package:urozhay/features/calendar/domain/lunar_day_info.dart';
import 'package:urozhay/features/calendar/domain/weather_snapshot.dart';
import 'package:urozhay/features/fertilizers/presentation/fertilizer_advice_card.dart';
import 'package:urozhay/features/today/application/today_controller.dart';
import 'package:urozhay/features/today/presentation/date_region_selector.dart';

class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TodayState state = ref.watch(todayControllerProvider);
    final AppStrings strings = AppStrings.of(context);
    final TodayController controller = ref.read(
      todayControllerProvider.notifier,
    );
    final double dayProgress = state.tasks.isEmpty
        ? 0
        : state.completedTaskCount / state.tasks.length;

    return Scaffold(
      appBar: AppBar(title: Text(strings.appName), centerTitle: false),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: controller.refreshWeather,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: <Widget>[
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                sliver: SliverList.list(
                  children: <Widget>[
                    Text(
                      strings.dayPlan,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 14),
                    DateRegionSelector(
                      selectedDate: state.date,
                      selectedRegion: state.region,
                      onDateChanged: controller.selectDate,
                      onRegionChanged: controller.selectRegion,
                    ),
                    const SizedBox(height: 18),
                    _WeatherAlertBanner(alert: state.weather?.alert),
                    if (state.weather?.alert != null)
                      const SizedBox(height: 16),
                    _SummaryGrid(
                      state: state,
                      onRetryWeather: controller.refreshWeather,
                    ),
                    const SizedBox(height: 28),
                    _SectionHeader(
                      title: strings.gardenTasks,
                      trailing: strings.progress(
                        state.completedTaskCount,
                        state.tasks.length,
                      ),
                    ),
                    const SizedBox(height: 12),
                    LinearProgressIndicator(
                      value: dayProgress,
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(4),
                      semanticsLabel: strings.dayPlan,
                      semanticsValue: (dayProgress * 100).round().toString(),
                    ),
                    const SizedBox(height: 14),
                    ...state.tasks.map(
                      (GardenTask task) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _TaskCard(
                          task: task,
                          onChanged: (bool value) {
                            controller.toggleTask(task.id, isCompleted: value);
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    GardenAdviceSection(advices: state.gardenAdvices),
                    const SizedBox(height: 18),
                    FertilizerAdviceCard(
                      advices: state.advices,
                      selectedAdvice: state.selectedAdvice,
                      onAdviceChanged: controller.selectAdvice,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryGrid extends StatelessWidget {
  const _SummaryGrid({required this.state, required this.onRetryWeather});

  final TodayState state;
  final AsyncCallback onRetryWeather;

  @override
  Widget build(BuildContext context) {
    final Widget weatherCard = switch ((
      state.weather,
      state.isWeatherLoading,
    )) {
      (_, true) => const _WeatherLoadingCard(),
      (final WeatherSnapshot weather, false) => _WeatherCard(weather: weather),
      _ => _WeatherErrorCard(
        message: state.weatherError,
        onRetry: onRetryWeather,
      ),
    };
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool isWide = constraints.maxWidth >= 720;
        final List<Widget> cards = <Widget>[
          _MoonCard(lunarDay: state.lunarDay),
          weatherCard,
        ];

        if (isWide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(child: cards.first),
              const SizedBox(width: 12),
              Expanded(child: cards.last),
            ],
          );
        }

        return Column(
          children: <Widget>[
            cards.first,
            const SizedBox(height: 12),
            cards.last,
          ],
        );
      },
    );
  }
}

class _MoonCard extends StatelessWidget {
  const _MoonCard({required this.lunarDay});

  final LunarDayInfo lunarDay;

  @override
  Widget build(BuildContext context) {
    final AppStrings strings = AppStrings.of(context);
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: colors.secondaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                _moonIcon(lunarDay.phase),
                color: colors.onSecondaryContainer,
                size: 30,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    strings.moon,
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    strings.moonPhase(lunarDay.phase.name),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(lunarDay.fertilizerRecommendation),
                  const SizedBox(height: 6),
                  Text(
                    strings.moonAccuracyNote,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: colors.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _moonIcon(LunarPhase phase) {
    return switch (phase) {
      LunarPhase.newMoon => Icons.brightness_2_outlined,
      LunarPhase.fullMoon => Icons.circle,
      LunarPhase.waxingCrescent ||
      LunarPhase.firstQuarter ||
      LunarPhase.waxingGibbous => Icons.brightness_3,
      LunarPhase.waningGibbous ||
      LunarPhase.lastQuarter ||
      LunarPhase.waningCrescent => Icons.brightness_2,
    };
  }
}

class _WeatherCard extends StatelessWidget {
  const _WeatherCard({required this.weather});

  final WeatherSnapshot weather;

  @override
  Widget build(BuildContext context) {
    final AppStrings strings = AppStrings.of(context);
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: const Color(0xFFE1F1F5),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                _weatherIcon(weather.weatherCode),
                color: AppColors.frost,
                size: 30,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          strings.weather,
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                      ),
                      Text(
                        weather.source,
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: colors.onSurfaceVariant),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${strings.temperature(weather.temperatureMaxCelsius)} / '
                    '${strings.temperature(weather.temperatureMinCelsius)}',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  Text(weather.description),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 18,
                    runSpacing: 8,
                    children: <Widget>[
                      _WeatherMetric(
                        icon: Icons.water_drop_outlined,
                        text:
                            '${weather.precipitationProbability}% · '
                            '${weather.precipitationMillimeters.toStringAsFixed(1)} мм',
                        semanticsLabel: strings.precipitation,
                      ),
                      _WeatherMetric(
                        icon: Icons.air,
                        text:
                            '${weather.windSpeedMetersPerSecond.toStringAsFixed(1)} м/с',
                        semanticsLabel: strings.wind,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _weatherIcon(int code) {
    return switch (code) {
      0 || 1 => Icons.wb_sunny_outlined,
      2 || 3 => Icons.cloud_outlined,
      45 || 48 => Icons.dehaze,
      >= 51 && <= 67 || >= 80 && <= 82 => Icons.umbrella_outlined,
      >= 71 && <= 77 || 85 || 86 => Icons.ac_unit,
      >= 95 => Icons.thunderstorm_outlined,
      _ => Icons.cloud_outlined,
    };
  }
}

class _WeatherMetric extends StatelessWidget {
  const _WeatherMetric({
    required this.icon,
    required this.text,
    required this.semanticsLabel,
  });

  final IconData icon;
  final String text;
  final String semanticsLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticsLabel,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 6),
          Text(text),
        ],
      ),
    );
  }
}

class _WeatherLoadingCard extends StatelessWidget {
  const _WeatherLoadingCard();

  @override
  Widget build(BuildContext context) {
    final AppStrings strings = AppStrings.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 142),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: <Widget>[
              const SizedBox(
                width: 32,
                height: 32,
                child: CircularProgressIndicator(strokeWidth: 3),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  strings.weatherLoading,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WeatherErrorCard extends StatelessWidget {
  const _WeatherErrorCard({required this.message, required this.onRetry});

  final String? message;
  final AsyncCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final AppStrings strings = AppStrings.of(context);
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(Icons.cloud_off_outlined, color: colors.error, size: 30),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    strings.weatherUnavailable,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(message ?? strings.weatherUnavailable),
                  const SizedBox(height: 12),
                  FilledButton.tonalIcon(
                    onPressed: onRetry,
                    icon: const Icon(Icons.refresh),
                    label: Text(strings.retry),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeatherAlertBanner extends StatelessWidget {
  const _WeatherAlertBanner({required this.alert});

  final WeatherAlert? alert;

  @override
  Widget build(BuildContext context) {
    if (alert == null) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFE1F1F5),
        borderRadius: BorderRadius.circular(8),
        border: const Border(
          left: BorderSide(color: AppColors.frost, width: 4),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Icon(Icons.warning_amber_rounded, color: AppColors.frost),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  alert!.title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(alert!.description),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.trailing});

  final String title;
  final String trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.titleLarge),
        ),
        const SizedBox(width: 12),
        Text(
          trailing,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({required this.task, required this.onChanged});

  final GardenTask task;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppStrings strings = AppStrings.of(context);
    final ColorScheme colors = Theme.of(context).colorScheme;
    final bool isFertilizing = task.type == GardenTaskType.fertilize;

    return Card(
      margin: EdgeInsets.zero,
      color: isFertilizing
          ? colors.tertiaryContainer.withValues(alpha: 0.42)
          : null,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => onChanged(!task.isCompleted),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 10, 16, 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              SizedBox(
                width: 48,
                height: 48,
                child: Checkbox(
                  key: ValueKey<String>('task-checkbox-${task.id}'),
                  value: task.isCompleted,
                  semanticLabel: '${strings.completed}: ${task.plantName}',
                  onChanged: (bool? value) => onChanged(value ?? false),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Icon(
                            _taskIcon(task.type),
                            size: 20,
                            color: isFertilizing
                                ? AppColors.earth
                                : colors.primary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '${strings.taskType(task.type.name)} · ${task.plantName}',
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(
                                    decoration: task.isCompleted
                                        ? TextDecoration.lineThrough
                                        : null,
                                  ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        task.description,
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          decoration: task.isCompleted
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      if (task.lunarStatus != null) ...<Widget>[
                        const SizedBox(height: 8),
                        Text(
                          task.lunarStatus!,
                          style: TextStyle(
                            color: colors.secondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _taskIcon(GardenTaskType type) {
    return switch (type) {
      GardenTaskType.sow => Icons.grass_outlined,
      GardenTaskType.transplant => Icons.park_outlined,
      GardenTaskType.water => Icons.water_drop_outlined,
      GardenTaskType.fertilize => Icons.science_outlined,
      GardenTaskType.treat => Icons.health_and_safety_outlined,
      GardenTaskType.prune => Icons.content_cut,
      GardenTaskType.mulch => Icons.layers_outlined,
      GardenTaskType.harvest => Icons.shopping_basket_outlined,
    };
  }
}
