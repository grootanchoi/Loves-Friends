import 'package:flutter/foundation.dart';

import 'enums.dart';

@immutable
class Person {
  const Person(
    this.id,
    this.name,
    this.age,
    this.photo,
    this.bio,
    this.interests, {
    this.city = 'TP. Hồ Chí Minh',
    this.job = '',
    this.prompt = '',
    this.mode = ProfileMode.both,
    this.km,
    this.birthDate,
    this.lastActiveAt,
  });

  final String id;
  final String name;
  final int age;
  final String photo;
  final String bio;
  final List<String> interests;
  final String city;
  final String job;
  final String prompt;
  final ProfileMode mode;
  final int? km;
  final DateTime? birthDate;
  final DateTime? lastActiveAt;

  factory Person.fromMap(Map<String, dynamic> map) {
    int parseAge(Object? value) {
      if (value is int) return value.clamp(18, 100);
      if (value is num) return value.toInt().clamp(18, 100);
      if (value is String) {
        return (int.tryParse(value.trim()) ?? 18).clamp(18, 100);
      }
      return 18;
    }

    int? parseKm(Object? value) {
      if (value is int) return value;
      if (value is num) return value.toInt();
      if (value is String) return int.tryParse(value.trim());
      return null;
    }

    String parseString(Object? value, [String fallback = '']) {
      if (value is String) return value;
      return fallback;
    }

    List<String> parseInterests(Object? value) {
      if (value is Iterable) {
        return value
            .whereType<String>()
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList(growable: false);
      }
      return const [];
    }

    DateTime? parseBirthDate(Object? value) {
      if (value is String && value.trim().isNotEmpty) {
        return DateTime.tryParse(value.trim());
      }
      if (value is DateTime) return value;
      return null;
    }

    DateTime? parseDateTime(Object? value) {
      if (value is String && value.trim().isNotEmpty) {
        return DateTime.tryParse(value.trim())?.toLocal();
      }
      if (value is DateTime) return value.toLocal();
      return null;
    }

    return Person(
      parseString(map['id']),
      parseString(map['name']),
      parseAge(map['age']),
      parseString(map['photo']),
      parseString(map['bio']),
      parseInterests(map['interests']),
      city: parseString(map['city'], 'TP. Hồ Chí Minh'),
      job: parseString(map['job']),
      prompt: parseString(map['prompt']),
      mode: ProfileMode.fromDbValue(map['mode']),
      km: parseKm(map['km']),
      birthDate: parseBirthDate(map['birth_date']),
      lastActiveAt: parseDateTime(map['last_active_at']),
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'age': age,
    'photo': photo,
    'bio': bio,
    'city': city,
    'job': job,
    'prompt': prompt,
    'interests': interests,
    'mode': mode.dbValue,
    if (birthDate != null)
      'birth_date':
          '${birthDate!.year.toString().padLeft(4, '0')}-${birthDate!.month.toString().padLeft(2, '0')}-${birthDate!.day.toString().padLeft(2, '0')}',
  };

  Person copyWith({
    String? id,
    String? name,
    int? age,
    String? photo,
    String? bio,
    List<String>? interests,
    String? city,
    String? job,
    String? prompt,
    ProfileMode? mode,
    int? km,
    bool clearKm = false,
    DateTime? birthDate,
    bool clearBirthDate = false,
    DateTime? lastActiveAt,
  }) => Person(
    id ?? this.id,
    name ?? this.name,
    age ?? this.age,
    photo ?? this.photo,
    bio ?? this.bio,
    interests ?? this.interests,
    city: city ?? this.city,
    job: job ?? this.job,
    prompt: prompt ?? this.prompt,
    mode: mode ?? this.mode,
    km: clearKm ? null : (km ?? this.km),
    birthDate: clearBirthDate ? null : (birthDate ?? this.birthDate),
    lastActiveAt: lastActiveAt ?? this.lastActiveAt,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Person &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          age == other.age &&
          photo == other.photo &&
          bio == other.bio &&
          listEquals(interests, other.interests) &&
          city == other.city &&
          job == other.job &&
          prompt == other.prompt &&
          mode == other.mode &&
          km == other.km &&
          birthDate == other.birthDate &&
          lastActiveAt == other.lastActiveAt;

  @override
  int get hashCode => Object.hash(
    id,
    name,
    age,
    photo,
    bio,
    Object.hashAll(interests),
    city,
    job,
    prompt,
    mode,
    km,
    birthDate,
    lastActiveAt,
  );
}
