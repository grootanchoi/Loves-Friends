import 'package:supabase_flutter/supabase_flutter.dart';

import '../../models/enums.dart';
import '../../models/person.dart';
import '../safety_repository.dart';

class SupabaseSafetyRepository implements SafetyRepository {
  SupabaseSafetyRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<void> blockUser(String peerId) async {
    await _client.rpc('lf_block', params: {'other_id': peerId});
  }

  @override
  Future<void> unblockUser(String peerId) async {
    await _client.rpc('lf_unblock', params: {'other_id': peerId});
  }

  @override
  Future<List<Person>> loadBlockedUsers() async {
    final raw = await _client.rpc('lf_blocked_users');
    if (raw is! List) return const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(Person.fromMap)
        .toList(growable: false);
  }

  @override
  Future<void> reportUser({
    required String peerId,
    required ReportReason reason,
    String note = '',
  }) async {
    await _client.rpc(
      'lf_report',
      params: {
        'other_id': peerId,
        'p_reason': reason.dbValue,
        'p_note': note.trim(),
      },
    );
  }

  @override
  Future<void> unmatchUser(String peerId) async {
    await _client.rpc('lf_unmatch', params: {'other_id': peerId});
  }

  @override
  Future<void> deleteAccount() async {
    final response = await _client.functions.invoke('delete-account');
    if (response.status >= 400) {
      throw StateError('delete_account_failed_${response.status}');
    }
    await _client.auth.signOut();
  }
}
