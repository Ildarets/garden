enum GardenAdviceCategory {
  weather,
  watering,
  soil,
  plantHealth,
  seasonal,
  plantProtection,
}

class GardenAdvice {
  const GardenAdvice({
    required this.id,
    required this.category,
    required this.title,
    required this.description,
    required this.sourceName,
    required this.sourceUrl,
    this.isUrgent = false,
  });

  final String id;
  final GardenAdviceCategory category;
  final String title;
  final String description;
  final String sourceName;
  final String sourceUrl;
  final bool isUrgent;
}
