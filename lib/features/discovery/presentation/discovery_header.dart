import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/brand.dart';
import '../../../l10n/app_localizations.dart';

class DiscoveryHeader extends StatelessWidget {
  const DiscoveryHeader({
    super.key,
    required this.wide,
    required this.city,
    required this.friendship,
    required this.onModeChanged,
    required this.onOpenFilters,
  });

  final bool wide;
  final String city;
  final bool friendship;
  final ValueChanged<bool> onModeChanged;
  final VoidCallback onOpenFilters;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final modeSelector = Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xffeeeae3),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final isFriend in [false, true])
            InkWell(
              borderRadius: BorderRadius.circular(30),
              onTap: () => onModeChanged(isFriend),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: EdgeInsets.symmetric(
                  horizontal: wide ? 18 : 13,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: friendship == isFriend ? white : Colors.transparent,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: friendship == isFriend
                      ? const [
                          BoxShadow(
                            color: Color(0x13000000),
                            blurRadius: 5,
                            offset: Offset(0, 2),
                          ),
                        ]
                      : const [],
                ),
                child: Row(
                  children: [
                    Icon(
                      isFriend ? Icons.people_outline : Icons.favorite_border,
                      size: 17,
                      color: friendship == isFriend ? rose : muted,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      isFriend ? l10n.modeFriend : l10n.modeDate,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: friendship == isFriend ? rose : muted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );

    final filterButton = OutlinedButton.icon(
      onPressed: onOpenFilters,
      icon: const Icon(Icons.tune_rounded, size: 17),
      label: Text(l10n.filterButton),
      style: OutlinedButton.styleFrom(
        foregroundColor: ink,
        side: const BorderSide(color: line),
        backgroundColor: white,
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
      ),
    );

    final heading = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.navDiscover, style: serif(wide ? 44 : 34)),
            const SizedBox(width: 7),
            const Sparkles(),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.location_on_outlined, color: rose, size: 16),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                city,
                style: const TextStyle(color: muted, fontSize: 13),
              ),
            ),
          ],
        ),
      ],
    );

    if (wide) {
      return Row(
        children: [
          Expanded(child: heading),
          modeSelector,
          const SizedBox(width: 12),
          filterButton,
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        heading,
        const SizedBox(height: 14),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          runSpacing: 6,
          children: [modeSelector, filterButton],
        ),
      ],
    );
  }
}
