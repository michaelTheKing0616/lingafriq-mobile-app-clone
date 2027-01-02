import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/conversation_analytics_model.dart';
import 'package:lingafriq/screens/ai_chat/conversation_analytics_screen.dart';
import 'package:lingafriq/screens/learning/speak_engine_lab_screen.dart';
import 'package:lingafriq/screens/tutor/tutor_ai_honesty.dart';
import 'package:lingafriq/screens/tutor/tutor_story_mode_screen.dart';
import 'package:lingafriq/services/conversation_analytics_scope.dart';
import 'package:lingafriq/services/conversation_analytics_service.dart';
import 'package:lingafriq/widgets/polie/polie_components.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _host(Widget child) {
  return ProviderScope(
    overrides: [conversationOwnerProvider.overrideWithValue('7')],
    child: ScreenUtilInit(
      designSize: const Size(428, 926),
      minTextAdapt: true,
      builder: (BuildContext context, Widget? _) {
        return MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: child,
        );
      },
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('tutor JSON that is not an object is rejected', () {
    expect(() => parseTutorJsonOrThrow('not json'), throwsException);
    expect(
      parseTutorJsonOrThrow('{"response":"Ẹ n lẹ"}')['response'],
      'Ẹ n lẹ',
    );
  });

  test('recommendation uses the weakest saved skill', () {
    expect(recommendedTutorModeId(const <String, double>{}), isNull);
    expect(
      recommendedTutorModeId(const <String, double>{
        'grammar': 80,
        'pronunciation': 40,
      }),
      'pronunciation',
    );
  });

  test('stored corrections and words appear on the insight story', () {
    final CoachInsightStory? story = storyFromAnalytics(
      ConversationAnalytics(
        language: 'yoruba',
        sessions: <ConversationSession>[
          ConversationSession(
            sessionId: 's1',
            language: 'yoruba',
            startTime: DateTime.utc(2026, 1, 1),
            messageCount: 2,
            wordCount: 6,
            corrections: const <String>['Use ẹ káàsán'],
            vocabularyUsed: const <String, int>{'ọjà': 2},
          ),
        ],
      ),
    );
    expect(story, isNotNull);
    expect(story!.corrections, <String>['Use ẹ káàsán']);
    expect(story.wordsUsed, <String>['ọjà']);
  });

  testWidgets('coach insights without a language still load saved sessions', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      ConversationAnalyticsScope.keyFor('7', 'yoruba'): ConversationAnalytics(
        language: 'yoruba',
        sessions: <ConversationSession>[
          ConversationSession(
            sessionId: 's1',
            language: 'yoruba',
            startTime: DateTime.utc(2026, 1, 1),
            messageCount: 2,
            wordCount: 6,
            topics: const <String>['Market'],
            corrections: const <String>['Use ẹ káàsán'],
            vocabularyUsed: const <String, int>{'ọjà': 2},
          ),
        ],
      ).toJsonString(),
    });
    await tester.pumpWidget(_host(const ConversationAnalyticsScreen()));
    await tester.pumpAndSettle();
    expect(find.byKey(ConversationAnalyticsScreen.storyKey), findsOneWidget);
    expect(find.text('Market'), findsOneWidget);
    expect(find.text('ọjà'), findsOneWidget);
    expect(find.text('Use ẹ káàsán'), findsOneWidget);
  });

  testWidgets('speak coaches show two named entry points', (tester) async {
    await tester.pumpWidget(_host(const SpeakEngineLabScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Code-Switch Coach'), findsOneWidget);
    expect(find.text('Respect Coach'), findsOneWidget);
    expect(find.text('Speak engine · API lab'), findsNothing);
  });

  testWidgets('a failed coach call shows retry', (tester) async {
    await tester.pumpWidget(
      _host(
        SpeakEngineLabScreen(
          startCodeSwitch: () async => throw StateError('down'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start Code-Switch Coach'));
    await tester.pumpAndSettle();
    expect(find.byKey(SpeakEngineLabScreen.errorKey), findsOneWidget);
    expect(find.text('Try again'), findsWidgets);
  });

  testWidgets('a failed alternate ending shows Retry', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    tester.view.physicalSize = const Size(428, 926);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      _host(
        TutorStoryModeScreen(
          generateStoryOverride: () async => <String, dynamic>{
            'title': 'Market morning',
            'story': 'Adaeze walked to the market.',
            'translation': 'Adaeze walked to the market.',
            'vocabulary': <Object>[],
            'comprehension': <Object>[],
          },
          alternateEndingOverride: () async => throw StateError('down'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'market');
    await tester.ensureVisible(find.text('Generate Story'));
    await tester.tap(find.text('Generate Story'));
    await tester.pumpAndSettle();
    expect(find.text('Market morning'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Alternate ending'),
      80,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.widgetWithText(PoliePrimaryButton, 'Alternate ending'));
    await tester.pumpAndSettle();
    expect(find.byKey(TutorStoryModeScreen.alternateErrorKey), findsOneWidget);
    expect(find.byKey(TutorStoryModeScreen.alternateRetryKey), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });
}
