import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/logger/app_logger.dart';
import '../../../core/media/signed_url_service.dart';
import '../../../core/notifications/push_notification_service.dart';
import '../../../core/widgets/media_widgets.dart';
import '../../../data/models/chat_line.dart';
import '../../../data/models/discovery_filters.dart';
import '../../../data/models/enums.dart';
import '../../../data/models/inbox_thread.dart';
import '../../../data/models/person.dart';
import '../../../data/repositories/chat_repository.dart';
import '../../../data/repositories/discovery_repository.dart';
import '../../../data/repositories/repository_providers.dart';

/// Trạng thái foreground/background của ứng dụng (cập nhật bởi AppLifecycleListener).
final appLifecycleActiveProvider = StateProvider<bool>((ref) => true);

@immutable
class SessionState {
  const SessionState({
    required this.me,
    required this.candidates,
    required this.nextCursor,
    required this.hasMoreCandidates,
    required this.hasSkipped,
    required this.inbox,
    required this.savedIds,
    required this.savedProfiles,
    required this.filters,
    this.busy = false,
    this.loadingMoreCandidates = false,
    this.incomingMatchAlert,
  });

  final Person? me;
  final List<Person> candidates;
  final Map<String, dynamic>? nextCursor;
  final bool hasMoreCandidates;
  final bool hasSkipped;
  final List<InboxThread> inbox;
  final Set<String> savedIds;
  final List<Person> savedProfiles;
  final DiscoveryFilters filters;
  final bool busy;
  final bool loadingMoreCandidates;
  final Person? incomingMatchAlert;

  bool isMatched(String personId) => inbox.any((t) => t.peer.id == personId);

  SessionState copyWith({
    Person? me,
    bool clearMe = false,
    List<Person>? candidates,
    Map<String, dynamic>? nextCursor,
    bool clearNextCursor = false,
    bool? hasMoreCandidates,
    bool? hasSkipped,
    List<InboxThread>? inbox,
    Set<String>? savedIds,
    List<Person>? savedProfiles,
    DiscoveryFilters? filters,
    bool? busy,
    bool? loadingMoreCandidates,
    Person? incomingMatchAlert,
    bool clearIncomingMatchAlert = false,
  }) => SessionState(
    me: clearMe ? null : (me ?? this.me),
    candidates: candidates ?? this.candidates,
    nextCursor: clearNextCursor ? null : (nextCursor ?? this.nextCursor),
    hasMoreCandidates: hasMoreCandidates ?? this.hasMoreCandidates,
    hasSkipped: hasSkipped ?? this.hasSkipped,
    inbox: inbox ?? this.inbox,
    savedIds: savedIds ?? this.savedIds,
    savedProfiles: savedProfiles ?? this.savedProfiles,
    filters: filters ?? this.filters,
    busy: busy ?? this.busy,
    loadingMoreCandidates: loadingMoreCandidates ?? this.loadingMoreCandidates,
    incomingMatchAlert: clearIncomingMatchAlert
        ? null
        : (incomingMatchAlert ?? this.incomingMatchAlert),
  );
}

class SessionNotifier extends AsyncNotifier<SessionState> {
  static const int _pageSize = 20;
  static const int _prefetchThreshold = 5;

  StreamSubscription<String>? _matchSub;
  StreamSubscription<IncomingMessageEvent>? _messageSub;
  final StreamController<IncomingMessageEvent> _incomingBus =
      StreamController<IncomingMessageEvent>.broadcast();
  String? _activeChatPeerId;

  Stream<IncomingMessageEvent> get incomingMessagesStream =>
      _incomingBus.stream;

  void setActiveChatPeer(String? peerId) {
    _activeChatPeerId = peerId;
  }

  void clearActiveChatPeer(String peerId) {
    if (_activeChatPeerId == peerId) {
      _activeChatPeerId = null;
    }
  }

