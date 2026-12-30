import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/logger/app_logger.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/notification_settings.dart';
import '../../../data/repositories/repository_providers.dart';
import '../../../l10n/app_localizations.dart';

class NotificationSettingsPage extends ConsumerStatefulWidget {
  const NotificationSettingsPage({super.key});

  @override
  ConsumerState<NotificationSettingsPage> createState() =>
      _NotificationSettingsPageState();
}

class _NotificationSettingsPageState
    extends ConsumerState<NotificationSettingsPage> {
  NotificationSettings _settings = const NotificationSettings();
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final loaded = await ref
          .read(notificationSettingsRepositoryProvider)
          .loadSettings();
      if (mounted) {
        setState(() {
          _settings = loaded;
          _loading = false;
        });
      }
    } catch (e, st) {
      AppLogger.warning('Failed to load notification settings', e, st);
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _update(NotificationSettings next) async {
    setState(() {
      _settings = next;
      _saving = true;
    });
    try {
      await ref.read(notificationSettingsRepositoryProvider).saveSettings(next);
    } catch (e, st) {
      AppLogger.error('Failed to save notification settings', error: e, stackTrace: st);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).updateFailed)),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.notificationSettingsTitle, style: serif(22)),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 600),
                    child: Container(
                      decoration: panel(),
                      child: Column(
                        children: [
                          SwitchListTile(
                            title: Text(l10n.notifyMatchesTitle),
                            subtitle: Text(l10n.notifyMatchesSubtitle),
                            value: _settings.notifyMatches,
                            onChanged: _saving
                                ? null
                                : (v) => _update(
                                    _settings.copyWith(notifyMatches: v),
                                  ),
                          ),
                          const Divider(height: 1),
                          SwitchListTile(
                            title: Text(l10n.notifyMessagesTitle),
                            subtitle: Text(l10n.notifyMessagesSubtitle),
                            value: _settings.notifyMessages,
                            onChanged: _saving
                                ? null
                                : (v) => _update(
                                    _settings.copyWith(notifyMessages: v),
                                  ),
                          ),
                          const Divider(height: 1),
                          SwitchListTile(
                            title: Text(l10n.hidePreviewTitle),
                            subtitle: Text(l10n.hidePreviewSubtitle),
                            value: _settings.hideMessagePreview,
                            onChanged: _saving
                                ? null
                                : (v) => _update(
                                    _settings.copyWith(hideMessagePreview: v),
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
