import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/logger/app_logger.dart';
import '../../../core/widgets/profile_details.dart';
import '../../../data/models/enums.dart';
import '../../../data/models/person.dart';
import '../../../l10n/app_localizations.dart';
import '../../safety/presentation/safety_actions.dart';
import '../application/discovery_controller.dart';
import 'discovery_empty_state.dart';
import 'discovery_filters_sheet.dart';
import 'discovery_header.dart';
import 'profile_card.dart';

class DiscoveryPage extends ConsumerWidget {
  const DiscoveryPage({
    super.key,
    required this.onChoose,
    required this.onSave,
  });

  final Future<void> Function(Person person, DecisionType decision) onChoose;
  final Future<void> Function(Person person) onSave;

  Future<void> _openFilters(BuildContext context, WidgetRef ref) async {
    final session = ref.read(sessionProvider).valueOrNull;
    if (session == null || session.me == null) return;
    final next = await showDiscoveryFiltersSheet(
      context,
      current: session.filters,
      myCity: session.me!.city,
    );
    if (next != null) {
      await ref.read(sessionProvider.notifier).updateFilters(next);
    }
  }

  Future<void> _resetSkipped(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    try {
      await ref.read(sessionProvider.notifier).resetSkipped();
    } catch (e, st) {
      AppLogger.error('Reset skipped failed', error: e, stackTrace: st);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.discoverResetError)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider).valueOrNull;
    if (session == null || session.me == null) return const SizedBox.shrink();
    final currentPerson = session.candidates.firstOrNull;

    return LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth >= 760;
        final photoHeight = wide
            ? (MediaQuery.sizeOf(context).height * .52).clamp(350.0, 530.0)
            : math.min(530.0, math.max(285.0, box.maxHeight - 255));

        final card = currentPerson == null
            ? null
            : ProfileCard(
                key: ValueKey(currentPerson.id),
                person: currentPerson,
                height: photoHeight,
                busy: session.busy,
                saved: session.savedIds.contains(currentPerson.id),
                friendship: session.filters.friendship,
                onChoose: (like) => onChoose(
                  currentPerson,
                  like ? DecisionType.like : DecisionType.pass,
                ),
                onSave: () => onSave(currentPerson),
                onSafety: () => showSafetyActionsSheet(
                  context,
                  ref,
                  person: currentPerson,
                  isMatched: false,
                ),
                onInfo: () => showModalBottomSheet(
                  context: context,
                  showDragHandle: true,
                  isScrollControlled: true,
                  builder: (c) => FractionallySizedBox(
                    heightFactor: .78,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ProfileDetails(currentPerson),
                          const SizedBox(height: 12),
                          TextButton.icon(
                            onPressed: () async {
                              Navigator.pop(c);
                              await showSafetyActionsSheet(
                                context,
                                ref,
                                person: currentPerson,
                                isMatched: false,
                              );
                            },
                            icon: const Icon(Icons.flag_outlined, size: 18),
                            label: Text(
                              AppLocalizations.of(c).safetyReportUser,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );

        return SingleChildScrollView(
          key: const PageStorageKey('discovery'),
          padding: EdgeInsets.fromLTRB(
            wide ? 36 : 18,
            wide ? 30 : 16,
            wide ? 36 : 18,
            28,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1040),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DiscoveryHeader(
                    wide: wide,
                    city: session.me!.city,
                    friendship: session.filters.friendship,
                    onModeChanged: (friendship) => ref
                        .read(sessionProvider.notifier)
                        .updateFilters(
                          session.filters.copyWith(friendship: friendship),
                        ),
                    onOpenFilters: () => _openFilters(context, ref),
                  ),
                  SizedBox(height: wide ? 24 : 16),
                  if (currentPerson == null)
                    DiscoveryEmptyState(
                      hasSkipped: session.hasSkipped,
                      onOpenFilters: () => _openFilters(context, ref),
                      onResetSkipped: () => _resetSkipped(context, ref),
                    )
                  else if (wide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 54, child: card!),
                        const SizedBox(width: 24),
                        Expanded(flex: 46, child: ProfileDetails(currentPerson)),
                      ],
                    )
                  else ...[
                    card!,
                    const SizedBox(height: 18),
                    ProfileDetails(currentPerson),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
