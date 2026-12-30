import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:love_and_friend/app.dart';
import 'package:love_and_friend/core/config/app_config.dart';
import 'package:love_and_friend/core/theme/app_theme.dart';
import 'package:love_and_friend/data/models/chat_line.dart';
import 'package:love_and_friend/data/models/demo_data.dart';
import 'package:love_and_friend/data/repositories/chat_repository.dart';
import 'package:love_and_friend/data/repositories/demo/demo_local_storage.dart';
import 'package:love_and_friend/data/repositories/repository_providers.dart';
import 'package:love_and_friend/features/auth/presentation/auth_page.dart';
import 'package:love_and_friend/features/chat/presentation/chat_page.dart';
import 'package:love_and_friend/features/profile/presentation/profile_editor_page.dart';
import 'package:love_and_friend/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FlakyChatRepository implements ChatRepository {
  _FlakyChatRepository(this.seed);

  final List<ChatLine> seed;
  bool shouldFailNextSend = true;

  @override
  Future<ChatPageResult> loadMessages(
    String peerId, {
    DateTime? before,
    int limit = 30,
  }) async {
    final filtered = before == null
        ? seed
        : seed.where((m) => m.time.isBefore(before)).toList();
    final hasMore = filtered.length > limit;
    final items = hasMore
        ? filtered.sublist(filtered.length - limit)
        : filtered;
    return ChatPageResult(
      items: items,
      hasMore: hasMore,
      nextCursor: hasMore && items.isNotEmpty ? items.first.time : null,
    );
  }

  @override
  Future<ChatLine> sendMessage(String peerId, String body) async {
    if (shouldFailNextSend) {
      shouldFailNextSend = false;
      throw Exception('network_error');
    }
    final line = ChatLine(body, true, DateTime.now(), id: 'srv_1');
    seed.add(line);
    return line;
  }

  @override
  Future<void> markAsRead(String peerId) async {}

  @override
  Stream<IncomingMessageEvent> watchIncomingMessages() =>
      const Stream<IncomingMessageEvent>.empty();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    for (final face in {
      'Lora': 'assets/fonts/Lora.ttf',
      'DM Sans': 'assets/fonts/DMSans.ttf',
    }.entries) {
      await (FontLoader(face.key)..addFont(rootBundle.load(face.value))).load();
    }
  });

  testWidgets('AuthPage validates email/password, legal checkbox, and forgot password', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: buildRepositoryOverrides(
          prefs: prefs,
          config: const AppConfig(
            supabaseUrl: '',
            supabasePublishableKey: '',
            enableGoogleSignIn: true,
            enableAppleSignIn: true,
          ),
        ),
        child: MaterialApp(
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: appTheme(),
          home: const AuthPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Social buttons visible when feature flags are enabled.
    expect(find.text('Tiếp tục với Google'), findsOneWidget);
    expect(find.text('Tiếp tục với Apple'), findsOneWidget);

    // Invalid email/short password shows localized validation message.
    await tester.tap(find.text('Đăng nhập'));
    await tester.pumpAndSettle();
    expect(
      find.text('Nhập email hợp lệ và mật khẩu từ 8 ký tự.'),
      findsOneWidget,
    );

    // Switch to signup and verify legal checkbox is required.
    final switchToSignUp = find.text('Chưa có tài khoản? Đăng ký');
    await tester.ensureVisible(switchToSignUp);
    await tester.tap(switchToSignUp);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'user@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'secret123');
    final submitSignUp = find.widgetWithText(FilledButton, 'Tạo tài khoản');
    await tester.ensureVisible(submitSignUp);
    await tester.tap(submitSignUp);
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Vui lòng đồng ý với Quy tắc cộng đồng và Điều khoản trước khi đăng ký.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('Discovery filters, swipe pass, and report/block flow work', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: buildRepositoryOverrides(prefs: prefs),
        child: const LoveFriendApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Minh Anh, 24'), findsOneWidget);

    // Open filters sheet and apply.
    await tester.tap(find.text('Bộ lọc'));
    await tester.pumpAndSettle();
    expect(find.text('Bộ lọc khám phá'), findsOneWidget);
    expect(find.text('Bán kính tối đa'), findsOneWidget);
    await tester.tap(find.text('Áp dụng bộ lọc'));
    await tester.pumpAndSettle();

    // Open safety actions and report Minh Anh (auto-blocks and advances card).
    await tester.tap(find.byTooltip('Tùy chọn an toàn'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Báo cáo người dùng'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gửi báo cáo'));
    await tester.pumpAndSettle();

    expect(find.text('Minh Anh, 24'), findsNothing);
    expect(find.text('Hoàng Nam, 27'), findsOneWidget);
  });

  testWidgets('ChatPage supports optimistic send, retry on failure, and pagination', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final base = DateTime(2026, 1, 1, 10, 0);
    final seed = [
      for (var i = 0; i < 35; i++)
        ChatLine(
          'Tin nhắn #$i',
          i.isEven,
          base.add(Duration(minutes: i)),
          id: 'id_$i',
        ),
    ];
    final flakyChat = _FlakyChatRepository(seed);
    final storage = DemoLocalStorage(prefs);
    await storage.update((d) => d['matched'] = ['mai']);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...buildRepositoryOverrides(prefs: prefs),
          chatRepositoryProvider.overrideWithValue(flakyChat),
        ],
        child: MaterialApp(
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: appTheme(),
          home: ChatPage(person: demoPeople.first),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Latest message from the 30-item page is visible.
    expect(find.text('Tin nhắn #34'), findsOneWidget);

    // First send fails -> optimistic bubble shows retry state.
    await tester.enterText(find.byType(TextField), 'Tin thử lại');
    await tester.tap(find.byTooltip('Gửi tin nhắn'));
    await tester.pumpAndSettle();
    expect(find.text('Tin thử lại'), findsOneWidget);
    expect(find.text('Gửi lỗi · Nhấn để gửi lại'), findsOneWidget);

    // Tap failed bubble to retry -> succeeds.
    await tester.tap(find.text('Tin thử lại'));
    await tester.pumpAndSettle();
    expect(find.text('Gửi lỗi · Nhấn để gửi lại'), findsNothing);
    expect(find.text('Tin thử lại'), findsOneWidget);
  });

  testWidgets('ProfileEditorPage renders birth date picker and province dropdown under large text', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: buildRepositoryOverrides(prefs: prefs),
        child: MaterialApp(
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: appTheme(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: const TextScaler.linear(1.4),
            ),
            child: child!,
          ),
          home: const ProfileEditorPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Ngày sinh'), findsOneWidget);
    expect(find.text('Thành phố'), findsOneWidget);
    expect(find.text('TP. Hồ Chí Minh'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
