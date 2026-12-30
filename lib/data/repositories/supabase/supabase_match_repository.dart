import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/logger/app_logger.dart';
import '../../models/inbox_thread.dart';
import '../../models/person.dart';
import '../match_repository.dart';

class SupabaseMatchRepository implements MatchRepository {
  SupabaseMatchRepository(this._client);

  final SupabaseClient _client;

  String get _uid => _client.auth.currentUser?.id ?? '';

  @override
  Future<List<InboxThread>> loadInbox() async {
    final raw = await _client.rpc('lf_inbox');
    if (raw is! List) return const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(InboxThread.fromMap)
        .toList(growable: false);
  }

  @override
  Future<Person?> getProfileById(String userId) async {
    final raw = await _client.rpc(
      'lf_get_profiles_by_ids',
      params: {
        'p_ids': [userId],
      },
    );
    if (raw is! List || raw.isEmpty) return null;
    final first = raw.first;
    if (first is! Map<String, dynamic>) return null;
    return Person.fromMap(first);
  }

  @override
  Stream<String> watchNewMatches() {
    final uid = _uid;
    if (uid.isEmpty) return const Stream<String>.empty();

    late final StreamController<String> controller;
    RealtimeChannel? channel;

    controller = StreamController<String>(
      onListen: () {
        channel = _client
            .channel('lf-matches-$uid-${DateTime.now().microsecondsSinceEpoch}')
            .onPostgresChanges(
              event: PostgresChangeEvent.insert,
              schema: 'public',
              table: 'lf_matches',
              callback: (payload) {
                final record = payload.newRecord;
                final a = record['a'];
                final b = record['b'];
                if (a is String && b is String && (a == uid || b == uid)) {
                  controller.add(a == uid ? b : a);
                }
              },
            )
            .subscribe();
      },
      onCancel: () async {
        final active = channel;
        channel = null;
        if (active != null) {
          try {
            await _client.removeChannel(active);
          } catch (e, st) {
            AppLogger.warning('Failed to remove matches channel', e, st);
          }
        }
      },
    );

    return controller.stream;
  }
}
