import '../../models/chat_line.dart';
import '../../models/demo_data.dart';
import '../../models/inbox_thread.dart';
import '../../models/person.dart';
import '../match_repository.dart';
import 'demo_local_storage.dart';

class DemoMatchRepository implements MatchRepository {
  DemoMatchRepository(this._storage);

  final DemoLocalStorage _storage;

  @override
  Future<List<InboxThread>> loadInbox() async {
    final data = _storage.readAll();
    final blocked = ((data['blocked'] as Iterable?) ?? const [])
        .whereType<String>()
        .toSet();
    final matchedIds = ((data['matched'] as Iterable?) ?? const [])
        .whereType<String>()
        .where((id) => !blocked.contains(id))
        .toSet();
    final matchedAtMap = (data['matched_at'] as Map?) ?? const {};
    final threadsMap = (data['threads'] as Map?) ?? const {};

    final result = <InboxThread>[];
    for (final person in demoPeople) {
      if (!matchedIds.contains(person.id)) continue;

      final rawMatchedAt = matchedAtMap[person.id];
      final matchedAt = rawMatchedAt is String
          ? (DateTime.tryParse(rawMatchedAt)?.toLocal() ?? DateTime.now())
          : DateTime.now();

      final rawLines = threadsMap[person.id];
      final lines = rawLines is List
          ? rawLines.whereType<Map<String, dynamic>>().map(ChatLine.fromMap).toList()
          : const <ChatLine>[];
      final last = lines.lastOrNull;
      final unreadCount = lines.where((l) => !l.mine && l.readAt == null).length;

      result.add(
        InboxThread(
          peer: person,
          matchedAt: matchedAt,
          lastMessage: last?.text,
          lastMessageAt: last?.time,
          lastMessageMine: last?.mine ?? false,
          unreadCount: unreadCount,
        ),
      );
    }

    result.sort((a, b) => b.sortTime.compareTo(a.sortTime));
    return result;
  }

  @override
  Future<Person?> getProfileById(String userId) async {
    for (final person in demoPeople) {
      if (person.id == userId) return person;
    }
    return null;
  }

  @override
  Stream<String> watchNewMatches() => const Stream<String>.empty();
}
