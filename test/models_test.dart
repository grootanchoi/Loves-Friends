import 'package:flutter_test/flutter_test.dart';
import 'package:love_and_friend/data/models/chat_line.dart';
import 'package:love_and_friend/data/models/discovery_filters.dart';
import 'package:love_and_friend/data/models/enums.dart';
import 'package:love_and_friend/data/models/person.dart';

void main() {
  group('Enums', () {
    test('ProfileMode parses valid and invalid values safely', () {
      expect(ProfileMode.fromDbValue('friend'), ProfileMode.friend);
      expect(ProfileMode.fromDbValue('date'), ProfileMode.date);
      expect(ProfileMode.fromDbValue('both'), ProfileMode.both);
      expect(ProfileMode.fromDbValue('UNKNOWN'), ProfileMode.both);
      expect(ProfileMode.fromDbValue(null), ProfileMode.both);
      expect(ProfileMode.fromDbValue(123), ProfileMode.both);
    });

    test('DecisionType parses valid and invalid values safely', () {
      expect(DecisionType.fromDbValue('like'), DecisionType.like);
      expect(DecisionType.fromDbValue('pass'), DecisionType.pass);
      expect(DecisionType.fromDbValue('other'), isNull);
      expect(DecisionType.fromDbValue(null), isNull);
    });
  });

  group('Person', () {
    test('fromMap handles missing, null, and malformed types safely', () {
      final p = Person.fromMap({
        'id': null,
        'name': 42,
        'age': 'invalid',
        'photo': null,
        'bio': null,
        'interests': ['Cà phê', 123, '', '  Sách  '],
        'city': null,
        'mode': 'invalid_mode',
        'km': '5',
      });

      expect(p.id, '');
      expect(p.name, '');
      expect(p.age, 18);
      expect(p.city, 'TP. Hồ Chí Minh');
      expect(p.interests, ['Cà phê', 'Sách']);
      expect(p.mode, ProfileMode.both);
      expect(p.km, 5);
    });

    test('copyWith and equality work correctly', () {
      const a = Person('1', 'An', 25, '', 'bio', ['Sách']);
      final b = a.copyWith(age: 26);
      final c = a.copyWith();

      expect(a, equals(c));
      expect(a.hashCode, equals(c.hashCode));
      expect(a, isNot(equals(b)));
      expect(b.age, 26);
    });
  });

  group('ChatLine & DiscoveryFilters', () {
    test('ChatLine.fromMap handles invalid fields gracefully', () {
      final line = ChatLine.fromMap({'body': null, 'mine': 'yes', 'time': 99});
      expect(line.text, '');
      expect(line.mine, isFalse);
      expect(line.time, isA<DateTime>());
    });

    test('DiscoveryFilters clamps bounds and round-trips', () {
      final filters = DiscoveryFilters.fromMap({
        'friendship': true,
        'minAge': 10,
        'maxAge': 150,
        'sameCity': 'bad',
      });
      expect(filters.friendship, isTrue);
      expect(filters.minAge, 18);
      expect(filters.maxAge, 100);
      expect(filters.sameCity, isFalse);
      expect(DiscoveryFilters.fromMap(filters.toMap()), equals(filters));
    });
  });
}
