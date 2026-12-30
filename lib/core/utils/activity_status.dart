import '../../l10n/app_localizations.dart';

class ActivityDisplay {
  const ActivityDisplay({required this.label, required this.isOnline});

  final String label;
  final bool isOnline;
}

ActivityDisplay? formatLastActive(
  AppLocalizations l10n,
  DateTime? lastActiveAt, [
  DateTime? now,
]) {
  if (lastActiveAt == null) return null;
  final current = now ?? DateTime.now();
  final diff = current.difference(lastActiveAt);
  if (diff.isNegative || diff.inMinutes < 5) {
    return ActivityDisplay(label: l10n.activeNow, isOnline: true);
  }
  if (diff.inMinutes < 60) {
    return ActivityDisplay(
      label: l10n.activeMinutesAgo(diff.inMinutes),
      isOnline: false,
    );
  }
  if (diff.inHours < 24) {
    return ActivityDisplay(
      label: l10n.activeHoursAgo(diff.inHours),
      isOnline: false,
    );
  }
  return ActivityDisplay(
    label: l10n.activeDaysAgo(diff.inDays),
    isOnline: false,
  );
}
