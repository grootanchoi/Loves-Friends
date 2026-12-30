import 'package:flutter_test/flutter_test.dart';
import 'package:love_and_friend/data/models/person.dart';
import 'package:love_and_friend/features/auth/application/auth_validators.dart';

void main() {
  group('AuthValidators', () {
    test('validates email format with regex', () {
      expect(AuthValidators.isValidEmail('user@example.com'), isTrue);
      expect(AuthValidators.isValidEmail('an.nguyen+1@domain.vn'), isTrue);
      expect(AuthValidators.isValidEmail('not-an-email'), isFalse);
      expect(AuthValidators.isValidEmail('a@b'), isFalse);
      expect(AuthValidators.isValidEmail('a @b.com'), isFalse);
    });

    test('enforces minimum password length of 8', () {
      expect(AuthValidators.isValidPassword('1234567'), isFalse);
      expect(AuthValidators.isValidPassword('12345678'), isTrue);
    });

    test('calculates age accurately around birthday', () {
      final today = DateTime(2026, 6, 15);
      // Birthday already passed this year -> 18
      expect(
        AuthValidators.calculateAge(DateTime(2008, 6, 15), today),
        18,
      );
      expect(AuthValidators.isAdultAge(DateTime(2008, 6, 15), today), isTrue);

      // Birthday tomorrow -> still 17
      expect(
        AuthValidators.calculateAge(DateTime(2008, 6, 16), today),
        17,
      );
      expect(AuthValidators.isAdultAge(DateTime(2008, 6, 16), today), isFalse);

      // Too old (>100)
      expect(AuthValidators.isAdultAge(DateTime(1920, 1, 1), today), isFalse);
    });
  });

  test('Person serializes and parses birth_date as YYYY-MM-DD', () {
    final birthDate = DateTime(2000, 3, 5);
    final p = Person('u1', 'An', 26, '', '', const [], birthDate: birthDate);
    final map = p.toMap();
    expect(map['birth_date'], '2000-03-05');

    final parsed = Person.fromMap(map);
    expect(parsed.birthDate, DateTime(2000, 3, 5));
  });
}
