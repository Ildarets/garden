import 'package:material_ui/material_ui.dart';
import 'package:urozhay/app/theme/app_theme.dart';
import 'package:urozhay/features/advice/domain/garden_advice.dart';

class GardenAdviceSection extends StatelessWidget {
  const GardenAdviceSection({required this.advices, super.key});

  final List<GardenAdvice> advices;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text('Советы дня', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 4),
        Text(
          'С учётом даты, региона и актуальной погоды',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        ...advices.map(
          (GardenAdvice advice) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _GardenAdviceCard(advice: advice),
          ),
        ),
      ],
    );
  }
}

class _GardenAdviceCard extends StatelessWidget {
  const _GardenAdviceCard({required this.advice});

  final GardenAdvice advice;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final Color accent = advice.isUrgent ? AppColors.frost : colors.primary;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(_iconFor(advice.category), color: accent),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    _categoryName(advice.category),
                    style: Theme.of(context).textTheme.labelMedium
                        ?.copyWith(color: accent, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    advice.title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 7),
                  Text(advice.description),
                  const SizedBox(height: 10),
                  Text(
                    'Источник: ${advice.sourceName}',
                    key: ValueKey<String>('garden-advice-source-${advice.id}'),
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

  IconData _iconFor(GardenAdviceCategory category) {
    return switch (category) {
      GardenAdviceCategory.weather => Icons.cloud_outlined,
      GardenAdviceCategory.watering => Icons.water_drop_outlined,
      GardenAdviceCategory.soil => Icons.layers_outlined,
      GardenAdviceCategory.plantHealth => Icons.eco_outlined,
      GardenAdviceCategory.seasonal => Icons.calendar_month_outlined,
      GardenAdviceCategory.plantProtection => Icons.health_and_safety_outlined,
    };
  }

  String _categoryName(GardenAdviceCategory category) {
    return switch (category) {
      GardenAdviceCategory.weather => 'ПОГОДА',
      GardenAdviceCategory.watering => 'ПОЛИВ',
      GardenAdviceCategory.soil => 'ПОЧВА И МУЛЬЧА',
      GardenAdviceCategory.plantHealth => 'ЗДОРОВЬЕ РАСТЕНИЙ',
      GardenAdviceCategory.seasonal => 'СЕЗОННЫЕ РАБОТЫ',
      GardenAdviceCategory.plantProtection => 'ЗАЩИТА РАСТЕНИЙ',
    };
  }
}
