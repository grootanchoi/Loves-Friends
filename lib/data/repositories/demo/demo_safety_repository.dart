import '../../models/demo_data.dart';
import '../../models/enums.dart';
import '../../models/person.dart';
import '../safety_repository.dart';
import 'demo_local_storage.dart';

class DemoSafetyRepository implements SafetyRepository {
  DemoSafetyRepository(this._storage);

  final DemoLocalStorage _storage;

  @override
  Future<void> blockUser(String peerId) async {
    await _storage.update((data) {
      final blocked = ((data['blocked'] as Iterable?) ?? const [])
          .whereType<String>()
          .toSet()
        ..add(peerId);
      data['blocked'] = blocked.toList();

      final matched = ((data['matched'] as Iterable?) ?? const [])
          .whereType<String>()
          .toSet()
        ..remove(peerId);
      data['matched'] = matched.toList();

      final saved = ((data['saved'] as Iterable?) ?? const [])
          .whereType<String>()
          .toSet()
        ..remove(peerId);
      data['saved'] = saved.toList();
    });
  }

  @override
  Future<void> unblockUser(String peerId) async {
    await _storage.update((data) {
      final blocked = ((data['blocked'] as Iterable?) ?? const [])
          .whereType<String>()
          .toSet()
        ..remove(peerId);
      data['blocked'] = blocked.toList();
    });
  }

  @override
  Future<List<Person>> loadBlockedUsers() async {
    final blocked = ((_storage.readAll()['blocked'] as Iterable?) ?? const [])
        .whereType<String>()
        .toSet();
    return demoPeople
        .where((p) => blocked.contains(p.id))
        .toList(growable: false);
  }

  @override
  Future<void> reportUser({
    required String peerId,
    required ReportReason reason,
    String note = '',
  }) async {
    await _storage.update((data) {
      final reports = List<dynamic>.from((data['reports'] as List?) ?? const []);
      reports.add({
        'target': peerId,
        'reason': reason.dbValue,
        'note': note.trim(),
        'created_at': DateTime.now().toIso8601String(),
      });
      data['reports'] = reports;
    });
    await blockUser(peerId);
  }

  @override
  Future<void> unmatchUser(String peerId) async {
    await _storage.update((data) {
      final matched = ((data['matched'] as Iterable?) ?? const [])
          .whereType<String>()
          .toSet()
        ..remove(peerId);
      data['matched'] = matched.toList();
    });
  }

  @override
  Future<void> deleteAccount() async {
    await _storage.prefs.remove(_storage.cacheKey);
  }
}
