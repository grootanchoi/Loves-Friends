import 'package:flutter_test/flutter_test.dart';
import 'package:love_and_friend/data/models/demo_data.dart';
import 'package:love_and_friend/data/models/discovery_filters.dart';
import 'package:love_and_friend/data/models/enums.dart';
import 'package:love_and_friend/data/repositories/demo/demo_chat_repository.dart';
import 'package:love_and_friend/data/repositories/demo/demo_discovery_repository.dart';
import 'package:love_and_friend/data/repositories/demo/demo_local_storage.dart';
import 'package:love_and_friend/data/repositories/demo/demo_match_repository.dart';
import 'package:love_and_friend/data/repositories/demo/demo_safety_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late DemoLocalStorage storage;
  late DemoDiscoveryRepository discoveryRepo;
  late DemoMatchRepository matchRepo;
  late DemoChatRepository chatRepo;
  late DemoSafetyRepository safetyRepo;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    storage = DemoLocalStorage(prefs);
    discoveryRepo = DemoDiscoveryRepository(storage);
    matchRepo = DemoMatchRepository(storage);
    chatRepo = DemoChatRepository(storage);
    safetyRepo = DemoSafetyRepository(storage);
  });

  test('block removes match, hides from discovery/inbox, and prevents chat', () async {
    final mai = demoPeople.firstWhere((p) => p.id == 'mai');
    await discoveryRepo.choose(mai, DecisionType.like);
    expect((await matchRepo.loadInbox()).any((t) => t.peer.id == 'mai'), isTrue);

    await safetyRepo.blockUser('mai');

    expect((await matchRepo.loadInbox()).any((t) => t.peer.id == 'mai'), isFalse);
    final blocked = await safetyRepo.loadBlockedUsers();
    expect(blocked.map((p) => p.id), contains('mai'));
    expect(
      () => chatRepo.sendMessage('mai', 'Test'),
      throwsA(isA<StateError>()),
    );

    await safetyRepo.unblockUser('mai');
    expect(await safetyRepo.loadBlockedUsers(), isEmpty);
  });

  test('report auto-blocks user and hides from discovery', () async {
    await safetyRepo.reportUser(
      peerId: 'nam',
      reason: ReportReason.fake,
      note: 'Hồ sơ giả mạo',
    );

    final blocked = await safetyRepo.loadBlockedUsers();
    expect(blocked.map((p) => p.id), contains('nam'));
    final page = await discoveryRepo.fetchCandidates(
      filters: const DiscoveryFilters(),
      me: demoMe,
    );
    expect(page.items.any((p) => p.id == 'nam'), isFalse);
  });

  test('unmatch removes from inbox and prevents further messaging', () async {
    final mai = demoPeople.firstWhere((p) => p.id == 'mai');
    await discoveryRepo.choose(mai, DecisionType.like);
    await chatRepo.sendMessage('mai', 'Xin chào');

    await safetyRepo.unmatchUser('mai');

    expect((await matchRepo.loadInbox()).any((t) => t.peer.id == 'mai'), isFalse);
    expect(
      () => chatRepo.sendMessage('mai', 'Nhắn lại'),
      throwsA(isA<StateError>()),
    );
  });

  test('deleteAccount clears all local demo data', () async {
    final mai = demoPeople.firstWhere((p) => p.id == 'mai');
    await discoveryRepo.choose(mai, DecisionType.like);
    await chatRepo.sendMessage('mai', 'Xin chào');
    expect(storage.readAll(), isNotEmpty);

    await safetyRepo.deleteAccount();
    expect(storage.readAll(), isEmpty);
  });
}
