import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:love_and_friend/data/models/chat_line.dart';
import 'package:love_and_friend/data/models/discovery_filters.dart';
import 'package:love_and_friend/data/models/enums.dart';
import 'package:love_and_friend/data/repositories/repository_providers.dart';
import 'package:love_and_friend/features/discovery/application/discovery_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('SessionNotifier handles choose, bookmark, filters, safety, and unread', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    final container = ProviderContainer(
      overrides: buildRepositoryOverrides(prefs: prefs),
    );
    addTearDown(container.dispose);

    final initial = await container.read(sessionProvider.future);
    expect(initial.me, isNotNull);
    expect(initial.candidates, isNotEmpty);

    final notifier = container.read(sessionProvider.notifier);
    final first = initial.candidates.first; // Minh Anh

    // Bookmark toggle on and off.
    expect(await notifier.toggleBookmark(first), isTrue);
    expect(container.read(sessionProvider).value!.savedIds, contains(first.id));
    expect(await notifier.toggleBookmark(first), isFalse);

    // Like Minh Anh -> mutual match.
    final mutual = await notifier.choose(first, DecisionType.like);
    expect(mutual, isTrue);
    expect(container.read(sessionProvider).value!.isMatched(first.id), isTrue);

    // Update inbox preview via local message sent & clear unread.
    notifier.onLocalMessageSent(
      first.id,
      ChatLine('Hello', true, DateTime.now(), id: 'l1'),
    );
    expect(
      container.read(sessionProvider).value!.inbox.first.lastMessage,
      'Hello',
    );
    notifier.clearUnread(first.id);
    expect(container.read(unreadTotalProvider), 0);

    // Pass next candidate then resetSkipped restores them.
    final second = container.read(sessionProvider).value!.candidates.first;
    expect(await notifier.choose(second, DecisionType.pass), isFalse);
    expect(container.read(sessionProvider).value!.hasSkipped, isTrue);
    await notifier.resetSkipped();
    expect(
      container.read(sessionProvider).value!.candidates.any((p) => p.id == second.id),
      isTrue,
    );

    // Update filters.
    await notifier.updateFilters(
      const DiscoveryFilters(friendship: true, minAge: 20, maxAge: 35),
    );
    expect(container.read(sessionProvider).value!.filters.friendship, isTrue);

    // Unmatch and block/unblock.
    await notifier.unmatchUser(first);
    expect(container.read(sessionProvider).value!.isMatched(first.id), isFalse);

    await notifier.blockUser(second);
    expect(
      container.read(sessionProvider).value!.candidates.any((p) => p.id == second.id),
      isFalse,
    );
    await notifier.unblockUser(second.id);
  });
}
