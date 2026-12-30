import '../../models/demo_data.dart';
import '../../models/person.dart';
import '../bookmark_repository.dart';
import 'demo_local_storage.dart';

class DemoBookmarkRepository implements BookmarkRepository {
  DemoBookmarkRepository(this._storage);

  final DemoLocalStorage _storage;

  @override
  Future<Set<String>> loadSavedIds() async {
    final data = _storage.readAll();
    final raw = data['saved'];
    if (raw is Iterable) {
      return raw.whereType<String>().toSet();
    }
    return <String>{};
  }

  @override
  Future<List<Person>> loadSavedProfiles() async {
    final ids = await loadSavedIds();
    return demoPeople
        .where((p) => ids.contains(p.id))
        .toList(growable: false);
  }

  @override
  Future<Set<String>> toggleBookmark(String personId) async {
    late Set<String> next;
    await _storage.update((data) {
      final saved = ((data['saved'] as Iterable?) ?? const [])
          .whereType<String>()
          .toSet();
      if (!saved.remove(personId)) {
        saved.add(personId);
      }
      data['saved'] = saved.toList();
      next = saved;
    });
    return next;
  }
}
