import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:love_and_friend/app.dart';
import 'package:love_and_friend/data/repositories/demo/demo_chat_repository.dart';
import 'package:love_and_friend/data/repositories/demo/demo_local_storage.dart';
import 'package:love_and_friend/data/repositories/demo/demo_match_repository.dart';
import 'package:love_and_friend/data/repositories/repository_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

    await tester.pumpWidget(
      ProviderScope(
        overrides: buildRepositoryOverrides(prefs: prefs),
        child: const LoveFriendApp(),
      ),
    );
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

    final storage = DemoLocalStorage(prefs);
    final matchRepo = DemoMatchRepository(storage);
    final chatRepo = DemoChatRepository(storage);

    final inbox = await matchRepo.loadInbox();
    expect(inbox.map((t) => t.peer.id), contains('mai'));
    expect(inbox.first.lastMessage, 'Chào Minh Anh!');

    final messages = await chatRepo.loadMessages('mai');
    expect(messages.items.single.text, 'Chào Minh Anh!');
  });
}
