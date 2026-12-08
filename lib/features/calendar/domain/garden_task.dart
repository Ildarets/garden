enum GardenTaskType {
  sow,
  transplant,
  water,
  fertilize,
  treat,
  prune,
  mulch,
  harvest,
}

enum TaskPriority { low, normal, high, critical }

class GardenTask {
  const GardenTask({
    required this.id,
    required this.plantId,
    required this.plantName,
    required this.date,
    required this.type,
    required this.description,
    required this.priority,
    this.lunarStatus,
    this.fertilizerRef,
    this.completedAt,
  });

  final String id;
  final String plantId;
  final String plantName;
  final DateTime date;
  final GardenTaskType type;
  final String description;
  final TaskPriority priority;
  final String? lunarStatus;
  final String? fertilizerRef;
  final DateTime? completedAt;

  bool get isCompleted => completedAt != null;

  GardenTask withCompletion({required bool isCompleted, DateTime? now}) {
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
      completedAt: isCompleted ? (now ?? DateTime.now()) : null,
    );
  }
}
