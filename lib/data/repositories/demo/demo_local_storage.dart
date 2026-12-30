import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/logger/app_logger.dart';

class DemoLocalStorage {
  DemoLocalStorage(this.prefs, {this.cacheKey = 'love_friend_v1_demo'});

  final SharedPreferences prefs;
  final String cacheKey;

  Map<String, dynamic> readAll() {
    final raw = prefs.getString(cacheKey);
    if (raw == null || raw.isEmpty) return <String, dynamic>{};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return Map<String, dynamic>.from(decoded);
      }
    } catch (e, st) {
      AppLogger.error(
        'Failed to decode local storage for $cacheKey',
        error: e,
        stackTrace: st,
      );
    }
    return <String, dynamic>{};
  }

  Future<void> update(void Function(Map<String, dynamic> data) mutator) async {
    final data = readAll();
    mutator(data);
    await prefs.setString(cacheKey, jsonEncode(data));
  }
}
