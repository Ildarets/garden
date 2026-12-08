import 'dart:math' as math;

import 'package:urozhay/features/calendar/domain/lunar_day_info.dart';

class LunarCalendarService {
  const LunarCalendarService();

  static const double _synodicMonthDays = 29.53058867;
  static final DateTime _referenceNewMoon = DateTime.utc(2000, 1, 6, 18, 14);

  LunarDayInfo forDate(DateTime date) {
    final double elapsedDays =
        date.toUtc().difference(_referenceNewMoon).inMilliseconds /
        Duration.millisecondsPerDay;
    final double ageDays =
        ((elapsedDays % _synodicMonthDays) + _synodicMonthDays) %
        _synodicMonthDays;
    final int phaseIndex =
        ((ageDays / _synodicMonthDays * 8) + 0.5).floor() % 8;
    final LunarPhase phase = LunarPhase.values[phaseIndex];
    final double illumination =
        (1 - math.cos(2 * math.pi * ageDays / _synodicMonthDays)) / 2;
    final bool isWaxing = ageDays < _synodicMonthDays / 2;

    return LunarDayInfo(
      phase: phase,
      ageDays: ageDays,
      illumination: illumination.clamp(0.0, 1.0).toDouble(),
      isWaxing: isWaxing,
      fertilizerRecommendation: _recommendationFor(phase),
    );
  }

  String _recommendationFor(LunarPhase phase) {
    return switch (phase) {
      LunarPhase.newMoon =>
        'Отложите плановую подкормку: растениям лучше дать день покоя.',
      LunarPhase.waxingCrescent ||
      LunarPhase.firstQuarter ||
      LunarPhase.waxingGibbous =>
        'Подходящий период для умеренной азотной подкормки растущих культур.',
      LunarPhase.fullMoon => 'Не повышайте дозу. Допустима только подкормка по подтверждённому графику.',
      LunarPhase.waningGibbous || LunarPhase.lastQuarter => 'Можно внести фосфорно-калийную корневую подкормку по графику культуры.',
      LunarPhase.waningCrescent =>
        'Сократите подкормки и сосредоточьтесь на почве и компосте.',
    };
  }
}
