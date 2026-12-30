import 'package:flutter/foundation.dart';

typedef ErrorReportHook =
    void Function(
      String message,
      Object error,
      StackTrace stackTrace, {
      Map<String, Object?>? context,
    });

class AppLogger {
  const AppLogger._();

  static ErrorReportHook? _errorHook;

  /// Đăng ký hook gửi lỗi sang dịch vụ giám sát (Sentry / Crashlytics).
  static void registerErrorHook(ErrorReportHook? hook) {
    _errorHook = hook;
  }

  static void debug(String message) {
    if (kDebugMode) {
      debugPrint('[DEBUG] $message');
    }
  }

  static void info(String message) {
    if (kDebugMode) {
      debugPrint('[INFO] $message');
    }
  }

  static void warning(String message, [Object? error, StackTrace? stackTrace]) {
    if (kDebugMode) {
      debugPrint('[WARN] $message${error != null ? ' | $error' : ''}');
      if (stackTrace != null) {
        debugPrintStack(stackTrace: stackTrace, maxFrames: 5);
      }
    }
  }

  static void error(
    String message, {
    required Object error,
    StackTrace? stackTrace,
    Map<String, Object?>? context,
  }) {
    final trace = stackTrace ?? StackTrace.current;
    if (kDebugMode) {
      debugPrint('[ERROR] $message | $error');
      debugPrintStack(stackTrace: trace, maxFrames: 8);
    }
    _errorHook?.call(message, error, trace, context: context);
  }
}
