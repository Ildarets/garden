enum FertilizerType { organic, mineral }

enum FertilizerApplicationMethod { root, foliar }

class NpkRatio {
  const NpkRatio({
    required this.nitrogen,
    required this.phosphorus,
    required this.potassium,
  }) : assert(nitrogen >= 0),
       assert(phosphorus >= 0),
       assert(potassium >= 0);

  final double nitrogen;
  final double phosphorus;
  final double potassium;

  String get label =>
      '${_format(nitrogen)}-${_format(phosphorus)}-${_format(potassium)}';

  static String _format(double value) {
    return value == value.roundToDouble()
        ? value.toStringAsFixed(0)
        : value.toStringAsFixed(1);
  }
}

class Fertilizer {
  const Fertilizer({
    required this.id,
    required this.name,
    required this.type,
    required this.npkRatio,
    required this.applicationMethods,
    required this.dosagePerSquareMeter,
    required this.safetyNotes,
    this.incompatibleWith = const <String>{},
  }) : assert(dosagePerSquareMeter > 0);

  final String id;
  final String name;
  final FertilizerType type;
  final NpkRatio npkRatio;
  final Set<FertilizerApplicationMethod> applicationMethods;

  /// Базовая доза продукта в граммах на квадратный метр.
  final double dosagePerSquareMeter;
  final String safetyNotes;
  final Set<String> incompatibleWith;
}

class FertilizerConflict {
  const FertilizerConflict({required this.first, required this.second});

  final Fertilizer first;
  final Fertilizer second;
}

class FertilizerCompatibility {
  const FertilizerCompatibility(this.conflicts);

  final List<FertilizerConflict> conflicts;

  bool get isCompatible => conflicts.isEmpty;
}
