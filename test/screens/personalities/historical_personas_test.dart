// Historical Personas: gallery, profile, lesson card, hints and starters.
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/providers/dio_provider.dart';
import 'package:lingafriq/screens/personalities/persona_gallery_data.dart';
import 'package:lingafriq/screens/personalities/personality_chat_screen.dart';
import 'package:lingafriq/screens/personalities/personality_profile_screen.dart';
import 'package:lingafriq/screens/personalities/personality_selection_screen.dart';
import 'package:lingafriq/services/ai/historical_personality_service.dart';

const _viewport = Size(390, 844);

HistoricalPersonality _p({
  String language = 'English/Xhosa',
  String? birth = '1918',
  String? death = '2013',
  Map<String, dynamic> context = const {},
  List<String> achievements = const ['Ending apartheid', 'Nobel Peace Prize 1993'],
}) =>
    HistoricalPersonality(
      id: 'mandela_nelson',
      name: 'Nelson Mandela',
      birthDate: birth,
      deathDate: death,
      country: 'South Africa',
      language: language,
      biography:
          'Anti-apartheid leader and first black President of South Africa. He spent 27 years in prison.',
      achievements: achievements,
      traits: const [],
      speechPatterns: const {},
      knowledgeTopics: const [],
      culturalContext: context,
    );

Widget _app(Widget home) => ProviderScope(
      overrides: [
        client.overrideWithValue(Dio(BaseOptions(baseUrl: 'http://127.0.0.1/'))),
      ],
      child: ScreenUtilInit(
        designSize: _viewport,
        builder: (_, __) => MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: home,
        ),
      ),
    );

void _phone(WidgetTester tester) {
  tester.view.physicalSize = _viewport;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  group('persona display helpers', () {
    test('era comes from backend cultural_context, else life dates', () {
      expect(personaEraLabel(_p(context: {'era': '20th\u201321st century'})),
          '20th\u201321st century');
      expect(personaEraLabel(_p()), '20th century \u2013 21st century');
      expect(personaEraLabel(_p(birth: '1583', death: '1663')), '16th century – 17th century');
      expect(personaEraLabel(_p(birth: null, death: null)), '');
    });

    test('practice language prefers an African language with phrases', () {
      expect(personaPhraseLanguage('English/Xhosa'), 'xhosa');
      expect(personaPhraseLanguage('Kimbundu/Portuguese'), isNull);
      expect(personaPhraseLanguage('English/Xhosa', learnerLanguage: 'xhosa'),
          'xhosa');
      expect(personaScenicLanguage(_p(language: 'French')), 'yoruba');
    });

    test('lesson is a documented achievement summary', () {
      expect(personaLesson(_p()), 'Ending apartheid');
      expect(personaLesson(_p(achievements: const [])),
          'Anti-apartheid leader and first black President of South Africa.');
    });

    test('hints use curated phrases, never attributed quotes', () {
      final steps = personaHintSteps(_p());
      expect(steps.first, 'Xhosa: "Molo" means "Hello".');
      expect(steps.join(' '), isNot(contains('said')));
      expect(personaHintSteps(_p(language: 'French')).length, 3);
    });

    test('initials use first and last name', () {
      expect(personaInitials('Nelson Mandela'), 'NM');
      expect(personaInitials('Queen Nzinga'), 'QN');
      expect(personaInitials('Mansa Musa'), 'MM');
    });
  });

  testWidgets('gallery card shows scenic portrait, era and short bio',
      (tester) async {
    _phone(tester);
    await tester.pumpWidget(_app(Scaffold(
      body: SizedBox(
        width: 180,
        height: 280,
        child: PersonaGalleryCard(personality: _p(), onTap: () {}),
      ),
    )));
    await tester.pump();
    expect(find.text('Nelson Mandela'), findsOneWidget);
    expect(find.textContaining('20th century'), findsOneWidget);
    expect(find.text('NM'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
    expect(find.textContaining('Anti-apartheid leader'), findsOneWidget);
  });

  testWidgets('profile shows lesson card labelled as not a quotation',
      (tester) async {
    _phone(tester);
    await tester.pumpWidget(_app(PersonalityProfileScreen(personality: _p())));
    await tester.pump();
    expect(find.text('Lesson from history'), findsOneWidget);
    expect(find.text('Ending apartheid'), findsOneWidget);
    expect(find.textContaining('Not a quotation'), findsOneWidget);
    expect(find.text('Start conversation'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Molo'), 200);
    expect(find.text('Practise in Xhosa'), findsOneWidget);
    expect(find.text('Molo'), findsOneWidget);
  });

  testWidgets('chat offers starters and LingAI-style hints, keeps disclosure',
      (tester) async {
    _phone(tester);
    await tester.pumpWidget(_app(PersonalityChatScreen(personality: _p())));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('This is an AI recreation based on sources.'),
        findsOneWidget);
    expect(find.text('Try asking'), findsOneWidget);
    expect(find.byIcon(Icons.chat_bubble_outline_rounded), findsWidgets);
    expect(find.text('Hint'), findsOneWidget);
    await tester.ensureVisible(find.text('Hint'));
    await tester.tap(find.text('Hint'));
    await tester.pump();
    expect(find.text('Xhosa: "Molo" means "Hello".'), findsOneWidget);
    expect(find.text('Conversation complete'), findsNothing);
    expect(kPersonaCompletionExchanges, 3);
  });

  testWidgets('selection screen renders the gallery and handles load failure',
      (tester) async {
    _phone(tester);
    await tester.pumpWidget(_app(const PersonalitySelectionScreen()));
    await tester.pump();
    expect(find.text('Historical Personas'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Could not load personas'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });
}
