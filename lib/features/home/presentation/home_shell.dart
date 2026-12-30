import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_exceptions.dart';
import '../../../core/notifications/push_notification_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/enums.dart';
import '../../../data/models/person.dart';
import '../../../data/repositories/repository_providers.dart';
import '../../../l10n/app_localizations.dart';
import '../../chat/presentation/chat_page.dart';
import '../../connections/presentation/connections_page.dart';
import '../../connections/presentation/match_dialog.dart';
import '../../discovery/application/discovery_controller.dart';
import '../../discovery/presentation/discovery_page.dart';
import '../../profile/presentation/profile_editor_page.dart';
import '../../profile/presentation/profile_page.dart';
import 'home_top_bar.dart';

class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  int _page = 0;
  late final AppLifecycleListener _lifecycleListener;
  StreamSubscription<PushRouteEvent>? _pushRouteSub;

  static const _icons = [
    Icons.explore_outlined,
    Icons.favorite_border_rounded,
    Icons.chat_bubble_outline_rounded,
    Icons.person_outline_rounded,
  ];

  @override
  void initState() {
    super.initState();
    _lifecycleListener = AppLifecycleListener(
      onResume: () => _setActive(true),
      onInactive: () => _setActive(false),
      onHide: () => _setActive(false),
      onPause: () => _setActive(false),
    );
    _pushRouteSub = ref
        .read(pushNotificationServiceProvider)
        .routeEvents
        .listen(_handlePushRoute);
  }

  @override
  void dispose() {
    _pushRouteSub?.cancel();
    _lifecycleListener.dispose();
    super.dispose();
  }

  Future<void> _handlePushRoute(PushRouteEvent event) async {
    if (!mounted) return;
    if (event.type == PushRouteType.match) {
      setState(() => _page = 1);
      await ref.read(sessionProvider.notifier).refreshInbox();
      return;
    }
    final session = ref.read(sessionProvider).valueOrNull;
    final peer =
        session?.inbox
            .where((t) => t.peer.id == event.peerId)
            .firstOrNull
            ?.peer ??
        await ref.read(matchRepositoryProvider).getProfileById(event.peerId);
    if (peer != null && mounted) {
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ChatPage(person: peer)),
      );
    }
  }

  void _setActive(bool active) {
    if (!mounted) return;
    final notifier = ref.read(appLifecycleActiveProvider.notifier);
    if (notifier.state != active) {
      notifier.state = active;
    }
  }

  void _notify(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
      );
  }

  Future<void> _showMutualMatch(Person me, Person matchedPerson) async {
    final openChat = await showMatchDialog(
      context,
      me: me,
      matchedPerson: matchedPerson,
    );
    if (openChat == true && mounted) {
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ChatPage(person: matchedPerson)),
      );
    }
  }

  Future<void> _choose(Person person, DecisionType decision) async {
    final l10n = AppLocalizations.of(context);
    try {
      final mutual = await ref
          .read(sessionProvider.notifier)
          .choose(person, decision);
      if (mutual == null || !mounted) return;

      if (mutual) {
        final me = ref.read(sessionProvider).valueOrNull?.me;
        if (me == null) return;
        await _showMutualMatch(me, person);
      } else if (decision == DecisionType.like) {
        _notify(l10n.likeSent(person.name));
      }
    } on RateLimitException catch (e) {
      _notify(
        e.kind == RateLimitKind.likes
            ? l10n.rateLimitLikes
            : l10n.rateLimitMessages,
      );
    } catch (_) {
      _notify(l10n.updateFailed);
    }
  }

  Future<void> _toggleSave(Person person) async {
    final l10n = AppLocalizations.of(context);
    final isNowSaved = await ref
        .read(sessionProvider.notifier)
        .toggleBookmark(person);
    _notify(isNowSaved ? l10n.profileSaved(person.name) : l10n.profileUnsaved);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sessionAsync = ref.watch(sessionProvider);
    final unreadTotal = ref.watch(unreadTotalProvider);

    ref.listen<AsyncValue<SessionState>>(sessionProvider, (previous, next) {
      final prevAlert = previous?.valueOrNull?.incomingMatchAlert;
      final nextState = next.valueOrNull;
      final nextAlert = nextState?.incomingMatchAlert;
      if (nextAlert != null && nextAlert != prevAlert && nextState?.me != null) {
        ref.read(sessionProvider.notifier).clearIncomingMatchAlert();
        _showMutualMatch(nextState!.me!, nextAlert);
      }
    });

    return sessionAsync.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (_, _) => Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.loadDataFailed),
              TextButton(
                onPressed: () => ref.read(sessionProvider.notifier).reload(),
                child: Text(l10n.retry),
              ),
            ],
          ),
        ),
      ),
      data: (session) {
        final me = session.me;
        if (me == null) {
          return ProfileEditorPage(
            onCreated: () => ref.read(sessionProvider.notifier).reload(),
          );
        }

        final titles = [
          l10n.navDiscover,
          l10n.navConnections,
          l10n.navMessages,
          l10n.navProfile,
        ];
        final wide = MediaQuery.sizeOf(context).width >= 760;

        return Scaffold(
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                HomeTopBar(
                  wide: wide,
                  page: _page,
                  avatarPhoto: me.photo,
                  titles: titles,
                  icons: _icons,
                  unreadCount: unreadTotal,
                  onSelectPage: (i) => setState(() => _page = i),
                ),
                Expanded(
                  child: switch (_page) {
                    0 => DiscoveryPage(
                      onChoose: _choose,
                      onSave: _toggleSave,
                    ),
                    1 || 2 => ConnectionsPage(
                      key: ValueKey(_page),
                      inbox: _page == 2,
                    ),
                    _ => ProfilePage(me: me),
                  },
                ),
              ],
            ),
          ),
          bottomNavigationBar: wide
              ? null
              : DecoratedBox(
                  decoration: const BoxDecoration(
                    border: Border(top: BorderSide(color: line)),
                  ),
                  child: NavigationBar(
                    backgroundColor: white,
                    indicatorColor: pale,
                    height: 60,
                    selectedIndex: _page,
                    onDestinationSelected: (i) => setState(() => _page = i),
                    destinations: [
                      for (var i = 0; i < 4; i++)
                        NavigationDestination(
                          icon: i == 2 && unreadTotal > 0
                              ? Badge.count(
                                  count: unreadTotal,
                                  backgroundColor: rose,
                                  child: Icon(_icons[i], color: muted, size: 21),
                                )
                              : Icon(_icons[i], color: muted, size: 21),
                          selectedIcon: i == 2 && unreadTotal > 0
                              ? Badge.count(
                                  count: unreadTotal,
                                  backgroundColor: rose,
                                  child: Icon(_icons[i], color: rose, size: 21),
                                )
                              : Icon(_icons[i], color: rose, size: 21),
                          label: titles[i],
                        ),
                    ],
                  ),
                ),
        );
      },
    );
  }
}
