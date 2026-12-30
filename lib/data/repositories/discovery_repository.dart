import '../models/discovery_filters.dart';
import '../models/enums.dart';
import '../models/person.dart';

class DiscoveryPageResult {
  const DiscoveryPageResult({
    required this.items,
    required this.hasMore,
    required this.hasSkipped,
    this.nextCursor,
  });

  final List<Person> items;
  final Map<String, dynamic>? nextCursor;
  final bool hasMore;
  final bool hasSkipped;
}

abstract class DiscoveryRepository {
  Future<DiscoveryPageResult> fetchCandidates({
    required DiscoveryFilters filters,
    required Person? me,
    Map<String, dynamic>? cursor,
    int limit = 20,
  });

  Future<bool> choose(Person person, DecisionType decision);
  Future<void> resetSkipped();
  Future<DiscoveryFilters> loadFilters();
  Future<void> saveFilters(DiscoveryFilters filters);
  Future<void> touchLastActive();
}
