import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../logger/app_logger.dart';

class _CachedSignedUrl {
  const _CachedSignedUrl(this.url, this.expiresAt);

  final String url;
  final DateTime expiresAt;
}

class SignedUrlService {
  SignedUrlService([this._client]);

  final SupabaseClient? _client;
  final Map<String, _CachedSignedUrl> _cache = {};

  static const Duration _ttl = Duration(hours: 1);
  static const Duration _refreshMargin = Duration(minutes: 5);

  bool isStoragePath(String source) =>
      source.isNotEmpty &&
      !source.startsWith('http://') &&
      !source.startsWith('https://') &&
      !source.startsWith('assets/') &&
      !source.startsWith('file://') &&
      !source.startsWith('data:');

  String? peekCached(String path) {
    final entry = _cache[path];
    if (entry == null) return null;
    if (DateTime.now().isAfter(entry.expiresAt.subtract(_refreshMargin))) {
      _cache.remove(path);
      return null;
    }
    return entry.url;
  }

  Future<String?> resolve(String source) async {
    if (!isStoragePath(source)) return source;

    final cached = peekCached(source);
    if (cached != null) return cached;

    final client = _client;
    if (client == null) return null;

    try {
      final signed = await client.storage
          .from('lf-portraits')
          .createSignedUrl(source, _ttl.inSeconds);
      _cache[source] = _CachedSignedUrl(signed, DateTime.now().add(_ttl));
      return signed;
    } catch (e, st) {
      AppLogger.warning('Failed to create signed URL for $source', e, st);
      return null;
    }
  }

  void clearCache() {
    _cache.clear();
  }
}

final signedUrlServiceProvider = Provider<SignedUrlService>(
  (ref) => SignedUrlService(),
);
