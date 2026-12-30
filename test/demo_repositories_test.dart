import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:love_and_friend/data/models/chat_line.dart';
import 'package:love_and_friend/data/models/demo_data.dart';
import 'package:love_and_friend/data/models/discovery_filters.dart';
import 'package:love_and_friend/data/models/enums.dart';
import 'package:love_and_friend/data/repositories/demo/demo_auth_repository.dart';
import 'package:love_and_friend/data/repositories/demo/demo_bookmark_repository.dart';
import 'package:love_and_friend/data/repositories/demo/demo_chat_repository.dart';
import 'package:love_and_friend/data/repositories/demo/demo_discovery_repository.dart';
import 'package:love_and_friend/data/repositories/demo/demo_local_storage.dart';
import 'package:love_and_friend/data/repositories/demo/demo_match_repository.dart';
import 'package:love_and_friend/data/repositories/demo/demo_profile_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late DemoLocalStorage storage;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    storage = DemoLocalStorage(prefs);
  });

  test('DemoAuthRepository exposes local demo identity', () async {
    const repo = DemoAuthRepository();
    expect(repo.currentUserId, 'me');
    expect(repo.requiresAuthentication, isFalse);
    expect(repo.canSignOut, isFalse);
    expect(await repo.authUserIdChanges().first, 'me');
  });

  test('DemoProfileRepository loads default and persists updates', () async {
    final repo = DemoProfileRepository(storage);
    expect((await repo.getMyProfile())?.name, demoMe.name);

    final pngBytes = Uint8List.fromList([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A]);
    final updated = await repo.upsertProfile(
      demoMe.copyWith(name: 'An Nguyễn', age: 26),
      imageBytes: pngBytes,
    );

    expect(updated.name, 'An Nguyễn');
    expect(
      updated.photo.startsWith('file://') ||
          updated.photo.startsWith('data:image/png;base64,'),
      isTrue,
    );
    expect((await repo.getMyProfile())?.name, 'An Nguyễn');
  });

  test(
    'DemoDiscoveryRepository supports pagination, choose, resetSkipped, filters',
    () async {
      final repo = DemoDiscoveryRepository(storage);
      final matchRepo = DemoMatchRepository(storage);

      final page1 = await repo.fetchCandidates(
        filters: const DiscoveryFilters(),
        me: demoMe,
        limit: 2,
      );
      expect(page1.items, hasLength(2));
      expect(page1.hasMore, isTrue);
      expect(page1.nextCursor, isNotNull);

      final page2 = await repo.fetchCandidates(
        filters: const DiscoveryFilters(),
        me: demoMe,
        cursor: page1.nextCursor,
        limit: 2,
      );
      expect(page2.items, hasLength(2));
      expect(
        page2.items.map((p) => p.id),
        isNot(contains(page1.items.first.id)),
      );

      final mai = demoPeople.firstWhere((p) => p.id == 'mai');
      final nam = demoPeople.firstWhere((p) => p.id == 'nam');

      expect(await repo.choose(nam, DecisionType.pass), isFalse);
      expect(await repo.choose(mai, DecisionType.like), isTrue);
      final inbox = await matchRepo.loadInbox();
      expect(inbox.map((t) => t.peer.id), contains('mai'));

      await repo.resetSkipped();
      final afterReset = await repo.fetchCandidates(
        filters: const DiscoveryFilters(),
        me: demoMe,
      );
      expect(afterReset.items.any((p) => p.id == 'nam'), isTrue);
      expect(afterReset.items.any((p) => p.id == 'mai'), isFalse);
      expect(afterReset.hasSkipped, isFalse);

      const nextFilters = DiscoveryFilters(
        friendship: true,
        minAge: 22,
        maxAge: 30,
        sameCity: true,
      );
      await repo.saveFilters(nextFilters);
      expect(await repo.loadFilters(), equals(nextFilters));
    },
  );

  test('DemoBookmarkRepository toggles and loads saved profiles', () async {
    final repo = DemoBookmarkRepository(storage);
    expect(await repo.loadSavedIds(), isEmpty);

    final afterAdd = await repo.toggleBookmark('mai');
    expect(afterAdd, contains('mai'));
    final savedProfiles = await repo.loadSavedProfiles();
    expect(savedProfiles.single.id, 'mai');

    final afterRemove = await repo.toggleBookmark('mai');
    expect(afterRemove, isEmpty);
  });

  test(
    'DemoChatRepository supports cursor pagination, unread counts, and markAsRead',
    () async {
      final discoveryRepo = DemoDiscoveryRepository(storage);
      final matchRepo = DemoMatchRepository(storage);
      final chatRepo = DemoChatRepository(storage);

      expect(
        () => chatRepo.sendMessage('mai', 'Xin chào'),
        throwsA(isA<StateError>()),
      );

      final mai = demoPeople.firstWhere((p) => p.id == 'mai');
      await discoveryRepo.choose(mai, DecisionType.like);

      // Seed 5 messages including 2 unread incoming messages.
      final base = DateTime(2026, 1, 1, 10, 0);
      await storage.update((data) {
        data['threads'] = {
          'mai': [
            for (var i = 0; i < 5; i++)
              ChatLine(
                'Tin $i',
                i.isEven,
                base.add(Duration(minutes: i)),
                id: 'm$i',
              ).toMap(),
          ],
        };
      });

      final inboxBefore = await matchRepo.loadInbox();
      expect(inboxBefore.single.lastMessage, 'Tin 4');
      expect(inboxBefore.single.unreadCount, 2);

      final latestPage = await chatRepo.loadMessages('mai', limit: 3);
      expect(latestPage.items.map((m) => m.text), ['Tin 2', 'Tin 3', 'Tin 4']);
      expect(latestPage.hasMore, isTrue);
      expect(latestPage.nextCursor, isNotNull);

      final olderPage = await chatRepo.loadMessages(
        'mai',
        before: latestPage.nextCursor,
        limit: 3,
      );
      expect(olderPage.items.map((m) => m.text), ['Tin 0', 'Tin 1']);
      expect(olderPage.hasMore, isFalse);

      await chatRepo.markAsRead('mai');
      final inboxAfter = await matchRepo.loadInbox();
      expect(inboxAfter.single.unreadCount, 0);
    },
  );
}
