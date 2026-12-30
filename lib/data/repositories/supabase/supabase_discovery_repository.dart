import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/app_exceptions.dart';
import '../../../core/logger/app_logger.dart';
import '../../models/discovery_filters.dart';
import '../../models/enums.dart';
import '../../models/person.dart';
import '../discovery_repository.dart';

class SupabaseDiscoveryRepository implements DiscoveryRepository {
  SupabaseDiscoveryRepository(this._client);

  final SupabaseClient _client;

  String get _uid => _client.auth.currentUser?.id ?? '';

  @override
  Future<DiscoveryPageResult> fetchCandidates({
    required DiscoveryFilters filters,
    required Person? me,
    Map<String, dynamic>? cursor,
    int limit = 20,
  }) async {
    final data =
        await _client.rpc(
              'lf_discover',
              params: {
                'p_mode': filters.friendship
                    ? ProfileMode.friend.dbValue
                    : ProfileMode.date.dbValue,
                'p_min_age': filters.minAge,
                'p_max_age': filters.maxAge,
                'p_city': filters.sameCity ? me?.city : null,
                'p_limit': limit,
                'p_cursor': cursor,
                'p_max_distance_km': filters.maxDistanceKm,
              },
            )
            as Map<String, dynamic>;

    final rawItems = (data['items'] as List?) ?? const [];
    final items = rawItems
        .whereType<Map<String, dynamic>>()
        .map(Person.fromMap)
        .toList(growable: false);
    final nextCursor = data['next_cursor'] is Map
        ? Map<String, dynamic>.from(data['next_cursor'] as Map)
        : null;

    return DiscoveryPageResult(
      items: items,
      nextCursor: nextCursor,
      hasMore: data['has_more'] == true,
      hasSkipped: data['has_skipped'] == true,
    );
  }

  @override
  Future<bool> choose(Person person, DecisionType decision) async {
    try {
      final result = await _client.rpc(
        'lf_choose',
        params: {
          'other_id': person.id,
          'positive': decision == DecisionType.like,
        },
      );
      return result == true;
    } on PostgrestException catch (e) {
      if (e.message.contains('RATE_LIMIT_LIKES')) {
        throw const RateLimitException(RateLimitKind.likes);
      }
      rethrow;
    }
  }

  @override
  Future<void> resetSkipped() async {
    await _client
        .from('lf_decisions')
        .delete()
        .eq('actor', _uid)
        .eq('choice', DecisionType.pass.dbValue);
  }

  @override
  Future<DiscoveryFilters> loadFilters() async {
    if (_uid.isEmpty) return const DiscoveryFilters();
    try {
      final row = await _client
          .from('lf_user_filters')
          .select('friendship,min_age,max_age,same_city,max_distance_km')
          .eq('user_id', _uid)
          .maybeSingle();
      if (row == null) return const DiscoveryFilters();
      return DiscoveryFilters.fromMap(row);
    } catch (e, st) {
      AppLogger.warning('Failed to load server filters, using defaults', e, st);
      return const DiscoveryFilters();
    }
  }

  @override
  Future<void> saveFilters(DiscoveryFilters filters) async {
    if (_uid.isEmpty) return;
    await _client.from('lf_user_filters').upsert(filters.toServerMap(_uid));
  }

  @override
  Future<void> touchLastActive() async {
    await _client.rpc('lf_touch_active');
  }
}
