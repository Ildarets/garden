enum LunarPhase {
  newMoon,
  waxingCrescent,
  firstQuarter,
  waxingGibbous,
  fullMoon,
  waningGibbous,
  lastQuarter,
  waningCrescent,
}

class LunarDayInfo {
  const LunarDayInfo({
    required this.phase,
    required this.ageDays,
    required this.illumination,
    required this.isWaxing,
    required this.fertilizerRecommendation,
  });

  final LunarPhase phase;
  final double ageDays;

  /// Доля освещённого диска в диапазоне от 0 до 1.
  final double illumination;
  final bool isWaxing;
  final String fertilizerRecommendation;
}
