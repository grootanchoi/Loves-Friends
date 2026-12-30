import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';

class DiscoveryEmptyState extends StatelessWidget {
  const DiscoveryEmptyState({
    super.key,
    required this.hasSkipped,
    required this.onOpenFilters,
    required this.onResetSkipped,
  });

  final bool hasSkipped;
  final VoidCallback onOpenFilters;
  final VoidCallback onResetSkipped;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: panel(),
      child: Column(
        children: [
          const Icon(Icons.travel_explore_rounded, size: 40, color: rose),
          const SizedBox(height: 16),
          Text(
            l10n.discoverEmptyTitle,
            textAlign: TextAlign.center,
            style: serif(24),
          ),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 12,
            children: [
              TextButton(
                onPressed: onOpenFilters,
                child: Text(l10n.discoverChangeFilters),
              ),
              if (hasSkipped)
                TextButton(
                  onPressed: onResetSkipped,
                  child: Text(l10n.discoverResetSkipped),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
