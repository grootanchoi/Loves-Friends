import 'package:supabase_flutter/supabase_flutter.dart';

import '../../models/person.dart';
import '../bookmark_repository.dart';

class SupabaseBookmarkRepository implements BookmarkRepository {
  SupabaseBookmarkRepository(this._client);

  final SupabaseClient _client;

  String get _uid => _client.auth.currentUser?.id ?? '';

  @override
  Future<Set<String>> loadSavedIds() async {
    if (_uid.isEmpty) return <String>{};
    final rows = await _client
        .from('lf_bookmarks')
        .select('target')
        .eq('owner', _uid);
    return rows.map((r) => r['target']).whereType<String>().toSet();
  }

  @override
  Future<List<Person>> loadSavedProfiles() async {
    if (_uid.isEmpty) return const [];
    final raw = await _client.rpc('lf_saved_profiles');
    if (raw is! List) return const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(Person.fromMap)
        .toList(growable: false);
  }

  @override
  Future<Set<String>> toggleBookmark(String personId) async {
    final current = await loadSavedIds();
    if (current.contains(personId)) {
      await _client
          .from('lf_bookmarks')
          .delete()
          .eq('owner', _uid)
          .eq('target', personId);
      current.remove(personId);
    } else {
      await _client.from('lf_bookmarks').insert({
        'owner': _uid,
        'target': personId,
      });
      current.add(personId);
    }
    return current;
  }
}
