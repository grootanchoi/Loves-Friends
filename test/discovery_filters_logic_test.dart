import 'package:flutter_test/flutter_test.dart';
import 'package:love_and_friend/data/models/demo_data.dart';
import 'package:love_and_friend/data/models/discovery_filters.dart';
import 'package:love_and_friend/data/models/enums.dart';
import 'package:love_and_friend/data/models/person.dart';
import 'package:love_and_friend/features/discovery/application/discovery_filters_logic.dart';

void main() {
  test('filters by mode (date vs friend vs both)', () {
    final dateCandidates = filterCandidates(
      profiles: demoPeople,
      decisions: const {},
      matched: const {},
      filters: const DiscoveryFilters(friendship: false),
      me: demoMe,
    );
    expect(dateCandidates.any((p) => p.id == 'nam'), isTrue);
    expect(dateCandidates.any((p) => p.id == 'alex'), isFalse);

    final friendCandidates = filterCandidates(
      profiles: demoPeople,
      decisions: const {},
      matched: const {},
      filters: const DiscoveryFilters(friendship: true),
      me: demoMe,
    );
    expect(friendCandidates.any((p) => p.id == 'alex'), isTrue);
    expect(friendCandidates.any((p) => p.id == 'nam'), isFalse);
  });

  test('filters by age range, sameCity, decisions, and matched', () {
    final customProfiles = [
      ...demoPeople,
      const Person(
        'hanoi',
        'Lan',
        26,
        '',
        '',
        [],
        city: 'Hà Nội',
      ),
    ];

    final filtered = filterCandidates(
      profiles: customProfiles,
      decisions: const {'mai': DecisionType.pass},
      matched: const {'linh'},
      filters: const DiscoveryFilters(
        friendship: false,
        minAge: 24,
        maxAge: 27,
        sameCity: true,
      ),
      me: demoMe,
    );

    expect(filtered.map((p) => p.id), containsAll(['nam', 'mia']));
    expect(filtered.any((p) => p.id == 'mai'), isFalse);
    expect(filtered.any((p) => p.id == 'linh'), isFalse);
    expect(filtered.any((p) => p.id == 'hanoi'), isFalse);
    expect(filtered.every((p) => p.age >= 24 && p.age <= 27), isTrue);
  });
}
