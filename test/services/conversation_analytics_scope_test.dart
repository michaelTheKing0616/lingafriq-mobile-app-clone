import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/db/app_database.dart';
import 'package:lingafriq/models/conversation_analytics_model.dart';
import 'package:lingafriq/models/profile_model.dart';
import 'package:lingafriq/providers/auth_provider.dart';
import 'package:lingafriq/providers/shared_preferences_provider.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/screens/progress/progress_coach_section.dart';
import 'package:lingafriq/services/ai_chat_integration_service.dart';
import 'package:lingafriq/services/conversation_analytics_scope.dart';
import 'package:lingafriq/services/conversation_analytics_service.dart';
import 'package:lingafriq/services/journey_account_scope.dart';
import 'package:lingafriq/services/sync/outbox_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../onboarding_v2/kit.dart';

ProfileModel _user(int id) => ProfileModel(
  id: id,
  email: 'learner$id@lingafriq.test',
  username: 'learner$id',
  first_name: 'Ada',
  last_name: 'Obi',
  is_current_user: true,
  rank: null,
  nationality: 'NG',
  agree_to_privacy_terms: true,
  avatar: null,
  completed_point: 0,
);

ConversationSession _chat(String id, [String fix = 'Mo wà ní ilé.']) =>
    ConversationSession(
      sessionId: id,
      language: 'Yoruba',
      startTime: DateTime.now(),
      messageCount: 6,
      wordCount: 40,
      corrections: [fix],
    );

