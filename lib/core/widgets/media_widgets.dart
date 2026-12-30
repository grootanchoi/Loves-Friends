import 'dart:convert';
import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../logger/app_logger.dart';
import '../media/signed_url_service.dart';
import '../theme/app_theme.dart';
import 'local_image_stub.dart'
    if (dart.library.io) 'local_image_io.dart'
    as local_image;

class Photo extends ConsumerWidget {
  const Photo(
    this.source, {
    super.key,
    this.alignment = Alignment.center,
    this.fit = BoxFit.cover,
  });

  final String source;
  final Alignment alignment;
  final BoxFit fit;

  static final Map<String, Uint8List> _base64Cache = {};

  static void clearBase64Cache() {
    _base64Cache.clear();
  }

  Uint8List? _decodeBase64(String dataUri) {
    final cached = _base64Cache[dataUri];
    if (cached != null) return cached;
    try {
      final bytes = base64Decode(dataUri.split(',').last);
      if (_base64Cache.length > 32) {
        _base64Cache.clear();
      }
      _base64Cache[dataUri] = bytes;
      return bytes;
    } catch (e, st) {
      AppLogger.error('Decode base64 photo failed', error: e, stackTrace: st);
      return null;
    }
  }

  Widget _fallback() => Container(
    color: pale,
    alignment: Alignment.center,
    child: const Icon(Icons.person_outline_rounded, color: rose, size: 48),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (source.isEmpty) return _fallback();
    Widget error(BuildContext c, Object e, StackTrace? s) => _fallback();

    if (source.startsWith('data:')) {
      final bytes = _decodeBase64(source);
      if (bytes == null) return _fallback();
      return Image.memory(
        bytes,
        fit: fit,
        alignment: alignment,
        errorBuilder: error,
      );
    }
    if (source.startsWith('file://')) {
      return local_image.buildLocalFileImage(
        source.substring('file://'.length),
        fit: fit,
        alignment: alignment,
        errorBuilder: error,
      );
    }
    if (source.startsWith('assets/')) {
      return Image.asset(
        source,
        fit: fit,
        alignment: alignment,
        errorBuilder: error,
      );
    }

    final signedUrlService = ref.watch(signedUrlServiceProvider);
    if (!signedUrlService.isStoragePath(source)) {
      return CachedNetworkImage(
        imageUrl: source,
        fit: fit,
        alignment: alignment,
        placeholder: (_, _) => Container(color: pale),
        errorWidget: (_, _, _) => _fallback(),
      );
    }

    final cachedUrl = signedUrlService.peekCached(source);
    if (cachedUrl != null) {
      return CachedNetworkImage(
        imageUrl: cachedUrl,
        cacheKey: source,
        fit: fit,
        alignment: alignment,
        placeholder: (_, _) => Container(color: pale),
        errorWidget: (_, _, _) => _fallback(),
      );
    }

    return FutureBuilder<String?>(
      future: signedUrlService.resolve(source),
      builder: (context, snapshot) {
        final resolved = snapshot.data;
        if (snapshot.connectionState != ConnectionState.done) {
          return Container(color: pale);
        }
        if (resolved == null || resolved.isEmpty) {
          return _fallback();
        }
        return CachedNetworkImage(
          imageUrl: resolved,
          cacheKey: source,
          fit: fit,
          alignment: alignment,
          placeholder: (_, _) => Container(color: pale),
          errorWidget: (_, _, _) => _fallback(),
        );
      },
    );
  }
}

class Avatar extends StatelessWidget {
  const Avatar(this.photo, {super.key, this.size = 42});

  final String photo;
  final double size;

  @override
  Widget build(BuildContext context) => ClipOval(
    child: SizedBox.square(dimension: size, child: Photo(photo)),
  );
}
