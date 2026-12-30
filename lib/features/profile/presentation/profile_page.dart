import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/logger/app_logger.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/media_widgets.dart';
import '../../../core/widgets/profile_details.dart';
import '../../../data/models/person.dart';
import '../../../data/repositories/repository_providers.dart';
import '../../../l10n/app_localizations.dart';
import '../../discovery/application/discovery_controller.dart';
import '../../safety/presentation/blocked_users_page.dart';
import '../../safety/presentation/delete_account_page.dart';
import '../../safety/presentation/legal_document_page.dart';
import 'notification_settings_page.dart';
import 'profile_editor_page.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key, required this.me});

  final Person me;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final authRepo = ref.watch(authRepositoryProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(22),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.myProfileTitle, style: serif(34)),
              const SizedBox(height: 24),
              Center(child: Avatar(me.photo, size: 100)),
              const SizedBox(height: 12),
              Text(
                '${me.name}, ${me.age}',
                textAlign: TextAlign.center,
                style: serif(27),
              ),
              Text(
                me.city,
                textAlign: TextAlign.center,
                style: const TextStyle(color: muted),
              ),
              const SizedBox(height: 15),
              Center(
                child: FilledButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ProfileEditorPage(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.edit_outlined, size: 17),
                  label: Text(l10n.editProfile),
                ),
              ),
              const SizedBox(height: 20),
              ProfileDetails(me),
              const SizedBox(height: 18),
              Container(
                decoration: panel(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 16, 18, 6),
                      child: Text(
                        l10n.profileSafetySection.toUpperCase(),
                        style: label(rose),
                      ),
                    ),
                    ListTile(
                      leading: const Icon(
                        Icons.notifications_outlined,
                        color: ink,
                      ),
                      title: Text(l10n.notificationSettingsTitle),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const NotificationSettingsPage(),
                        ),
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.block_rounded, color: ink),
                      title: Text(l10n.blockedListTitle),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const BlockedUsersPage(),
                        ),
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.shield_outlined, color: ink),
                      title: Text(l10n.communityGuidelinesTitle),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const LegalDocumentPage(
                            type: LegalDocumentType.communityGuidelines,
                          ),
                        ),
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(
                        Icons.description_outlined,
                        color: ink,
                      ),
                      title: Text(l10n.termsAndPrivacyTitle),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const LegalDocumentPage(
                            type: LegalDocumentType.termsAndPrivacy,
                          ),
                        ),
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: Icon(
                        Icons.delete_forever_outlined,
                        color: Colors.red.shade700,
                      ),
                      title: Text(
                        l10n.deleteAccountTitle,
                        style: TextStyle(color: Colors.red.shade700),
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const DeleteAccountPage(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              if (!authRepo.canSignOut)
                Text(
                  l10n.demoModeNotice,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 13, color: muted),
                ),
              if (authRepo.canSignOut)
                TextButton(
                  onPressed: () async {
                    try {
                      await ref.read(sessionProvider.notifier).signOut();
                    } catch (e, st) {
                      AppLogger.error('Sign out failed', error: e, stackTrace: st);
                    }
                  },
                  child: Text(l10n.signOut),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