final _legacy = ConversationAnalytics(
  language: 'Yoruba',
  sessions: [_chat('old')],
  lastActivity: DateTime.now(),
).toJsonString();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late ProviderContainer c;
  late SharedPreferences prefs;
  late List<Map<String, dynamic>> queued;

  Future<void> start([Map<String, Object> stored = const {}]) async {
    SharedPreferences.setMockInitialValues(stored);
    prefs = await SharedPreferences.getInstance();
    queued = [];
    c = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(
          SharedPreferencesProvider(prefs),
        ),
        conversationSyncQueueProvider.overrideWithValue(
          (data) async => queued.add(data),
        ),
      ],
    );
    addTearDown(c.dispose);
  }

  Future<void> signIn(int? id) async {
    c.read(userProvider.notifier).overrideUser(id == null ? null : _user(id));
    if (id != null) await JourneyAccountScope.claimFor(id);
  }

  ConversationAnalyticsService service() =>
      c.read(conversationAnalyticsServiceProvider);

  Future<List<String>> ids(ConversationAnalyticsService s) async => [
    for (final x in (await s.loadAnalytics('Yoruba')).sessions) x.sessionId,
  ];

  setUp(() => start());

  test('the next account sees none of the previous chats', () async {
    await signIn(1);
    await service().recordSession(_chat('a'), sync: false);
    expect(await ids(service()), ['a']);

    await signIn(null);
    expect(await service().readAnyStored(), isNull);

    await signIn(2);
    expect(await ids(service()), isEmpty);
    expect(await service().readStored('Yoruba'), isNull);
    expect(await service().readAnyStored(), isNull);

    await service().recordSession(_chat('b'));
    expect(queued.single['user_id'], '2');
    final sent = ConversationAnalytics.fromJson(
      queued.single['analytics'] as Map<String, dynamic>,
    );
    expect([for (final s in sent.sessions) s.sessionId], ['b']);

    await signIn(1);
    expect(await ids(service()), ['a']);
  });

  test('a chat left open cannot write or sync after a switch', () async {
    await signIn(1);
    final first = service();
    await first.recordSession(_chat('a'), sync: false);

    await signIn(2);
    await c
        .read(aiChatIntegrationServiceProvider)
        .recordConversationSession(
          sessionId: 'late',
          language: 'Yoruba',
          startTime: DateTime.now(),
          messageCount: 3,
          wordCount: 9,
          topics: const [],
          fluencyScore: 0,
          errorCount: 0,
          corrections: const [],
          vocabularyUsed: const {},
          metadata: const {},
          owner: first,
        );
    expect(queued, isEmpty);
    expect(await ids(first), isEmpty);
    expect(await service().readAnyStored(), isNull);

    await signIn(1);
    expect(await ids(service()), ['a']);
  });

  test('nothing is kept while signed out', () async {
    await service().recordSession(_chat('a'));
    expect(prefs.getKeys(), isEmpty);
    expect(queued, isEmpty);
  });

  test('data saved before accounts were kept apart is discarded', () async {
    await start({'conversation_analytics_Yoruba': _legacy});
    await signIn(1);
    expect(await service().readAnyStored(), isNull);
    expect(await ids(service()), isEmpty);
    expect(prefs.containsKey('conversation_analytics_Yoruba'), isFalse);
  });

  test('deleting an account deletes only its chats', () async {
    await signIn(10);
    await service().recordSession(_chat('other'), sync: false);
    await signIn(11);
    final open = service();
    await open.recordSession(_chat('mine'), sync: false);
    await prefs.setString('conversation_analytics_Igbo', _legacy);

    await c.read(authProvider.notifier).signOut(deleteAccount: true);
    await open.recordSession(_chat('late'));

    final left = prefs.getKeys().where(
      (k) =>
          k.startsWith(ConversationAnalyticsScope.prefixFor('11')) ||
          k.startsWith(ConversationAnalyticsScope.legacyPrefix),
    );
    expect(left, isEmpty);
    expect(queued, isEmpty);
    expect(
      prefs.containsKey(ConversationAnalyticsScope.keyFor('10', 'Yoruba')),
      isTrue,
    );
  });

  test('a queued upload leaves only for its owner', () async {
    await signIn(1);
    await service().recordSession(_chat('a'));
    final row = queued.single;

    final sent = await ConversationAnalyticsScope.release(row);
    expect(sent!['user_id'], '1');
    expect(sent.containsKey(JourneyAccountScope.outboxOwnerField), isFalse);

    final untagged = {...row}..remove(JourneyAccountScope.outboxOwnerField);
    expect(await ConversationAnalyticsScope.release(untagged), isNull);

    await signIn(2);
    expect(await ConversationAnalyticsScope.release(row), isNull);
  });

  test('queued uploads of a deleted account are removed', () async {
    final db = LingAfriqDatabase.memory();
    addTearDown(db.close);
    final store = OutboxService();
    await store.open(db);
    Future<OutboxRecord> add(String user, String type) => store.enqueue(
      type: 'progress_sync',
      payload: {'user_id': user, 'type': type},
    );
    await add('1', ConversationAnalyticsScope.syncType);
    final dead = await add('1', ConversationAnalyticsScope.syncType);
    await store.deadLetter(dead.id, error: 'invalid_operation');
    final other = await add('2', ConversationAnalyticsScope.syncType);
    final unrelated = await add('1', 'lesson');

    await store.discardWhere(
      (r) => ConversationAnalyticsScope.isSyncOf('1', r.type, r.payload),
    );
    expect(
      store.due().map((r) => r.id),
      unorderedEquals([other.id, unrelated.id]),
    );
    expect(store.deadLetters, isEmpty);
  });

  testWidgets('Progress drops the previous account on a switch', (t) async {
    await t.runAsync(() async {
      await signIn(1);
      await service().recordSession(_chat('a'), sync: false);
    });
    await pumpJourney(
      t,
      const Scaffold(
        body: SingleChildScrollView(child: ProgressCoachSection()),
      ),
      container: c,
      reduced: true,
    );
    expect(find.byKey(const Key('coach-metrics')), findsOneWidget);

    c.read(userProvider.notifier).overrideUser(_user(2));
    await t.pump();
    expect(find.byKey(const Key('coach-metrics')), findsNothing);
    await t.pumpAndSettle();
    expect(find.byKey(const Key('progress-coach-empty')), findsOneWidget);
  });
}
