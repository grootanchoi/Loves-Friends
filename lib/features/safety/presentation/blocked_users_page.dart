import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/logger/app_logger.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/media_widgets.dart';
import '../../../data/models/person.dart';
import '../../../data/repositories/repository_providers.dart';
import '../../../l10n/app_localizations.dart';
import '../../discovery/application/discovery_controller.dart';

class BlockedUsersPage extends ConsumerStatefulWidget {
  const BlockedUsersPage({super.key});

  @override
  ConsumerState<BlockedUsersPage> createState() => _BlockedUsersPageState();
}

class _BlockedUsersPageState extends ConsumerState<BlockedUsersPage> {
  late Future<List<Person>> _future;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _future = ref.read(safetyRepositoryProvider).loadBlockedUsers();
  }

  Future<void> _unblock(Person person) async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      await ref.read(sessionProvider.notifier).unblockUser(person.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.unblockedNotice(person.name))),
      );
      setState(() {
        _future = ref.read(safetyRepositoryProvider).loadBlockedUsers();
      });
    } catch (e, st) {
      AppLogger.error('Unblock user failed', error: e, stackTrace: st);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.safetyActionError)),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.blockedListTitle, style: serif(22))),
      body: FutureBuilder<List<Person>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: TextButton(
                onPressed: () => setState(() {
                  _future = ref
                      .read(safetyRepositoryProvider)
                      .loadBlockedUsers();
                }),
                child: Text(l10n.retry),
              ),
            );
          }
          final users = snapshot.data ?? const [];
          if (users.isEmpty) {
            return Center(
              child: Text(
                l10n.blockedListEmpty,
                style: const TextStyle(color: muted),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: users.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (_, i) {
              final p = users[i];
              return Container(
                decoration: panel(),
                child: ListTile(
                  leading: Avatar(p.photo, size: 46),
                  title: Text(p.name, style: serif(19)),
                  subtitle: Text(p.city),
                  trailing: TextButton(
                    onPressed: _busy ? null : () => _unblock(p),
                    child: Text(l10n.unblockAction),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
