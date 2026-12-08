import 'package:urozhay/features/fertilizers/domain/fertilizer.dart';

class FertilizerSchedule {
  const FertilizerSchedule({
    required this.id,
    required this.plantId,
    required this.growthPhase,
    required this.daysAfterPlanting,
    required this.fertilizerId,
    required this.doseMultiplier,
    required this.applicationMethod,
    required this.note,
  }) : assert(daysAfterPlanting >= 0),
       assert(doseMultiplier > 0);

  final String id;
  final String plantId;
  final String growthPhase;
  final int daysAfterPlanting;
  final String fertilizerId;
  final double doseMultiplier;
  final FertilizerApplicationMethod applicationMethod;
  final String note;
}

class ScheduledFertilizing {
  const ScheduledFertilizing({required this.date, required this.schedule});

  final DateTime date;
  final FertilizerSchedule schedule;
}
