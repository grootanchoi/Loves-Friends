import '../../../features/discovery/application/discovery_filters_logic.dart';
import '../../models/demo_data.dart';
import '../../models/discovery_filters.dart';
import '../../models/enums.dart';
import '../../models/person.dart';
import '../discovery_repository.dart';
import 'demo_local_storage.dart';

class DemoDiscoveryRepository implements DiscoveryRepository {
  DemoDiscoveryRepository(this._storage);

  final DemoLocalStorage _storage;

  @override
  Future<DiscoveryPageResult> fetchCandidates({
    required DiscoveryFilters filters,
    required Person? me,
    Map<String, dynamic>? cursor,
    int limit = 20,
  }) async {
    final data = _storage.readAll();
    final decisions = _readDecisions(data['decisions']);
    final matched = ((data['matched'] as Iterable?) ?? const [])
        .whereType<String>()
        .toSet();
    final blocked = ((data['blocked'] as Iterable?) ?? const [])
        .whereType<String>()
        .toSet();

    final all = filterCandidates(
      profiles: demoPeople,
      decisions: decisions,
      matched: {...matched, ...blocked},
      filters: filters,
      me: me,
    );

    final offset = cursor?['offset'] is int ? cursor!['offset'] as int : 0;
    final start = offset.clamp(0, all.length);
    final end = (start + limit).clamp(0, all.length);
    final pageItems = all.sublist(start, end);
    final hasMore = end < all.length;

    return DiscoveryPageResult(
      items: pageItems,
      nextCursor: hasMore ? {'offset': end} : null,
      hasMore: hasMore,
      hasSkipped: decisions.containsValue(DecisionType.pass),
    );
  }

  @override
  Future<bool> choose(Person person, DecisionType decision) async {
    final mutual =
        decision == DecisionType.like && demoLikesMe.contains(person.id);
    await _storage.update((data) {
      final decisions = Map<String, dynamic>.from(
        (data['decisions'] as Map?) ?? const {},
      );
      decisions[person.id] = decision.dbValue;
      data['decisions'] = decisions;

      if (mutual) {
        final matched = Set<String>.from(
          ((data['matched'] as Iterable?) ?? const []).whereType<String>(),
        )..add(person.id);
        data['matched'] = matched.toList();

        final matchedAt = Map<String, dynamic>.from(
          (data['matched_at'] as Map?) ?? const {},
        );
        matchedAt.putIfAbsent(person.id, () => DateTime.now().toIso8601String());
        data['matched_at'] = matchedAt;
      }
    });
    return mutual;
  }

  @override
  Future<void> resetSkipped() async {
    await _storage.update((data) {
      final decisions = Map<String, dynamic>.from(
        (data['decisions'] as Map?) ?? const {},
      );
      decisions.removeWhere((_, value) => value == DecisionType.pass.dbValue);
      data['decisions'] = decisions;
    });
  }

  @override
  Future<DiscoveryFilters> loadFilters() async =>
      DiscoveryFilters.fromMap(_storage.readAll());

  @override
  Future<void> saveFilters(DiscoveryFilters filters) async {
    await _storage.update((data) {
      data.addAll(filters.toMap());
    });
  }

  @override
  Future<void> touchLastActive() async {}

  Map<String, DecisionType> _readDecisions(Object? raw) {
    final decisions = <String, DecisionType>{};
    if (raw is Map) {
      for (final entry in raw.entries) {
        final parsed = DecisionType.fromDbValue(entry.value);
        if (entry.key is String && parsed != null) {
          decisions[entry.key as String] = parsed;
        }
      }
    }
    return decisions;
  }
}
