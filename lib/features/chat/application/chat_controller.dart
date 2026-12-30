import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exceptions.dart';
import '../../../core/logger/app_logger.dart';
import '../../../data/models/chat_line.dart';
import '../../../data/repositories/chat_repository.dart';
import '../../../data/repositories/repository_providers.dart';
import '../../discovery/application/discovery_controller.dart';

enum ChatErrorType { loadFailed, sendFailed, rateLimited }

@immutable
class ChatState {
  const ChatState({
    this.lines = const [],
    this.loading = true,
    this.loadingOlder = false,
    this.hasMore = false,
    this.nextCursor,
    this.error,
  });

  final List<ChatLine> lines;
  final bool loading;
  final bool loadingOlder;
  final bool hasMore;
  final DateTime? nextCursor;
  final ChatErrorType? error;

  ChatState copyWith({
    List<ChatLine>? lines,
    bool? loading,
    bool? loadingOlder,
    bool? hasMore,
    DateTime? nextCursor,
    bool clearNextCursor = false,
    ChatErrorType? error,
    bool clearError = false,
  }) => ChatState(
    lines: lines ?? this.lines,
    loading: loading ?? this.loading,
    loadingOlder: loadingOlder ?? this.loadingOlder,
    hasMore: hasMore ?? this.hasMore,
    nextCursor: clearNextCursor ? null : (nextCursor ?? this.nextCursor),
    error: clearError ? null : (error ?? this.error),
  );
}

class ChatController extends AutoDisposeFamilyNotifier<ChatState, String> {
  static const int _pageSize = 30;

  int _version = 0;
  int _localSeq = 0;
  StreamSubscription<IncomingMessageEvent>? _incomingSub;

  @override
  ChatState build(String peerId) {
    final sessionNotifier = ref.read(sessionProvider.notifier);
    sessionNotifier.setActiveChatPeer(peerId);

    _incomingSub?.cancel();
    _incomingSub = sessionNotifier.incomingMessagesStream.listen((event) {
      if (event.senderId == peerId) {
        _appendIncoming(event.message);
        unawaited(_markReadSafely());
      }
    });

    ref.listen<bool>(appLifecycleActiveProvider, (previous, isActive) {
      if (isActive && previous == false) {
        unawaited(loadInitial());
      }
    });

    ref.onDispose(() {
      unawaited(_incomingSub?.cancel());
      _incomingSub = null;
      _version++;
      sessionNotifier.clearActiveChatPeer(peerId);
    });

    Future.microtask(loadInitial);
    return const ChatState();
  }

  Future<void> loadInitial() async {
    final ticket = ++_version;
    try {
      final page = await ref
          .read(chatRepositoryProvider)
          .loadMessages(arg, limit: _pageSize);
      if (ticket != _version) return;

      final pendingLocal = state.lines
          .where((l) => l.status != MessageStatus.sent)
          .toList();
      final merged = _mergeUnique([...page.items, ...pendingLocal]);

      state = state.copyWith(
        lines: merged,
        loading: false,
        hasMore: page.hasMore,
        nextCursor: page.nextCursor,
        clearNextCursor: page.nextCursor == null,
        clearError: true,
      );
      unawaited(_markReadSafely());
    } catch (e, st) {
      if (ticket != _version) return;
      AppLogger.error(
        'Failed to load messages for peer $arg',
        error: e,
        stackTrace: st,
      );
      state = state.copyWith(loading: false, error: ChatErrorType.loadFailed);
    }
  }

  Future<void> loadOlder() async {
    if (state.loadingOlder || !state.hasMore || state.nextCursor == null) {
      return;
    }
    state = state.copyWith(loadingOlder: true);
    try {
      final page = await ref
          .read(chatRepositoryProvider)
          .loadMessages(arg, before: state.nextCursor, limit: _pageSize);
      final merged = _mergeUnique([...page.items, ...state.lines]);
      state = state.copyWith(
        lines: merged,
        loadingOlder: false,
        hasMore: page.hasMore,
        nextCursor: page.nextCursor,
        clearNextCursor: page.nextCursor == null,
      );
    } catch (e, st) {
      AppLogger.warning('Failed to load older messages for $arg', e, st);
      state = state.copyWith(loadingOlder: false);
    }
  }

  Future<bool> send(String rawBody) async {
    final body = rawBody.trim();
    if (body.isEmpty) return false;

    final localId =
        'local_${DateTime.now().microsecondsSinceEpoch}_${++_localSeq}';
    final optimistic = ChatLine(
      body,
      true,
      DateTime.now(),
      id: localId,
      status: MessageStatus.sending,
    );

    state = state.copyWith(
      lines: [...state.lines, optimistic],
      clearError: true,
    );

    return _deliverOptimistic(localId, body);
  }

  Future<void> retry(String localId) async {
    final target = state.lines.where((l) => l.id == localId).firstOrNull;
    if (target == null || target.status != MessageStatus.failed) return;

    state = state.copyWith(
      lines: state.lines
          .map(
            (l) => l.id == localId
                ? l.copyWith(status: MessageStatus.sending)
                : l,
          )
          .toList(growable: false),
      clearError: true,
    );
    await _deliverOptimistic(localId, target.text);
  }

  Future<bool> _deliverOptimistic(String localId, String body) async {
    try {
      final sent = await ref.read(chatRepositoryProvider).sendMessage(arg, body);
      final replaced = state.lines
          .map((l) => l.id == localId ? sent : l)
          .toList(growable: false);
      state = state.copyWith(lines: _mergeUnique(replaced), clearError: true);
      ref.read(sessionProvider.notifier).onLocalMessageSent(arg, sent);
      return true;
    } catch (e, st) {
      AppLogger.error(
        'Failed to send message to peer $arg',
        error: e,
        stackTrace: st,
      );
      final errorType =
          e is RateLimitException && e.kind == RateLimitKind.messages
          ? ChatErrorType.rateLimited
          : ChatErrorType.sendFailed;
      state = state.copyWith(
        lines: state.lines
            .map(
              (l) => l.id == localId
                  ? l.copyWith(status: MessageStatus.failed)
                  : l,
            )
            .toList(growable: false),
        error: errorType,
      );
      return false;
    }
  }

  void _appendIncoming(ChatLine message) {
    state = state.copyWith(lines: _mergeUnique([...state.lines, message]));
  }

  Future<void> _markReadSafely() async {
    try {
      await ref.read(chatRepositoryProvider).markAsRead(arg);
      ref.read(sessionProvider.notifier).clearUnread(arg);
    } catch (e, st) {
      AppLogger.warning('Failed to mark messages read for $arg', e, st);
    }
  }

  List<ChatLine> _mergeUnique(List<ChatLine> input) {
    final seenIds = <String>{};
    final result = <ChatLine>[];
    for (final line in input) {
      if (line.id.isNotEmpty) {
        if (!seenIds.add(line.id)) continue;
      }
      result.add(line);
    }
    return List<ChatLine>.unmodifiable(result);
  }
}

final chatControllerProvider =
    AutoDisposeNotifierProviderFamily<ChatController, ChatState, String>(
      ChatController.new,
    );
