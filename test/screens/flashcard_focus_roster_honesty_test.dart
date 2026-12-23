import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/screens/village/flashcard_focus_screen.dart';
import 'package:lingafriq/services/capability_gate.dart';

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

  const fakePeerNames = ['Amina', 'Kwame', 'Amara', 'Tendai', 'Chiamaka'];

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

  Future<void> pumpLiveScreen(
    WidgetTester tester, {
    required FlashcardRosterLoader rosterLoader,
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
                capabilityGate: adultGate(),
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

  void expectNoFakeParticipants() {
    for (final name in fakePeerNames) {
      expect(find.text(name), findsNothing);
      expect(find.text('$name K.'), findsNothing);
      expect(find.text('$name O.'), findsNothing);
    }
    expect(find.text(FlashcardFocusScreen.practiceBotLabel), findsNothing);
    expect(find.textContaining('studying now'), findsNothing);
    expect(find.textContaining('co-learners'), findsNothing);
  }

  Future<void> disposeScreen(WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
    await tester.pump();
  }

  testWidgets(
    'live screen shows empty co-learner copy when roster is empty',
    (tester) async {
      var loaderCalls = 0;
      await pumpLiveScreen(
        tester,
        rosterLoader: ({sessionId}) async {
          loaderCalls += 1;
          return {
            'ok': true,
            'roster': {'mode': 'solo', 'peers': <Map<String, dynamic>>[]},
          };
        },
      );

      expect(loaderCalls, 1);
      expect(find.byType(FlashcardFocusScreen), findsOneWidget);
      expect(find.text(kFlashcardCoLearnersEmpty), findsOneWidget);
      expectNoFakeParticipants();
      await disposeScreen(tester);
    },
  );

  testWidgets(
    'live screen shows Retry when roster request fails',
    (tester) async {
      await pumpLiveScreen(
        tester,
        rosterLoader: ({sessionId}) async {
          throw Exception('roster unavailable');
        },
      );

      expect(find.text('Retry'), findsOneWidget);
      expect(find.text(kFlashcardCoLearnersEmpty), findsNothing);
      expectNoFakeParticipants();
      await disposeScreen(tester);
    },
  );

  testWidgets(
    'live screen shows Retry when roster payload is missing',
    (tester) async {
      await pumpLiveScreen(
        tester,
        rosterLoader: ({sessionId}) async => {'ok': false},
      );

      expect(find.text('Retry'), findsOneWidget);
      expect(find.text(kFlashcardCoLearnersEmpty), findsNothing);
      expectNoFakeParticipants();
      await disposeScreen(tester);
    },
  );

  testWidgets('tapping Retry reloads roster after failure', (tester) async {
    var loaderCalls = 0;
    await pumpLiveScreen(
      tester,
      rosterLoader: ({sessionId}) async {
        loaderCalls += 1;
        if (loaderCalls == 1) {
          throw Exception('roster unavailable');
        }
        return {
          'ok': true,
          'roster': {'mode': 'solo', 'peers': <Map<String, dynamic>>[]},
        };
      },
    );

    expect(loaderCalls, 1);
    expect(find.text('Retry'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(loaderCalls, 2);
    expect(find.text(kFlashcardCoLearnersEmpty), findsOneWidget);
    expect(find.text('Retry'), findsNothing);
    await disposeScreen(tester);
  });

  testWidgets(
    'live screen shows only co-learners from the roster API payload',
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
                'has_mic': true,
              },
              {
                'display_name': 'Study partner',
                'is_practice_bot': false,
                'has_mic': false,
              },
            ],
          },
        },
      );

      expect(find.text('Circle peer'), findsOneWidget);
      expect(find.text('Study partner'), findsOneWidget);
      expect(find.text(kFlashcardCoLearnersEmpty), findsNothing);
      expectNoFakeParticipants();
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is Semantics &&
              widget.properties.label == 'Co-learner Circle peer',
        ),
        findsOneWidget,
      );
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is Semantics &&
              widget.properties.label == 'Co-learner Study partner',
        ),
        findsOneWidget,
      );
      await disposeScreen(tester);
    },
  );
}
