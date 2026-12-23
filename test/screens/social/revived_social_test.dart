import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/my_app.dart';
import 'package:lingafriq/screens/social/revived_social_screens.dart';
import 'package:lingafriq/services/social/revived_social.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('age gate locks minor, unknown, and a failed server flag', () {
    expect(ageGateFromJson({'ok': true, 'band': 'adult'}).allowsChat, isTrue);
    expect(ageGateFromJson({'ok': true, 'band': 'minor'}).allowsChat, isFalse);
    expect(ageGateFromJson({'ok': true, 'band': 'unknown'}).allowsChat, isFalse);
    expect(ageGateFromJson({'ok': false, 'band': 'adult'}).allowsChat, isFalse);
  });

  test('adult chat tools do not offer a DM to unknown or minor peers', () {
    expect(
      revivedAdultMayOfferDirectMessage(
        viewer: SocialAgeBand.adult,
        peer: SocialAgeBand.unknown,
      ),
      isFalse,
    );
    expect(
      revivedAdultMayOfferDirectMessage(
        viewer: SocialAgeBand.adult,
        peer: SocialAgeBand.minor,
      ),
      isFalse,
    );
    expect(
      revivedAdultMayOfferDirectMessage(
        viewer: SocialAgeBand.adult,
        peer: socialAgeBandFromPeer(const <String, dynamic>{}),
      ),
      isFalse,
    );
    expect(
      revivedAdultMayOfferDirectMessage(
        viewer: SocialAgeBand.adult,
        peer: SocialAgeBand.adult,
      ),
      isTrue,
    );
  });

  test('block and report stay in retry when the server declines', () {
    final SafetyActionResult declined = safetyActionFromJson(
      const <String, dynamic>{'ok': false},
      successMessage: 'sent',
      failureMessage: 'retry',
    );
    expect(declined.accepted, isFalse);
    final SafetyActionResult accepted = safetyActionFromJson(
      const <String, dynamic>{'ok': true, 'caseId': 'c1'},
      successMessage: 'sent',
      failureMessage: 'retry',
    );
    expect(accepted.accepted, isTrue);
  });

  test('moderation denies anyone the server does not call a moderator', () {
    expect(
      moderationFromJson(
        const <String, dynamic>{'ok': true, 'moderator': false},
        denial: 'no',
      ).isModerator,
      isFalse,
    );
    expect(
      moderationFromJson(
        const <String, dynamic>{'ok': true, 'moderator': true},
        denial: 'no',
      ).isModerator,
      isTrue,
    );
  });

  test('family keeps only server rows and denies a non-guardian', () {
    final FamilyDashboardData denied = familyFromJson(
      const <String, dynamic>{'ok': false, 'message': 'not a guardian'},
    );
    expect(denied.isGuardian, isFalse);
    expect(denied.childLabels, isEmpty);
    final FamilyDashboardData empty = familyFromJson(
      const <String, dynamic>{
        'ok': true,
        'guardian': true,
        'children': <Object>[],
        'approvals': <Object>[],
      },
    );
    expect(empty.isGuardian, isTrue);
    expect(empty.childLabels, isEmpty);
    final FamilyDashboardData rows = familyFromJson(
      const <String, dynamic>{
        'ok': true,
        'guardian': true,
        'children': <Object>[
          <String, String>{'label': 'Ada'},
        ],
        'approvals': <Object>[
          <String, String>{'label': 'Circle request'},
        ],
      },
    );
    expect(rows.childLabels, <String>['Ada']);
    expect(rows.approvalLabels, <String>['Circle request']);
  });

  test('family hub keeps stored link names and rejects a malformed payload', () {
    final FamilyDashboardData live = familyFromJson(
      const <String, dynamic>{
        'ok': true,
        'links': <Object>[
          <String, Object>{'child_user_id': 42, 'child_name': 'Ada'},
          <String, Object>{'child_user_id': 7},
        ],
      },
    );
    expect(live.isGuardian, isTrue);
    expect(live.childLabels, <String>['Ada']);
    expect(live.children, hasLength(2));
    expect(live.children.last.name, isNull);
    expect(
      () => familyFromJson(const <String, dynamic>{'ok': true}),
      throwsA(isA<SocialRequestException>()),
    );
    expect(
      () => familyFromJson(const <String, dynamic>{}),
      throwsA(isA<SocialRequestException>()),
    );
    final FamilyDashboardData notGuardian = familyFromJson(
      const <String, dynamic>{'guardian': false},
    );
    expect(notGuardian.isGuardian, isFalse);
  });

  test('Plus stays off unless the store is configured and the server confirms', () {
    expect(
      plusFromJson(
        const <String, dynamic>{'entitled': true},
        storeConfigured: false,
      ).serverConfirmed,
      isFalse,
    );
    expect(
      plusFromJson(
        const <String, dynamic>{
          'ok': true,
          'entitled': true,
          'source': 'client',
        },
        storeConfigured: true,
      ).serverConfirmed,
      isFalse,
    );
    expect(
      plusFromJson(
        const <String, dynamic>{
          'ok': true,
          'entitled': true,
          'source': 'server',
        },
        storeConfigured: true,
      ).serverConfirmed,
      isTrue,
    );
  });

  test('welcome guidelines are recorded once', () {
    final ChatWelcomeStore store = ChatWelcomeStore();
    expect(store.hasAccepted('ada'), isFalse);
    store.accept('ada');
    expect(store.hasAccepted('ada'), isTrue);
    store.accept('  ');
    expect(store.hasAccepted(''), isFalse);
  });

  test('app routes register chat, family, and Plus', () {
    expect(
      generateAppRoute(const RouteSettings(name: '/village/chat-search')),
      isNotNull,
    );
    expect(
      generateAppRoute(const RouteSettings(name: 'me/family')),
      isNotNull,
    );
    expect(generateAppRoute(const RouteSettings(name: 'me/plus')), isNotNull);
    expect(
      generateAppRoute(const RouteSettings(name: 'village/moderation')),
      isNotNull,
    );
    expect(
      generateAppRoute(const RouteSettings(name: 'village/chat-welcome')),
      isNotNull,
    );
  });

  testWidgets('a failed block shows retry and does not say it was accepted', (
    tester,
  ) async {
    final RevivedSocialClient client = RevivedSocialClient(
      get: (String path) async => const <String, dynamic>{'ok': false},
      post: (String path, Map<String, dynamic> body) async =>
          const <String, dynamic>{'ok': false},
    );
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: RevivedContactInfoScreen(client: client, userId: '9'),
      ),
    );
    await tester.tap(find.text('Block'));
    await tester.pumpAndSettle();
    expect(find.byKey(RevivedContactInfoScreen.retryKey), findsOneWidget);
    expect(find.byKey(RevivedContactInfoScreen.acceptedKey), findsNothing);
    expect(find.text('Blocked on the server.'), findsNothing);
  });

  testWidgets('Plus does not start a purchase when the store is missing', (
    tester,
  ) async {
    var posts = 0;
    final RevivedSocialClient client = RevivedSocialClient(
      get: (String path) async => const <String, dynamic>{'ok': false},
      post: (String path, Map<String, dynamic> body) async {
        posts += 1;
        return const <String, dynamic>{
          'ok': true,
          'entitled': true,
          'source': 'server',
        };
      },
    );
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: RevivedPlusScreen(client: client, storeConfigured: false),
      ),
    );
    expect(find.byKey(RevivedPlusScreen.unavailableKey), findsOneWidget);
    await tester.tap(find.text('Buy Plus'));
    await tester.pumpAndSettle();
    expect(posts, 0);
    expect(find.byKey(RevivedPlusScreen.entitledKey), findsNothing);
  });

  testWidgets('steward queue offers mute, timeout and slow mode and reports only server-confirmed saves', (
    tester,
  ) async {
    final List<String> posted = <String>[];
    final RevivedSocialClient client = RevivedSocialClient(
      get: (String path) async => <String, dynamic>{
        'ok': true,
        'moderator': true,
        'queue': <Map<String, dynamic>>[
          <String, dynamic>{
            'id': 'm1',
            'text': 'reported text',
            'sender_id': 'u7',
            'room_id': 'global',
          },
        ],
      },
      post: (String path, Map<String, dynamic> body) async {
        posted.add(path);
        if (path == '/chat/moderation/mute') {
          return <String, dynamic>{
            'ok': true,
            'sanction': <String, dynamic>{'id': 's1'},
          };
        }
        return <String, dynamic>{'ok': false};
      },
    );
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: RevivedModerationScreen(client: client)),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey<String>('moderation-mute-m1')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey<String>('moderation-mute-m1')));
    await tester.pumpAndSettle();
    expect(posted, <String>['/chat/moderation/mute']);
    expect(find.text('Saved on the server.'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('moderation-slow-m1')));
    await tester.pumpAndSettle();
    expect(posted.last, '/chat/moderation/slow-mode');
    expect(find.text('The action was not saved. Try again.'), findsOneWidget);
    expect(find.text('Saved on the server.'), findsNothing);
  });

  testWidgets('P-186 steward can escalate a queued message and sees escalated only when the server stores it', (
    tester,
  ) async {
    final List<Map<String, dynamic>> bodies = <Map<String, dynamic>>[];
    bool confirm = true;
    final RevivedSocialClient client = RevivedSocialClient(
      get: (String path) async => <String, dynamic>{
        'ok': true,
        'moderator': true,
        'queue': <Map<String, dynamic>>[
          <String, dynamic>{'id': 'm1', 'text': 'reported text'},
        ],
      },
      post: (String path, Map<String, dynamic> body) async {
        bodies.add(<String, dynamic>{'path': path, ...body});
        if (confirm) {
          return <String, dynamic>{
            'ok': true,
            'escalation': <String, dynamic>{'id': 'e1', 'status': 'open'},
          };
        }
        return <String, dynamic>{'ok': true};
      },
    );
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: RevivedModerationScreen(client: client)),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Escalate to staff'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey<String>('moderation-escalate-m1')));
    await tester.pumpAndSettle();
    expect(bodies.single['path'], '/chat/moderation/escalate');
    expect(bodies.single['message_id'], 'm1');
    expect(find.text('Escalated to staff.'), findsOneWidget);

    confirm = false;
    await tester.tap(find.byKey(const ValueKey<String>('moderation-escalate-m1')));
    await tester.pumpAndSettle();
    expect(find.text('Escalated to staff.'), findsNothing);
    expect(find.text('The action was not saved. Try again.'), findsOneWidget);
  });

  testWidgets('a non-steward sees no queue and no steward actions', (
    tester,
  ) async {
    final RevivedSocialClient client = RevivedSocialClient(
      get: (String path) async => <String, dynamic>{'ok': true, 'moderator': false},
      post: (String path, Map<String, dynamic> body) async =>
          <String, dynamic>{'ok': false},
    );
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: RevivedModerationScreen(client: client)),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(RevivedModerationScreen.deniedKey), findsOneWidget);
    expect(find.text('Mute sender'), findsNothing);
  });
}
