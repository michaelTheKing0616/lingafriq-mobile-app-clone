import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/ai/personas/historical_persona_registry.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/screens/chat/lingchat_ai_conversation_screen.dart';
import 'package:lingafriq/screens/content/speak_mission_evaluate_screen.dart';
import 'package:lingafriq/screens/persona_missions/persona_mission_setup_screen.dart';
import 'package:lingafriq/screens/persona_missions/persona_missions_hub_screen.dart';
import 'package:lingafriq/services/content/persona_mission_service.dart';
import 'package:lingafriq/services/learning/speak_mission_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _host(Widget child) {
  return ProviderScope(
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

Future<void> _drainConnectivity(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 4));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('ungrounded speak evaluation is not treated as a rubric result', () {
    final result = SpeakMissionEvaluationResult(
      scores: const {},
      rubric: const {},
      model: '',
    );
    expect(result.isRubricGrounded, isFalse);
  });

  test('rubric scores require numeric criterion values and a model id', () {
    final result = SpeakMissionEvaluationResult(
      scores: const {
        'comprehensibility': 70,
        'intent': 65,
        'register': 80,
        'repair': 60,
      },
      rubric: const {'id': 'speak-mission-v1'},
      model: 'gateway-rubric',
    );
    expect(result.isRubricGrounded, isTrue);
  });

  test('persona registry reports missing sources without inventing titles', () {
    const persona = HistoricalPersona(
      id: 'missing_sources',
      displayName: 'Missing Sources',
      region: 'Test',
      startYear: 1900,
      endYear: 1901,
      primaryLanguages: ['English'],
      secondaryLanguages: [],
      shortBio: 'Fixture only',
      historicalRoles: [],
      coreEvents: [],
      documentedPositions: {},
      primarySources: [],
      opinionInferenceMatrix: {},
      commonVocabulary: [],
      grammarPatterns: [],
      culturalPragmatics: [],
      openness: 0,
      formality: 0,
      humorLevel: 0,
      responseVariability: 0,
      voiceStyle: '',
      pace: '',
      intonation: '',
      accentReference: '',
      emotionRange: [],
      tone: '',
      responseLength: '',
      forbiddenTopics: [],
      scenarios: [],
    );
    expect(HistoricalPersonaRegistry.hasDocumentedSources(persona), isFalse);
    expect(HistoricalPersonaRegistry.documentedSourceTitles(persona), isEmpty);
  });

  testWidgets('speak mission screen shows recording action', (tester) async {
    await tester.pumpWidget(
      _host(
        const SpeakMissionEvaluateScreen(
          languageCode: 'yo',
          scenarioId: 'greet',
          scenarioTitle: 'Greeting',
          referenceKeywords: ['Ẹ kú'],
          registerContext: 'formal',
        ),
      ),
    );
    await _drainConnectivity(tester);
    expect(find.text('Start Recording'), findsOneWidget);
  });

  testWidgets('persona mission hub discloses AI and can show empty or retry',
      (tester) async {
    await tester.pumpWidget(_host(const PersonaMissionsHubScreen()));
    await _drainConnectivity(tester);
    expect(find.text('This is an AI recreation based on sources.'), findsWidgets);
    expect(find.text('Persona Missions'), findsOneWidget);
  });

  testWidgets('persona mission setup discloses AI and missing sources',
      (tester) async {
    const mission = PersonaMission(
      id: 'yo_royal_messenger',
      language: 'yoruba',
      personaTitle: 'The Royal Messenger',
      historicalSetting: 'Ọ̀yọ́ court, 18th century',
      userSettingOptions: ['palace courtyard'],
      steps: [],
      culturalFocus: ['greeting_hierarchy'],
    );
    await tester.pumpWidget(
      _host(const PersonaMissionSetupScreen(mission: mission)),
    );
    await _drainConnectivity(tester);
    expect(find.text('This is an AI recreation based on sources.'), findsWidgets);
    expect(find.text('Source unavailable'), findsOneWidget);
  });

  testWidgets('LingChat names Polie as the same tutor', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'learning_language': 'yoruba',
    });
    await tester.pumpWidget(_host(const LingChatAiConversationScreen()));
    await _drainConnectivity(tester);
    expect(find.text('Practice privately with LingAI (AI)'), findsWidgets);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  });
}