  @override
  Future<SessionState> build() async {
    final authRepo = ref.watch(authRepositoryProvider);
    ref.watch(
      authUserIdProvider.select(
        (asyncId) => asyncId.valueOrNull ?? authRepo.authenticatedUserId,
      ),
    );

    final profileRepo = ref.watch(profileRepositoryProvider);
    final discoveryRepo = ref.watch(discoveryRepositoryProvider);
    final matchRepo = ref.watch(matchRepositoryProvider);
    final bookmarkRepo = ref.watch(bookmarkRepositoryProvider);

    ref.onDispose(_detachRealtime);
    ref.listen<bool>(appLifecycleActiveProvider, (previous, isActive) {
      if (isActive && previous == false) {
        _attachRealtime();
        unawaited(syncOnResume());
      } else if (!isActive) {
        _detachRealtime();
      }
    });

    final me = await profileRepo.getMyProfile();
    final filters = await discoveryRepo.loadFilters();
    final savedIds = await bookmarkRepo.loadSavedIds();

    if (me == null) {
      return SessionState(
        me: null,
        candidates: const [],
        nextCursor: null,
        hasMoreCandidates: false,
        hasSkipped: false,
        inbox: const [],
        savedIds: savedIds,
        savedProfiles: const [],
        filters: filters,
      );
    }

    unawaited(_touchActiveSafely());
    if (authRepo.canSignOut) {
      unawaited(
        ref
            .read(pushNotificationServiceProvider)
            .initializeAndRegister(
              ref.read(notificationSettingsRepositoryProvider),
            ),
      );
    }

    final results = await Future.wait([
      discoveryRepo.fetchCandidates(filters: filters, me: me, limit: _pageSize),
      matchRepo.loadInbox(),
      bookmarkRepo.loadSavedProfiles(),
    ]);

    final page = results[0] as DiscoveryPageResult;
    final inbox = results[1] as List<InboxThread>;
    final savedProfiles = results[2] as List<Person>;

    if (ref.read(appLifecycleActiveProvider)) {
      _attachRealtime();
    }

    return SessionState(
      me: me,
      candidates: page.items,
      nextCursor: page.nextCursor,
      hasMoreCandidates: page.hasMore,
      hasSkipped: page.hasSkipped,
      inbox: inbox,
      savedIds: savedIds,
      savedProfiles: savedProfiles,
      filters: filters,
    );
  }

  void _attachRealtime() {
    _detachRealtime();
    final matchRepo = ref.read(matchRepositoryProvider);
    final chatRepo = ref.read(chatRepositoryProvider);

    _matchSub = matchRepo.watchNewMatches().listen(
      (peerId) => unawaited(_handleIncomingMatch(peerId)),
      onError: (Object e, StackTrace st) {
        AppLogger.warning('Matches realtime stream error', e, st);
      },
    );

    _messageSub = chatRepo.watchIncomingMessages().listen(
      (event) {
        _incomingBus.add(event);
        _handleIncomingMessage(event);
      },
      onError: (Object e, StackTrace st) {
        AppLogger.warning('Messages realtime stream error', e, st);
      },
    );
  }

  void _detachRealtime() {
    unawaited(_matchSub?.cancel());
    _matchSub = null;
    unawaited(_messageSub?.cancel());
    _messageSub = null;
  }

  Future<void> _touchActiveSafely() async {
    try {
      await ref.read(discoveryRepositoryProvider).touchLastActive();
    } catch (e, st) {
      AppLogger.warning('Failed to update last_active_at', e, st);
    }
  }

  Future<void> syncOnResume() async {
    final current = state.valueOrNull;
    if (current == null || current.me == null) return;
    unawaited(_touchActiveSafely());
    try {
      final inbox = await ref.read(matchRepositoryProvider).loadInbox();
      final latest = state.valueOrNull;
      if (latest == null) return;
      state = AsyncData(latest.copyWith(inbox: inbox));
    } catch (e, st) {
      AppLogger.warning('Failed to sync inbox on resume', e, st);
    }
  }

