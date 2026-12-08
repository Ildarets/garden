import 'package:material_ui/material_ui.dart';
import 'package:urozhay/app/theme/app_theme.dart';
import 'package:urozhay/core/l10n/app_strings.dart';
import 'package:urozhay/features/fertilizers/domain/fertilizer_advice.dart';

class FertilizerAdviceCard extends StatelessWidget {
  const FertilizerAdviceCard({
    required this.advices,
    required this.selectedAdvice,
    required this.onAdviceChanged,
    super.key,
  });

  final List<FertilizerAdvice> advices;
  final FertilizerAdvice selectedAdvice;
  final ValueChanged<String> onAdviceChanged;

  @override
  Widget build(BuildContext context) {
    final AppStrings strings = AppStrings.of(context);
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.sun.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.eco_outlined, color: AppColors.earth),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    strings.fertilizerAdvice,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            DropdownButtonFormField<String>(
              initialValue: selectedAdvice.id,
              isExpanded: true,
              decoration: InputDecoration(labelText: strings.symptom),
              items: advices
                  .map(
                    (FertilizerAdvice advice) => DropdownMenuItem<String>(
                      value: advice.id,
                      child: Text(
                        advice.symptom,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                  .toList(growable: false),
              onChanged: (String? value) {
                if (value != null) {
                  onAdviceChanged(value);
                }
              },
            ),
            const SizedBox(height: 20),
            _AdviceLine(
              icon: Icons.search_outlined,
              label: strings.probableCause,
              text: selectedAdvice.probableCause,
            ),
            const SizedBox(height: 16),
            _AdviceLine(
              icon: Icons.check_circle_outline,
              label: strings.whatToDo,
              text: selectedAdvice.recommendation,
            ),
            const SizedBox(height: 18),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: colors.tertiaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Icon(
                    Icons.health_and_safety_outlined,
                    color: colors.onTertiaryContainer,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        children: <InlineSpan>[
                          TextSpan(
                            text: '${strings.safety}: ',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          TextSpan(text: selectedAdvice.safetyNote),
                        ],
                      ),
                    ),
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

class _AdviceLine extends StatelessWidget {
  const _AdviceLine({
    required this.icon,
    required this.label,
    required this.text,
  });

  final IconData icon;
  final String label;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(icon, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(label, style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 4),
              Text(text),
            ],
          ),
        ),
      ],
    );
  }
}
