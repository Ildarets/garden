import 'package:material_ui/material_ui.dart';
import 'package:urozhay/core/l10n/app_strings.dart';
import 'package:urozhay/features/regions/domain/garden_region.dart';

class DateRegionSelector extends StatelessWidget {
  const DateRegionSelector({
    required this.selectedDate,
    required this.selectedRegion,
    required this.onDateChanged,
    required this.onRegionChanged,
    super.key,
  });

  final DateTime selectedDate;
  final GardenRegion selectedRegion;
  final ValueChanged<DateTime> onDateChanged;
  final ValueChanged<GardenRegion> onRegionChanged;

  @override
  Widget build(BuildContext context) {
    final DateTime today = _dateOnly(DateTime.now());
    final DateTime firstDate = today.subtract(const Duration(days: 30));
    final DateTime lastDate = today.add(const Duration(days: 16));
    final bool canGoBack = selectedDate.isAfter(firstDate);
    final bool canGoForward = selectedDate.isBefore(lastDate);

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final Widget dateSelector = _DateSelector(
          selectedDate: selectedDate,
          firstDate: firstDate,
          lastDate: lastDate,
          canGoBack: canGoBack,
          canGoForward: canGoForward,
          onDateChanged: onDateChanged,
        );
        final Widget regionSelector = FilledButton.tonalIcon(
          key: const ValueKey<String>('region-picker'),
          onPressed: () => _pickRegion(context),
          icon: const Icon(Icons.location_on_outlined),
          label: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              selectedRegion.localizedName(Localizations.localeOf(context)),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        );

        if (constraints.maxWidth >= 720) {
          return Row(
            children: <Widget>[
              Expanded(child: dateSelector),
              const SizedBox(width: 12),
              Expanded(child: regionSelector),
            ],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            dateSelector,
            const SizedBox(height: 10),
            SizedBox(height: 52, child: regionSelector),
          ],
        );
      },
    );
  }

  Future<void> _pickRegion(BuildContext context) async {
    final GardenRegion? region = await showModalBottomSheet<GardenRegion>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (BuildContext context) => FractionallySizedBox(
        heightFactor: 0.82,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: _RegionSheet(selectedRegion: selectedRegion),
          ),
        ),
      ),
    );
    if (region != null) {
      onRegionChanged(region);
    }
  }

  DateTime _dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }
}

class _DateSelector extends StatelessWidget {
  const _DateSelector({
    required this.selectedDate,
    required this.firstDate,
    required this.lastDate,
    required this.canGoBack,
    required this.canGoForward,
    required this.onDateChanged,
  });

  final DateTime selectedDate;
  final DateTime firstDate;
  final DateTime lastDate;
  final bool canGoBack;
  final bool canGoForward;
  final ValueChanged<DateTime> onDateChanged;

  @override
  Widget build(BuildContext context) {
    final AppStrings strings = AppStrings.of(context);
    final MaterialLocalizations material = MaterialLocalizations.of(context);
    final DateTime today = DateTime.now();
    final bool isToday =
        selectedDate.year == today.year &&
        selectedDate.month == today.month &&
        selectedDate.day == today.day;

    return Row(
      children: <Widget>[
        IconButton.filledTonal(
          key: const ValueKey<String>('previous-day'),
          tooltip: strings.previousDay,
          onPressed: canGoBack
              ? () => onDateChanged(
                  selectedDate.subtract(const Duration(days: 1)),
                )
              : null,
          icon: const Icon(Icons.chevron_left),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: OutlinedButton.icon(
            key: const ValueKey<String>('date-picker'),
            onPressed: () => _pickDate(context),
            icon: const Icon(Icons.calendar_month_outlined),
            label: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  material.formatMediumDate(selectedDate),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (isToday)
                  Text(
                    strings.today,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        IconButton.filledTonal(
          key: const ValueKey<String>('next-day'),
          tooltip: strings.nextDay,
          onPressed: canGoForward
              ? () => onDateChanged(selectedDate.add(const Duration(days: 1)))
              : null,
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }

  Future<void> _pickDate(BuildContext context) async {
    final DateTime? date = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: firstDate,
      lastDate: lastDate,
      helpText: AppStrings.of(context).selectDate,
    );
    if (date != null) {
      onDateChanged(date);
    }
  }
}

class _RegionSheet extends StatefulWidget {
  const _RegionSheet({required this.selectedRegion});

  final GardenRegion selectedRegion;

  @override
  State<_RegionSheet> createState() => _RegionSheetState();
}

class _RegionSheetState extends State<_RegionSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final AppStrings strings = AppStrings.of(context);
    final Locale locale = Localizations.localeOf(context);
    final String normalizedQuery = _query.trim().toLowerCase();
    final List<GardenRegion> filtered = GardenRegions.all
        .where(
          (GardenRegion region) =>
              normalizedQuery.isEmpty ||
              region.nameRu.toLowerCase().contains(normalizedQuery) ||
              region.nameEn.toLowerCase().contains(normalizedQuery),
        )
        .toList(growable: false);

    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                strings.regions,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 14),
              TextField(
                key: const ValueKey<String>('region-search'),
                autofocus: true,
                decoration: InputDecoration(
                  hintText: strings.searchRegion,
                  prefixIcon: const Icon(Icons.search),
                ),
                onChanged: (String value) => setState(() => _query = value),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: ListView.builder(
            itemCount: filtered.length,
            itemBuilder: (BuildContext context, int index) {
              final GardenRegion region = filtered[index];
              final bool selected = region.id == widget.selectedRegion.id;
              return ListTile(
                key: ValueKey<String>('region-${region.id}'),
                minTileHeight: 56,
                leading: const Icon(Icons.location_on_outlined),
                title: Text(region.localizedName(locale)),
                trailing: selected
                    ? Icon(
                        Icons.check_circle,
                        color: Theme.of(context).colorScheme.primary,
                      )
                    : null,
                onTap: () => Navigator.of(context).pop(region),
              );
            },
          ),
        ),
      ],
    );
  }
}
