import '../../models/chat_line.dart';
import '../chat_repository.dart';
import 'demo_local_storage.dart';

class DemoChatRepository implements ChatRepository {
  DemoChatRepository(this._storage);

  final DemoLocalStorage _storage;

  @override
  Future<ChatPageResult> loadMessages(
    String peerId, {
    DateTime? before,
    int limit = 30,
  }) async {
    final data = _storage.readAll();
    final threads = data['threads'];
    final all = (threads is Map && threads[peerId] is List)
        ? (threads[peerId] as List)
              .whereType<Map<String, dynamic>>()
              .map(ChatLine.fromMap)
              .toList()
        : <ChatLine>[];

    all.sort((a, b) => a.time.compareTo(b.time));
    final filtered = before == null
        ? all
        : all.where((m) => m.time.isBefore(before)).toList();

    final hasMore = filtered.length > limit;
    final items = hasMore
        ? filtered.sublist(filtered.length - limit)
        : filtered;

    return ChatPageResult(
      items: items,
      hasMore: hasMore,
      nextCursor: hasMore && items.isNotEmpty ? items.first.time : null,
    );
  }

  @override
  Future<ChatLine> sendMessage(String peerId, String body) async {
    final data = _storage.readAll();
    final blocked = ((data['blocked'] as Iterable?) ?? const [])
        .whereType<String>()
        .toSet();
    final matched = ((data['matched'] as Iterable?) ?? const [])
        .whereType<String>()
        .toSet();
    if (blocked.contains(peerId) || !matched.contains(peerId)) {
      throw StateError('not_matched');
    }

    final created = ChatLine(
      body,
      true,
      DateTime.now(),
      id: 'demo_${DateTime.now().microsecondsSinceEpoch}',
    );
    await _storage.update((stored) {
      final threads = Map<String, dynamic>.from(
        (stored['threads'] as Map?) ?? const {},
      );
      final current = List<dynamic>.from(
        (threads[peerId] as List?) ?? const [],
      );
      current.add(created.toMap());
      threads[peerId] = current;
      stored['threads'] = threads;
    });
    return created;
  }

  @override
  Future<void> markAsRead(String peerId) async {
    await _storage.update((stored) {
      final threads = Map<String, dynamic>.from(
        (stored['threads'] as Map?) ?? const {},
      );
      final rawLines = threads[peerId];
      if (rawLines is! List) return;
      final now = DateTime.now().toIso8601String();
      var changed = false;
      final updated = rawLines.map((entry) {
        if (entry is Map<String, dynamic> &&
            entry['mine'] == false &&
            entry['read_at'] == null) {
          changed = true;
          return {...entry, 'read_at': now};
        }
        return entry;
      }).toList();
      if (changed) {
        threads[peerId] = updated;
        stored['threads'] = threads;
      }
    });
  }

  @override
  Stream<IncomingMessageEvent> watchIncomingMessages() =>
      const Stream<IncomingMessageEvent>.empty();
}
