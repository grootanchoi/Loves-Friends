import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:love_and_friend/main.dart';
import 'package:love_and_friend/store.dart';
import 'package:love_and_friend/models.dart';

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
  testWidgets('Mobile discovery, mutual match, and message persist locally', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(LoveFriendApp(prefs: prefs));
    await tester.pumpAndSettle();
    expect(find.text('Minh Anh, 24'), findsOneWidget);
    await tester.tap(find.text('Thích'));
    await tester.pumpAndSettle();
    expect(find.text('Hai bạn đã tương hợp!'), findsOneWidget);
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
    final reopened = AppStore(prefs);
    await reopened.load();
    expect(reopened.matched, contains('mai'));
    expect((await reopened.messages('mai')).single.text, 'Chào Minh Anh!');
  });
  test(
    'Mode, filters, bookmarks, and skips affect discovery independently',
    () async {
      SharedPreferences.setMockInitialValues({});
      final s = AppStore(await SharedPreferences.getInstance());
      await s.load();
      s.friendship = true;
      expect(s.candidates.any((p) => p.id == 'nam'), isFalse);
      final p = people.first;
      await s.bookmark(p);
      await s.choose(p, false);
      expect(s.candidates.contains(p), isFalse);
      await s.resetSkipped();
      expect(s.candidates.contains(p), isTrue);
      expect(s.saved, contains(p.id));
      s.minAge = 27;
      expect(s.candidates.every((p) => p.age >= 27), isTrue);
    },
  );
}
