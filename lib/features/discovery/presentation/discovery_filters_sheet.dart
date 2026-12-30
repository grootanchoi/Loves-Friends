import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../data/models/discovery_filters.dart';
import '../../../l10n/app_localizations.dart';

Future<DiscoveryFilters?> showDiscoveryFiltersSheet(
  BuildContext context, {
  required DiscoveryFilters current,
  required String myCity,
}) async {
  var range = RangeValues(current.minAge.toDouble(), current.maxAge.toDouble());
  var local = current.sameCity;
  var limitDistance = current.maxDistanceKm != null;
  var maxDistanceKm = (current.maxDistanceKm ?? 50).toDouble();

  final applied = await showModalBottomSheet<bool>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (c) {
      final l10n = AppLocalizations.of(c);
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: StatefulBuilder(
            builder: (c, update) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.filtersTitle, style: serif(26)),
                const SizedBox(height: 22),
                Text(
                  l10n.filtersAgeRange(range.start.round(), range.end.round()),
                ),
                RangeSlider(
                  min: 18,
                  max: 100,
                  divisions: 82,
                  values: range,
                  onChanged: (v) => update(() => range = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.filtersSameCity),
                  subtitle: Text(myCity),
                  value: local,
                  onChanged: (v) => update(() => local = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.filtersDistanceLimit),
                  subtitle: Text(
                    limitDistance
                        ? l10n.filtersDistanceKm(maxDistanceKm.round())
                        : l10n.filtersDistanceUnlimited,
                  ),
                  value: limitDistance,
                  onChanged: (v) => update(() => limitDistance = v),
                ),
                if (limitDistance)
                  Slider(
                    min: 5,
                    max: 200,
                    divisions: 39,
                    value: maxDistanceKm.clamp(5, 200),
                    label: '${maxDistanceKm.round()} km',
                    onChanged: (v) => update(() => maxDistanceKm = v),
                  ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => Navigator.pop(c, true),
                  child: Text(l10n.filtersApply),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );

  if (applied != true) return null;
  return current.copyWith(
    minAge: range.start.round(),
    maxAge: range.end.round(),
    sameCity: local,
    maxDistanceKm: limitDistance ? maxDistanceKm.round() : null,
    clearMaxDistance: !limitDistance,
  );
}
