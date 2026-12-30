import 'package:flutter/foundation.dart';

@immutable
class DiscoveryFilters {
  const DiscoveryFilters({
    this.friendship = false,
    this.minAge = 18,
    this.maxAge = 100,
    this.sameCity = false,
    this.maxDistanceKm,
  });

  final bool friendship;
  final int minAge;
  final int maxAge;
  final bool sameCity;
  final int? maxDistanceKm;

  factory DiscoveryFilters.fromMap(Map<String, dynamic> map) {
    int parseInt(Object? raw, int fallback) {
      if (raw is int) return raw;
      if (raw is num) return raw.toInt();
      if (raw is String) return int.tryParse(raw) ?? fallback;
      return fallback;
    }

    int? parseNullableInt(Object? raw) {
      if (raw is int) return raw;
      if (raw is num) return raw.toInt();
      if (raw is String) return int.tryParse(raw);
      return null;
    }

    final minAge = parseInt(map['minAge'] ?? map['min_age'], 18).clamp(18, 100);
    final maxAge = parseInt(
      map['maxAge'] ?? map['max_age'],
      100,
    ).clamp(minAge, 100);
    final rawDist = parseNullableInt(
      map['maxDistanceKm'] ?? map['max_distance_km'],
    );
    final maxDistanceKm = rawDist?.clamp(5, 500);

    return DiscoveryFilters(
      friendship: map['friendship'] is bool ? map['friendship'] as bool : false,
      minAge: minAge,
      maxAge: maxAge,
      sameCity: (map['sameCity'] ?? map['same_city']) is bool
          ? (map['sameCity'] ?? map['same_city']) as bool
          : false,
      maxDistanceKm: maxDistanceKm,
    );
  }

  Map<String, dynamic> toMap() => {
    'friendship': friendship,
    'minAge': minAge,
    'maxAge': maxAge,
    'sameCity': sameCity,
    'maxDistanceKm': maxDistanceKm,
  };

  Map<String, dynamic> toServerMap(String userId) => {
    'user_id': userId,
    'friendship': friendship,
    'min_age': minAge,
    'max_age': maxAge,
    'same_city': sameCity,
    'max_distance_km': maxDistanceKm,
    'updated_at': DateTime.now().toUtc().toIso8601String(),
  };

  DiscoveryFilters copyWith({
    bool? friendship,
    int? minAge,
    int? maxAge,
    bool? sameCity,
    int? maxDistanceKm,
    bool clearMaxDistance = false,
  }) => DiscoveryFilters(
    friendship: friendship ?? this.friendship,
    minAge: minAge ?? this.minAge,
    maxAge: maxAge ?? this.maxAge,
    sameCity: sameCity ?? this.sameCity,
    maxDistanceKm: clearMaxDistance
        ? null
        : (maxDistanceKm ?? this.maxDistanceKm),
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DiscoveryFilters &&
          runtimeType == other.runtimeType &&
          friendship == other.friendship &&
          minAge == other.minAge &&
          maxAge == other.maxAge &&
          sameCity == other.sameCity &&
          maxDistanceKm == other.maxDistanceKm;

  @override
  int get hashCode =>
      Object.hash(friendship, minAge, maxAge, sameCity, maxDistanceKm);
}
