import 'dart:async';
import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/notification_settings_repository.dart';
import '../logger/app_logger.dart';

enum PushRouteType { message, match }

class PushRouteEvent {
  const PushRouteEvent({required this.type, required this.peerId});

  final PushRouteType type;
  final String peerId;
}

/// Quản lý FCM + local notifications. Tự động chuyển sang no-op nếu chưa cấu hình Firebase
/// (ví dụ chế độ demo hoặc máy dev chưa có google-services.json / GoogleService-Info.plist).
class PushNotificationService {
  PushNotificationService();

  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  final StreamController<PushRouteEvent> _routeController =
      StreamController<PushRouteEvent>.broadcast();

  Stream<PushRouteEvent> get routeEvents => _routeController.stream;

  bool _initialized = false;
  bool _firebaseAvailable = false;
  String? _currentToken;
  StreamSubscription<String>? _tokenRefreshSub;
  StreamSubscription<RemoteMessage>? _foregroundSub;
  StreamSubscription<RemoteMessage>? _openedAppSub;

  static const _androidChannel = AndroidNotificationChannel(
    'love_and_friend_default',
    'Love & Friend',
    description: 'Thông báo tương hợp và tin nhắn mới',
    importance: Importance.high,
  );

  Future<void> initializeAndRegister(
    NotificationSettingsRepository repo,
  ) async {
    if (kIsWeb) return;

    if (!_initialized) {
      _initialized = true;
      try {
        if (Firebase.apps.isEmpty) {
          await Firebase.initializeApp();
        }
        _firebaseAvailable = true;
      } catch (e, st) {
        _firebaseAvailable = false;
        AppLogger.warning(
          'Firebase not configured; push notifications disabled cleanly',
          e,
          st,
        );
        return;
      }

      await _setupLocalNotifications();
      await _setupMessageHandlers();
    }

    if (!_firebaseAvailable) return;

    try {
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission(alert: true, badge: true, sound: true);
      final androidPlugin = _localNotifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      await androidPlugin?.requestNotificationsPermission();

      final token = await messaging.getToken();
      if (token != null && token.isNotEmpty) {
        _currentToken = token;
        await repo.registerDeviceToken(
          token: token,
          platform: _platformName(),
        );
      }

      await _tokenRefreshSub?.cancel();
      _tokenRefreshSub = messaging.onTokenRefresh.listen((newToken) async {
        _currentToken = newToken;
        try {
          await repo.registerDeviceToken(
            token: newToken,
            platform: _platformName(),
          );
        } catch (e, st) {
          AppLogger.warning('Failed to update refreshed FCM token', e, st);
        }
      });
    } catch (e, st) {
      AppLogger.warning('Failed to register push token', e, st);
    }
  }

  Future<void> unregisterOnSignOut(NotificationSettingsRepository repo) async {
    final token = _currentToken;
    _currentToken = null;
    await _tokenRefreshSub?.cancel();
    _tokenRefreshSub = null;
    if (token == null || token.isEmpty) return;
    try {
      await repo.unregisterDeviceToken(token);
    } catch (e, st) {
      AppLogger.warning('Failed to unregister FCM token on sign out', e, st);
    }
  }

  Future<void> _setupLocalNotifications() async {
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings();
    await _localNotifications.initialize(
      const InitializationSettings(android: androidInit, iOS: iosInit),
      onDidReceiveNotificationResponse: (details) {
        final payload = details.payload;
        if (payload == null || payload.isEmpty) return;
        try {
          final map = jsonDecode(payload) as Map<String, dynamic>;
          _emitRoute(map);
        } catch (e, st) {
          AppLogger.warning('Failed to parse notification payload', e, st);
        }
      },
    );

    final androidPlugin = _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await androidPlugin?.createNotificationChannel(_androidChannel);
  }

  Future<void> _setupMessageHandlers() async {
    final messaging = FirebaseMessaging.instance;

    final initialMessage = await messaging.getInitialMessage();
    if (initialMessage != null) {
      _emitRoute(initialMessage.data);
    }

    _openedAppSub = FirebaseMessaging.onMessageOpenedApp.listen((message) {
      _emitRoute(message.data);
    });

    _foregroundSub = FirebaseMessaging.onMessage.listen((message) {
      final notification = message.notification;
      if (notification == null) return;
      _localNotifications.show(
        notification.hashCode,
        notification.title,
        notification.body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            _androidChannel.id,
            _androidChannel.name,
            channelDescription: _androidChannel.description,
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: const DarwinNotificationDetails(),
        ),
        payload: jsonEncode(message.data),
      );
    });
  }

  void _emitRoute(Map<String, dynamic> data) {
    final typeRaw = data['type']?.toString();
    final peerId = data['peer_id']?.toString() ?? '';
    if (peerId.isEmpty) return;
    if (typeRaw == 'message') {
      _routeController.add(
        PushRouteEvent(type: PushRouteType.message, peerId: peerId),
      );
    } else if (typeRaw == 'match') {
      _routeController.add(
        PushRouteEvent(type: PushRouteType.match, peerId: peerId),
      );
    }
  }

  String _platformName() {
    if (kIsWeb) return 'web';
    return defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android';
  }

  void dispose() {
    unawaited(_tokenRefreshSub?.cancel());
    unawaited(_foregroundSub?.cancel());
    unawaited(_openedAppSub?.cancel());
    unawaited(_routeController.close());
  }
}

final pushNotificationServiceProvider = Provider<PushNotificationService>((
  ref,
) {
  final service = PushNotificationService();
  ref.onDispose(service.dispose);
  return service;
});
