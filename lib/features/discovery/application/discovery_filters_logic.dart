import '../../../data/models/discovery_filters.dart';
import '../../../data/models/enums.dart';
import '../../../data/models/person.dart';

List<Person> filterCandidates({
  required List<Person> profiles,
  required Map<String, DecisionType> decisions,
  required Set<String> matched,
  required DiscoveryFilters filters,
  required Person? me,
}) {
  final myCity = me?.city.toLowerCase().trim() ?? '';
  final wantedMode = filters.friendship ? ProfileMode.friend : ProfileMode.date;

  return profiles
      .where(
        (p) =>
            !decisions.containsKey(p.id) &&
            !matched.contains(p.id) &&
            p.age >= filters.minAge &&
            p.age <= filters.maxAge &&
            (!filters.sameCity || p.city.toLowerCase().trim() == myCity) &&
            (filters.maxDistanceKm == null ||
                p.km == null ||
                p.km! <= filters.maxDistanceKm!) &&
            (p.mode == ProfileMode.both || p.mode == wantedMode),
      )
      .toList(growable: false);
}