  Future<void> _handleIncomingMatch(String peerId) async {
    final current = state.valueOrNull;
    if (current == null || current.isMatched(peerId)) return;
    try {
      final matchRepo = ref.read(matchRepositoryProvider);
      final inbox = await matchRepo.loadInbox();
      final peer =
          inbox.where((t) => t.peer.id == peerId).firstOrNull?.peer ??
          await matchRepo.getProfileById(peerId);
      final latest = state.valueOrNull;
      if (latest == null) return;
      state = AsyncData(
        latest.copyWith(
          inbox: inbox,
          candidates: latest.candidates
              .where((p) => p.id != peerId)
              .toList(growable: false),
          incomingMatchAlert: peer,
        ),
      );
    } catch (e, st) {
      AppLogger.warning('Failed to handle incoming match $peerId', e, st);
    }
  }

  void clearIncomingMatchAlert() {
    final current = state.valueOrNull;
    if (current == null || current.incomingMatchAlert == null) return;
    state = AsyncData(current.copyWith(clearIncomingMatchAlert: true));
  }

  void _handleIncomingMessage(IncomingMessageEvent event) {
    final current = state.valueOrNull;
    if (current == null) return;
    final isChatOpen = _activeChatPeerId == event.senderId;

    final updatedInbox = <InboxThread>[];
    var found = false;
    for (final thread in current.inbox) {
      if (thread.peer.id == event.senderId) {
        found = true;
        updatedInbox.add(
          thread.copyWith(
            lastMessage: event.message.text,
            lastMessageAt: event.message.time,
            lastMessageMine: false,
            unreadCount: isChatOpen ? 0 : thread.unreadCount + 1,
          ),
        );
      } else {
        updatedInbox.add(thread);
      }
    }

    if (found) {
      updatedInbox.sort((a, b) => b.sortTime.compareTo(a.sortTime));
      state = AsyncData(current.copyWith(inbox: updatedInbox));
    } else {
      unawaited(refreshInbox());
    }
  }

  Future<void> refreshInbox() async {
    final current = state.valueOrNull;
    if (current == null) return;
    try {
      final inbox = await ref.read(matchRepositoryProvider).loadInbox();
      final latest = state.valueOrNull;
      if (latest != null) {
        state = AsyncData(latest.copyWith(inbox: inbox));
      }
    } catch (e, st) {
      AppLogger.warning('Failed to refresh inbox', e, st);
    }
  }

  void onLocalMessageSent(String peerId, ChatLine sent) {
    final current = state.valueOrNull;
    if (current == null) return;
    final updated = current.inbox.map((thread) {
      if (thread.peer.id == peerId) {
        return thread.copyWith(
          lastMessage: sent.text,
          lastMessageAt: sent.time,
          lastMessageMine: true,
        );
      }
      return thread;
    }).toList()..sort((a, b) => b.sortTime.compareTo(a.sortTime));
    state = AsyncData(current.copyWith(inbox: updated));
  }

  void clearUnread(String peerId) {
    final current = state.valueOrNull;
    if (current == null) return;
    final updated = current.inbox
        .map(
          (thread) => thread.peer.id == peerId && thread.unreadCount > 0
              ? thread.copyWith(unreadCount: 0)
              : thread,
        )
        .toList(growable: false);
    state = AsyncData(current.copyWith(inbox: updated));
  }

