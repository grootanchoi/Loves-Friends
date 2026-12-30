import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/logger/app_logger.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/person.dart';
import '../../../l10n/app_localizations.dart';
import '../../discovery/application/discovery_controller.dart';
import 'report_user_dialog.dart';

enum SafetyActionResult { none, blocked, reported, unmatched }

Future<SafetyActionResult> showSafetyActionsSheet(
  BuildContext context,
  WidgetRef ref, {
  required Person person,
  required bool isMatched,
}) async {
  final l10n = AppLocalizations.of(context);
  final selected = await showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    builder: (c) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isMatched)
            ListTile(
              leading: const Icon(Icons.heart_broken_outlined, color: ink),
              title: Text(l10n.safetyUnmatchUser),
              onTap: () => Navigator.pop(c, 'unmatch'),
            ),
          ListTile(
            leading: const Icon(Icons.block_rounded, color: rose),
            title: Text(l10n.safetyBlockUser),
            onTap: () => Navigator.pop(c, 'block'),
          ),
          ListTile(
            leading: const Icon(Icons.flag_outlined, color: rose),
            title: Text(l10n.safetyReportUser),
            onTap: () => Navigator.pop(c, 'report'),
          ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );

  if (selected == null || !context.mounted) return SafetyActionResult.none;

  switch (selected) {
    case 'unmatch':
      final ok = await confirmAndUnmatchUser(context, ref, person);
      return ok ? SafetyActionResult.unmatched : SafetyActionResult.none;
    case 'block':
      final ok = await confirmAndBlockUser(context, ref, person);
      return ok ? SafetyActionResult.blocked : SafetyActionResult.none;
    case 'report':
      final ok = await openReportUserFlow(context, ref, person);
      return ok ? SafetyActionResult.reported : SafetyActionResult.none;
    default:
      return SafetyActionResult.none;
  }
}

Future<bool> confirmAndBlockUser(
  BuildContext context,
  WidgetRef ref,
  Person person,
) async {
  final l10n = AppLocalizations.of(context);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      backgroundColor: paper,
      title: Text(l10n.safetyBlockConfirmTitle(person.name), style: serif(22)),
      content: Text(l10n.safetyBlockConfirmBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(c, false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(c, true),
          child: Text(l10n.confirm),
        ),
      ],
    ),
  );

  if (confirmed != true || !context.mounted) return false;
  try {
    await ref.read(sessionProvider.notifier).blockUser(person);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.safetyBlockedNotice(person.name))),
      );
    }
    return true;
  } catch (e, st) {
    AppLogger.error('Block user failed', error: e, stackTrace: st);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.safetyActionError)),
      );
    }
    return false;
  }
}

Future<bool> confirmAndUnmatchUser(
  BuildContext context,
  WidgetRef ref,
  Person person,
) async {
  final l10n = AppLocalizations.of(context);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      backgroundColor: paper,
      title: Text(l10n.safetyUnmatchConfirmTitle(person.name), style: serif(22)),
      content: Text(l10n.safetyUnmatchConfirmBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(c, false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(c, true),
          child: Text(l10n.confirm),
        ),
      ],
    ),
  );

  if (confirmed != true || !context.mounted) return false;
  try {
    await ref.read(sessionProvider.notifier).unmatchUser(person);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.safetyUnmatchedNotice(person.name))),
      );
    }
    return true;
  } catch (e, st) {
    AppLogger.error('Unmatch user failed', error: e, stackTrace: st);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.safetyActionError)),
      );
    }
    return false;
  }
}

Future<bool> openReportUserFlow(
  BuildContext context,
  WidgetRef ref,
  Person person,
) async {
  final l10n = AppLocalizations.of(context);
  final submission = await showReportUserSheet(context, person: person);
  if (submission == null || !context.mounted) return false;

  try {
    await ref
        .read(sessionProvider.notifier)
        .reportUser(
          person: person,
          reason: submission.reason,
          note: submission.note,
        );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.safetyReportedNotice(person.name))),
      );
    }
    return true;
  } catch (e, st) {
    AppLogger.error('Report user failed', error: e, stackTrace: st);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.safetyActionError)),
      );
    }
    return false;
  }
}
