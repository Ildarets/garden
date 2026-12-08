class FertilizerAdvice {
  const FertilizerAdvice({
    required this.id,
    required this.symptom,
    required this.probableCause,
    required this.recommendation,
    required this.safetyNote,
    this.suggestedFertilizerId,
  });

  final String id;
  final String symptom;
  final String probableCause;
  final String recommendation;
  final String safetyNote;
  final String? suggestedFertilizerId;
}