  Future<void> reload() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(build);
  }

  Future<bool?> choose(Person person, DecisionType decision) async {
    final current = state.valueOrNull;
    if (current == null || current.busy) return null;
    state = AsyncData(current.copyWith(busy: true));
    try {
      final mutual = await ref
          .read(discoveryRepositoryProvider)
          .choose(person, decision);
      final latest = state.valueOrNull ?? current;
      final remaining = latest.candidates
          .where((p) => p.id != person.id)
          .toList(growable: false);
      var inbox = latest.inbox;
      if (mutual) {
        inbox = await ref.read(matchRepositoryProvider).loadInbox();
      }
      state = AsyncData(
        latest.copyWith(
          candidates: remaining,
          hasSkipped: latest.hasSkipped || decision == DecisionType.pass,
          inbox: inbox,
          busy: false,
        ),
      );
      if (remaining.length <= _prefetchThreshold && latest.hasMoreCandidates) {
        unawaited(_loadMoreCandidates());
      }
      return mutual;
    } catch (e, st) {
      AppLogger.error(
        'Failed to submit decision ${decision.dbValue} for ${person.id}',
        error: e,
        stackTrace: st,
      );
      final latest = state.valueOrNull ?? current;
      state = AsyncData(latest.copyWith(busy: false));
      rethrow;
    }
  }

  Future<void> _loadMoreCandidates() async {
    final current = state.valueOrNull;
    if (current == null ||
        current.loadingMoreCandidates ||
        !current.hasMoreCandidates ||
        current.me == null) {
      return;
    }
    state = AsyncData(current.copyWith(loadingMoreCandidates: true));
    try {
      final page = await ref
          .read(discoveryRepositoryProvider)
          .fetchCandidates(
            filters: current.filters,
            me: current.me,
            cursor: current.nextCursor,
            limit: _pageSize,
          );
      final latest = state.valueOrNull;
      if (latest == null) return;
      final existingIds = latest.candidates.map((p) => p.id).toSet();
      final merged = [
        ...latest.candidates,
        ...page.items.where((p) => !existingIds.contains(p.id)),
      ];
      state = AsyncData(
        latest.copyWith(
          candidates: merged,
          nextCursor: page.nextCursor,
          clearNextCursor: page.nextCursor == null,
          hasMoreCandidates: page.hasMore,
          hasSkipped: page.hasSkipped,
          loadingMoreCandidates: false,
        ),
      );
    } catch (e, st) {
      AppLogger.warning('Prefetch candidates failed', e, st);
      final latest = state.valueOrNull;
      if (latest != null) {
        state = AsyncData(latest.copyWith(loadingMoreCandidates: false));
      }
    }
  }

  Future<void> resetSkipped() async {
    final current = state.valueOrNull;
    if (current == null || current.me == null) return;
    final discoveryRepo = ref.read(discoveryRepositoryProvider);
    await discoveryRepo.resetSkipped();
    final page = await discoveryRepo.fetchCandidates(
      filters: current.filters,
      me: current.me,
      limit: _pageSize,
    );
    state = AsyncData(
      current.copyWith(
        candidates: page.items,
        nextCursor: page.nextCursor,
        clearNextCursor: page.nextCursor == null,
        hasMoreCandidates: page.hasMore,
        hasSkipped: page.hasSkipped,
      ),
    );
  }

  Future<bool> toggleBookmark(Person person) async {
    final current = state.valueOrNull;
    if (current == null) return false;
    final bookmarkRepo = ref.read(bookmarkRepositoryProvider);
    final nextSavedIds = await bookmarkRepo.toggleBookmark(person.id);
    final isNowSaved = nextSavedIds.contains(person.id);
    final nextSavedProfiles = isNowSaved
        ? [...current.savedProfiles.where((p) => p.id != person.id), person]
        : current.savedProfiles
              .where((p) => p.id != person.id)
              .toList(growable: false);
    state = AsyncData(
      current.copyWith(
        savedIds: nextSavedIds,
        savedProfiles: nextSavedProfiles,
      ),
    );
    return isNowSaved;
  }

  Future<void> updateFilters(DiscoveryFilters filters) async {
    final current = state.valueOrNull;
    if (current == null || current.me == null) return;
    final discoveryRepo = ref.read(discoveryRepositoryProvider);
    await discoveryRepo.saveFilters(filters);
    final page = await discoveryRepo.fetchCandidates(
      filters: filters,
      me: current.me,
      limit: _pageSize,
    );
    state = AsyncData(
      current.copyWith(
        filters: filters,
        candidates: page.items,
        nextCursor: page.nextCursor,
        clearNextCursor: page.nextCursor == null,
        hasMoreCandidates: page.hasMore,
        hasSkipped: page.hasSkipped,
      ),
    );
  }

  Future<Person> updateProfile(Person profile, {Uint8List? imageBytes}) async {
    final updated = await ref
        .read(profileRepositoryProvider)
        .upsertProfile(profile, imageBytes: imageBytes);
    final current = state.valueOrNull;
    if (current != null) {
      state = AsyncData(current.copyWith(me: updated));
      if (current.me == null && ref.read(authRepositoryProvider).canSignOut) {
        unawaited(
          ref
              .read(pushNotificationServiceProvider)
              .initializeAndRegister(
                ref.read(notificationSettingsRepositoryProvider),
              ),
        );
      }
    }
    return updated;
  }

  Future<void> blockUser(Person person) async {
    await ref.read(safetyRepositoryProvider).blockUser(person.id);
    _removePeerLocally(person.id, removeFromSaved: true);
  }

  Future<void> reportUser({
    required Person person,
    required ReportReason reason,
    String note = '',
  }) async {
    await ref
        .read(safetyRepositoryProvider)
        .reportUser(peerId: person.id, reason: reason, note: note);
    _removePeerLocally(person.id, removeFromSaved: true);
  }

  Future<void> unmatchUser(Person person) async {
    await ref.read(safetyRepositoryProvider).unmatchUser(person.id);
    _removePeerLocally(person.id, removeFromSaved: false);
  }

  Future<void> unblockUser(String peerId) async {
    await ref.read(safetyRepositoryProvider).unblockUser(peerId);
    final current = state.valueOrNull;
    if (current == null || current.me == null) return;
    final page = await ref
        .read(discoveryRepositoryProvider)
        .fetchCandidates(
          filters: current.filters,
          me: current.me,
          limit: _pageSize,
        );
    final latest = state.valueOrNull;
    if (latest != null) {
      state = AsyncData(
        latest.copyWith(
          candidates: page.items,
          nextCursor: page.nextCursor,
          clearNextCursor: page.nextCursor == null,
          hasMoreCandidates: page.hasMore,
          hasSkipped: page.hasSkipped,
        ),
      );
    }
  }

  Future<void> deleteAccount() async {
    final uid = ref.read(authRepositoryProvider).currentUserId;
    await ref.read(safetyRepositoryProvider).deleteAccount();
    await _clearUserCaches(uid);
    await reload();
  }

  Future<void> signOut() async {
    final uid = ref.read(authRepositoryProvider).currentUserId;
    _detachRealtime();
    await ref
        .read(pushNotificationServiceProvider)
        .unregisterOnSignOut(ref.read(notificationSettingsRepositoryProvider));
    await ref.read(authRepositoryProvider).signOut();
    await _clearUserCaches(uid);
    ref.invalidateSelf();
  }

  Future<void> _clearUserCaches(String uid) async {
    ref.read(signedUrlServiceProvider).clearCache();
    Photo.clearBase64Cache();
    try {
      PaintingBinding.instance.imageCache.clear();
      PaintingBinding.instance.imageCache.clearLiveImages();
    } catch (e, st) {
      AppLogger.warning('Failed to clear Flutter image cache', e, st);
    }
    try {
      await DefaultCacheManager().emptyCache();
    } catch (e, st) {
      AppLogger.warning('Failed to clear disk image cache', e, st);
    }
    if (uid.isNotEmpty) {
      try {
        await ref.read(sharedPreferencesProvider).remove('love_friend_v1_$uid');
      } catch (e, st) {
        AppLogger.warning('Failed to clear user prefs for $uid', e, st);
      }
    }
  }

  void _removePeerLocally(String peerId, {required bool removeFromSaved}) {
    final current = state.valueOrNull;
    if (current == null) return;
    final nextSavedIds = removeFromSaved
        ? (Set<String>.from(current.savedIds)..remove(peerId))
        : current.savedIds;
    final nextSavedProfiles = removeFromSaved
        ? current.savedProfiles
              .where((p) => p.id != peerId)
              .toList(growable: false)
        : current.savedProfiles;
    state = AsyncData(
      current.copyWith(
        candidates: current.candidates
            .where((p) => p.id != peerId)
            .toList(growable: false),
        inbox: current.inbox
            .where((t) => t.peer.id != peerId)
            .toList(growable: false),
        savedIds: nextSavedIds,
        savedProfiles: nextSavedProfiles,
      ),
    );
  }
}

final sessionProvider = AsyncNotifierProvider<SessionNotifier, SessionState>(
  SessionNotifier.new,
);

final unreadTotalProvider = Provider<int>((ref) {
  final session = ref.watch(sessionProvider).valueOrNull;
  if (session == null) return 0;
  var total = 0;
  for (final thread in session.inbox) {
    total += thread.unreadCount;
  }
  return total;
});
