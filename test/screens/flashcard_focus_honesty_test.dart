import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/screens/village/flashcard_focus_screen.dart';
import 'package:lingafriq/services/capability_gate.dart';
import 'package:lingafriq/widgets/griot/griot_avatar.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final defaultOnError = FlutterError.onError;
  setUp(() {
    FlutterError.onError = (details) {
      if (details.exceptionAsString().contains('RenderFlex overflowed')) {
        return;
      }
      defaultOnError?.call(details);
    };
  });
  tearDown(() => FlutterError.onError = defaultOnError);

  CapabilityGate adultGate() {
    return CapabilityGate(
      get: (_) async => {
        'ok': true,
        'capabilities': {
          'is_minor': false,
          'tier': 'adult',
        },
      },
    );
  }

  CapabilityGate minorGate() {
    return CapabilityGate(
      get: (_) async => {
        'ok': true,
        'capabilities': {
          'is_minor': true,
          'tier': 'minor',
        },
      },
    );
  }

  Future<void> pumpLiveScreen(
    WidgetTester tester, {
    required FlashcardRosterLoader rosterLoader,
    CapabilityGate? capabilityGate,
  }) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await ScreenUtil.ensureScreenSize();
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(size: Size(390, 1600)),
            child: ScreenUtilInit(
              designSize: const Size(390, 844),
              builder: (_, __) => FlashcardFocusScreen(
                capabilityGate: capabilityGate ?? adultGate(),
                rosterLoader: rosterLoader,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
  }

  Future<void> pumpStrip(
    WidgetTester tester, {
    required FlashcardGroupStudyRoster roster,
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await ScreenUtil.ensureScreenSize();
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, __) => MaterialApp(
          home: Scaffold(
            body: FlashcardCoLearnerStrip(roster: roster),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  Future<void> disposeScreen(WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
    await tester.pump();
  }

  void expectNoMockDeck() {
    expect(find.text('Ọmọ'), findsNothing);
    expect(find.text('Àgbàlagbà'), findsNothing);
    expect(find.text('Child'), findsNothing);
    expect(find.text('Elder'), findsNothing);
    expect(find.text('I Know It'), findsNothing);
    expect(find.text('Review Later'), findsNothing);
    expect(find.text('LEVEL UP!'), findsNothing);
  }

  test('missing peer status stays unlabeled and is not invented online', () {
    expect(flashcardPeerAvatarStatus(const {}), isNull);
    expect(
      flashcardPeerAvatarStatus(const {'display_name': 'Circle peer'}),
      isNull,
    );
    expect(
      flashcardPeerAvatarStatus(const {'status': 'offline'}),
      GriotAvatarStatus.offline,
    );
    expect(
      flashcardPeerAvatarStatus(const {'status': 'online'}),
      GriotAvatarStatus.online,
    );
    expect(
      flashcardPeerAvatarStatus(const {'is_online': true}),
      GriotAvatarStatus.online,
    );
  });

  test('flashcardRosterFromApi keeps stored online and omits missing status', () {
    final roster = flashcardRosterFromApi({
      'ok': true,
      'roster': {
        'mode': 'matched_peers',
        'peers': [
          {
            'display_name': 'Stored online peer',
            'is_practice_bot': false,
            'status': 'online',
          },
          {
            'display_name': 'Unlabeled peer',
            'is_practice_bot': false,
          },
        ],
      },
    });
    expect(roster.peers, hasLength(2));
    expect(roster.peers[0].avatarStatus, GriotAvatarStatus.online);
    expect(roster.peers[1].avatarStatus, isNull);
  });

  testWidgets(
    'live screen shows content under review and does not play mock cards',
    (tester) async {
      await pumpLiveScreen(
        tester,
        rosterLoader: ({sessionId}) async => {
          'ok': true,
          'roster': {'mode': 'solo', 'peers': <Map<String, dynamic>>[]},
        },
      );

      expect(find.text(kFlashcardFocusContentUnderReview), findsOneWidget);
      expect(find.byKey(FlashcardFocusScreen.underReviewKey), findsOneWidget);
      expectNoMockDeck();
      expect(find.text('Try again'), findsNothing);
      await disposeScreen(tester);
    },
  );

  testWidgets(
    'missing peer status is not shown as online',
    (tester) async {
      await pumpStrip(
        tester,
        roster: FlashcardGroupStudyRoster.matched([
          const FlashcardCoLearner.matched(displayName: 'Circle peer'),
        ]),
      );

      final avatar = tester.widget<GriotAvatar>(find.byType(GriotAvatar));
      expect(avatar.status, isNot(GriotAvatarStatus.online));
      expect(avatar.status, isNull);
      expect(find.text('Circle peer'), findsOneWidget);
    },
  );

  testWidgets(
    'stored online peer status still shows online',
    (tester) async {
      await pumpLiveScreen(
        tester,
        rosterLoader: ({sessionId}) async => {
          'ok': true,
          'roster': {
            'mode': 'matched_peers',
            'peers': [
              {
                'display_name': 'Circle peer',
                'is_practice_bot': false,
                'status': 'online',
              },
            ],
          },
        },
      );

      expect(find.text('Circle peer'), findsOneWidget);
      final avatar = tester.widget<GriotAvatar>(find.byType(GriotAvatar));
      expect(avatar.status, GriotAvatarStatus.online);
      expectNoMockDeck();
      await disposeScreen(tester);
    },
  );

  testWidgets(
    'failed roster load shows Retry and does not fabricate peers',
    (tester) async {
      var loaderCalls = 0;
      await pumpLiveScreen(
        tester,
        rosterLoader: ({sessionId}) async {
          loaderCalls += 1;
          throw Exception('roster unavailable');
        },
      );

      expect(find.text(kFlashcardFocusRetry), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
      expect(find.text(kFlashcardCoLearnersEmpty), findsNothing);
      expect(find.text('Amina'), findsNothing);
      expect(find.text(FlashcardFocusScreen.practiceBotLabel), findsNothing);
      expectNoMockDeck();

      await tester.tap(find.text(kFlashcardFocusRetry));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(loaderCalls, 2);
      expect(find.text('Retry'), findsOneWidget);
      await disposeScreen(tester);
    },
  );

  testWidgets(
    'group-study minor block still hides matched peers',
    (tester) async {
      await pumpLiveScreen(
        tester,
        capabilityGate: minorGate(),
        rosterLoader: ({sessionId}) async => {
          'ok': true,
          'group_study_allowed': true,
          'roster': {
            'mode': 'matched_peers',
            'peers': [
              {
                'display_name': 'Circle peer',
                'is_practice_bot': false,
                'status': 'online',
              },
            ],
          },
        },
      );

      expect(find.text(kFlashcardGroupStudyMinorBlocked), findsOneWidget);
      expect(find.text('Circle peer'), findsNothing);
      expect(find.text(kFlashcardCoLearnersEmpty), findsOneWidget);
      expectNoMockDeck();
      await disposeScreen(tester);
    },
  );

  testWidgets(
    'practice bot path remains labelled as bot',
    (tester) async {
      await pumpStrip(
        tester,
        roster: const FlashcardGroupStudyRoster.practiceBot(),
      );
      expect(find.text(FlashcardFocusScreen.practiceBotLabel), findsOneWidget);
      final avatar = tester.widget<GriotAvatar>(find.byType(GriotAvatar));
      expect(avatar.status, GriotAvatarStatus.busy);
    },
  );
}
