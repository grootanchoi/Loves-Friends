import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/media_widgets.dart';
import '../../../core/widgets/profile_details.dart';
import '../../../data/models/inbox_thread.dart';
import '../../../data/models/person.dart';
import '../../../l10n/app_localizations.dart';
import '../../chat/presentation/chat_page.dart';
import '../../discovery/application/discovery_controller.dart';
import '../../safety/presentation/safety_actions.dart';

class ConnectionsPage extends ConsumerStatefulWidget {
  const ConnectionsPage({super.key, required this.inbox});

  final bool inbox;

  @override
  ConsumerState<ConnectionsPage> createState() => _ConnectionsPageState();
}

class _ConnectionsPageState extends ConsumerState<ConnectionsPage> {
  bool _showSaved = false;

  void _openChat(Person person) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ChatPage(person: person)),
    );
  }

  void _openDetailsSheet(Person person, SessionState session) {
    final l10n = AppLocalizations.of(context);
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (c) => FractionallySizedBox(
        heightFactor: .84,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Center(child: Avatar(person.photo, size: 88)),
            const SizedBox(height: 16),
            ProfileDetails(person),
            const SizedBox(height: 12),
            if (session.isMatched(person.id))
              FilledButton.icon(
                onPressed: () {
                  Navigator.pop(c);
                  _openChat(person);
                },
                icon: const Icon(Icons.chat_bubble_outline),
                label: Text(l10n.matchDialogMessage),
              ),
            if (session.savedIds.contains(person.id))
              TextButton(
                onPressed: () async {
                  await ref
                      .read(sessionProvider.notifier)
                      .toggleBookmark(person);
                  if (c.mounted) Navigator.pop(c);
                },
                child: Text(l10n.unsaveProfile),
              ),
            TextButton.icon(
              onPressed: () async {
                Navigator.pop(c);
                await showSafetyActionsSheet(
                  context,
                  ref,
                  person: person,
                  isMatched: session.isMatched(person.id),
                );
              },
              icon: const Icon(Icons.shield_outlined, size: 18),
              label: Text(l10n.safetyActionsTooltip),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final session = ref.watch(sessionProvider).valueOrNull;
    if (session == null) return const SizedBox.shrink();

    final inboxMode = widget.inbox;
    final viewingSaved = _showSaved && !inboxMode;
    final threads = session.inbox;
    final savedProfiles = session.savedProfiles;
    final isEmpty = viewingSaved ? savedProfiles.isEmpty : threads.isEmpty;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 32),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  inboxMode ? l10n.navMessages : l10n.navConnections,
                  style: serif(36),
                ),
                const SizedBox(height: 18),
                if (!inboxMode)
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final isSavedTab in [false, true])
                        ChoiceChip(
                          selected: _showSaved == isSavedTab,
                          showCheckmark: false,
                          label: Text(
                            isSavedTab
                                ? l10n.tabSavedCount(session.savedIds.length)
                                : l10n.tabMatchedCount(threads.length),
                          ),
                          onSelected: (_) =>
                              setState(() => _showSaved = isSavedTab),
                        ),
                    ],
                  ),
                const SizedBox(height: 16),
                if (isEmpty)
                  _EmptyConnectionsCard(inbox: inboxMode, saved: viewingSaved),
                if (viewingSaved)
                  for (final person in savedProfiles)
                    _buildPersonTile(
                      person: person,
                      subtitle: person.city,
                      inboxMode: false,
                      unreadCount: 0,
                      onTap: () => _openDetailsSheet(person, session),
                    )
                else
                  for (final InboxThread thread in threads)
                    _buildPersonTile(
                      person: thread.peer,
                      subtitle: inboxMode
                          ? (thread.lastMessage ?? l10n.openConversation)
                          : thread.peer.city,
                      inboxMode: inboxMode,
                      unreadCount: inboxMode ? thread.unreadCount : 0,
                      onTap: () => inboxMode
                          ? _openChat(thread.peer)
                          : _openDetailsSheet(thread.peer, session),
                    ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPersonTile({
    required Person person,
    required String subtitle,
    required bool inboxMode,
    required int unreadCount,
    required VoidCallback onTap,
  }) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    decoration: panel(),
    child: ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      leading: Avatar(person.photo, size: 52),
      title: Text(person.name, style: serif(20)),
      subtitle: Text(
        subtitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: unreadCount > 0
            ? const TextStyle(fontWeight: FontWeight.w600, color: ink)
            : null,
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (unreadCount > 0) ...[
            Badge.count(count: unreadCount, backgroundColor: rose),
            const SizedBox(width: 8),
          ],
          Icon(
            inboxMode ? Icons.chevron_right : Icons.arrow_forward_rounded,
            color: rose,
          ),
        ],
      ),
      onTap: onTap,
    ),
  );
}

class _EmptyConnectionsCard extends StatelessWidget {
  const _EmptyConnectionsCard({required this.inbox, required this.saved});

  final bool inbox;
  final bool saved;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      decoration: panel(),
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 42),
      child: Column(
        children: [
          Icon(
            inbox
                ? Icons.forum_outlined
                : saved
                ? Icons.bookmark_border
                : Icons.favorite_border,
            size: 40,
            color: rose,
          ),
          const SizedBox(height: 16),
          Text(
            inbox
                ? l10n.emptyInboxTitle
                : saved
                ? l10n.emptySavedTitle
                : l10n.emptyMatchedTitle,
            style: serif(22),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            saved ? l10n.emptySavedSubtitle : l10n.emptyMatchedSubtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(color: muted),
          ),
        ],
      ),
    );
  }
}
