class AuthValidators {
  const AuthValidators._();

  static final RegExp _emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  static const int minPasswordLength = 8;

  static bool isValidEmail(String email) => _emailRegex.hasMatch(email.trim());

  static bool isValidPassword(String password) =>
      password.length >= minPasswordLength;

  static int calculateAge(DateTime birthDate, [DateTime? now]) {
    final today = now ?? DateTime.now();
    var age = today.year - birthDate.year;
    final hadBirthday =
        today.month > birthDate.month ||
        (today.month == birthDate.month && today.day >= birthDate.day);
    if (!hadBirthday) age--;
    return age;
  }

  static bool isAdultAge(DateTime birthDate, [DateTime? now]) {
    final age = calculateAge(birthDate, now);
    return age >= 18 && age <= 100;
  }
}
