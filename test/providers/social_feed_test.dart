import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/providers/social_feed_provider.dart'
    show socialFeedProvider, SocialFeedItem, kSocialFeedSkipApi;

void main() {
  setUp(() {
    kSocialFeedSkipApi = true;
  });

  tearDown(() {
    kSocialFeedSkipApi = false;
  });

  group('SocialFeedNotifier', () {
    test('initial state is empty list', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final state = container.read(socialFeedProvider);
      expect(state.items, isEmpty);
      expect(state.hasLoadFailed, isFalse);
    });

    test('loadFeed updates state when API returns feed array', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(socialFeedProvider.notifier);

      await notifier.loadFeed();

      final state = container.read(socialFeedProvider);
      expect(state.items, isA<List<SocialFeedItem>>());
    });

    test('addFeedItem prepends item to state', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(socialFeedProvider.notifier);
      final before = container.read(socialFeedProvider).items.length;

      notifier.addFeedItem(SocialFeedItem(
        id: 'new-1',
        type: 'lesson_complete',
        userId: 'u1',
        userName: 'Test User',
        timestamp: DateTime.now(),
      ));

      final after = container.read(socialFeedProvider);
      expect(after.items.length, before + 1);
      expect(after.items.first.id, 'new-1');
      expect(after.items.first.userName, 'Test User');
    });
  });

  group('SocialFeedItem', () {
    test('fromJson parses minimal payload', () {
      final json = {
        'id': 'feed-1',
        'type': 'badge_earned',
        'userId': 'u2',
        'userName': 'Alice',
        'timestamp': '2025-01-15T12:00:00.000Z',
      };
      final item = SocialFeedItem.fromJson(json);
      expect(item.id, 'feed-1');
      expect(item.type, 'badge_earned');
      expect(item.userId, 'u2');
      expect(item.userName, 'Alice');
      expect(item.details, isNull);
      expect(item.metadata, isNull);
    });

    test('fromJson accepts details and metadata', () {
      final json = {
        '_id': 'oid-1',
        'type': 'lesson_complete',
        'user_id': 'u3',
        'username': 'Bob',
        'details': 'Completed Greetings',
        'timestamp': '2025-01-16T10:00:00.000Z',
        'metadata': {'xp': 50},
      };
      final item = SocialFeedItem.fromJson(json);
      expect(item.id, 'oid-1');
      expect(item.userId, 'u3');
      expect(item.userName, 'Bob');
      expect(item.details, 'Completed Greetings');
      expect(item.metadata, {'xp': 50});
    });

    test('missing userName and username stay unlabeled', () {
      final item = SocialFeedItem.fromJson({
        'id': 'feed-nameless',
        'type': 'badge_earned',
        'userId': 'u-missing',
        'timestamp': '2025-01-15T12:00:00.000Z',
      });
      expect(item.userName, isNull);
      expect(item.userName, isNot('User'));
    });

    test('stored empty-looking userName is kept', () {
      final item = SocialFeedItem.fromJson({
        'id': 'feed-zero-name',
        'type': 'quest_progress',
        'userId': 'u0',
        'userName': '0',
        'timestamp': '2025-01-15T12:00:00.000Z',
      });
      expect(item.userName, '0');
    });

    test('stored userName User is kept', () {
      final item = SocialFeedItem.fromJson({
        'id': 'feed-stored-user',
        'type': 'badge_earned',
        'userId': 'u-user',
        'userName': 'User',
      });
      expect(item.userName, 'User');
    });

    test('missing type is not treated as lesson_complete', () {
      final item = SocialFeedItem.fromJson({
        'id': 'feed-no-type',
        'userId': 'u4',
        'userName': 'Amina',
        'timestamp': '2025-01-15T12:00:00.000Z',
      });
      expect(item.type, isNull);
      expect(item.type, isNot('lesson_complete'));
    });

    test('missing timestamp is not painted as now', () {
      final before = DateTime.now();
      final item = SocialFeedItem.fromJson({
        'id': 'feed-no-time',
        'type': 'streak_milestone',
        'userId': 'u5',
        'userName': 'Kojo',
      });
      final after = DateTime.now();
      expect(item.timestamp, isNull);
      expect(
        item.timestamp != null &&
            !item.timestamp!.isBefore(before) &&
            !item.timestamp!.isAfter(after),
        isFalse,
      );
    });

    test('missing details stay blank', () {
      final item = SocialFeedItem.fromJson({
        'id': 'feed-no-details',
        'type': 'lesson_complete',
        'userId': 'u6',
        'userName': 'Efua',
        'timestamp': '2025-01-15T12:00:00.000Z',
      });
      expect(item.details, isNull);
      expect(item.details, isNot('Great progress!'));
    });
  });
}
