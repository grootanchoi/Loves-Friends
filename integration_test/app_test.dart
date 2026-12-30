import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:love_and_friend/app.dart';
import 'package:love_and_friend/data/repositories/repository_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Demo end-to-end flow: discover, like, match, chat, profile', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: buildRepositoryOverrides(prefs: prefs),
        child: const LoveFriendApp(),
      ),
    );
    await tester.pumpAndSettle();

    // 1. Discover Minh Anh and like her -> mutual match dialog.
    expect(find.text('Minh Anh, 24'), findsOneWidget);
    await tester.tap(find.text('Thích'));
    await tester.pumpAndSettle();
    expect(find.text('Hai bạn đã tương hợp!'), findsOneWidget);

    // 2. Open chat from match dialog and send a message.
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Nhắn tin'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Chào Minh Anh!');
    await tester.tap(find.byTooltip('Gửi tin nhắn'));
    await tester.pumpAndSettle();
    expect(find.text('Chào Minh Anh!'), findsOneWidget);

    // 3. Navigate back and verify profile & safety section.
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hồ sơ').last);
    await tester.pumpAndSettle();
    expect(find.text('Hồ sơ của tôi'), findsOneWidget);
    expect(find.text('Cài đặt thông báo'), findsOneWidget);
    expect(find.text('Danh sách đã chặn'), findsOneWidget);
  });
}
