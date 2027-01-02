import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/models/conversation_analytics_model.dart';
import 'package:lingafriq/models/progress_metrics_model.dart';
import 'package:lingafriq/screens/ai_chat/conversation_analytics_screen.dart';
import 'package:lingafriq/screens/ai_chat/weekly_suggestion.dart';
import 'package:lingafriq/screens/progress/progress_coach_section.dart';
import 'package:lingafriq/screens/progress/progress_dashboard_data.dart';
import 'package:lingafriq/screens/progress/progress_dashboard_screen.dart';
import 'package:lingafriq/screens/tabs_view/home/home_tab_material3.dart'
    show ageTierStatusProvider;
import 'package:lingafriq/services/conversation_analytics_scope.dart';
import 'package:lingafriq/services/conversation_analytics_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../onboarding_v2/kit.dart';

Finder _key(String k) => find.byKey(Key(k));

final _now = DateTime.now();
final _monday = DateTime(_now.year, _now.month, _now.day - (_now.weekday - 1));

ConversationSession _chat(
  String id,
  int daysFromMonday, {
  int messages = 6,
  int words = 48,
  List<String> corrections = const [],
  List<String> topics = const [],
}) => ConversationSession(
  sessionId: id,
  language: 'Yoruba',
  startTime: DateTime(
    _monday.year,
    _monday.month,
    _monday.day + daysFromMonday,
  ),
  messageCount: messages,
  wordCount: words,
  corrections: corrections,
  topics: topics,
);

void _store(List<ConversationSession> sessions) =>
    SharedPreferences.setMockInitialValues({
      if (sessions.isNotEmpty)
        ConversationAnalyticsScope.keyFor('7', 'Yoruba'): ConversationAnalytics(
          language: 'Yoruba',
          sessions: sessions,
          lastActivity: sessions.first.startTime,
        ).toJsonString(),
    });

final _week = [
  _chat('b', -2, corrections: ['Mo wà ní ilé.']),
  _chat('a', -4, corrections: ['Mo wà ní ilé.', 'Ẹ kú àárọ̀.']),
];

Future<void> _show(
  WidgetTester t,
  Widget home, {
  double scale = 1,
  bool dark = false,
  String locale = 'en',
  Size size = phone,
}) => pumpJourney(
  t,
  ScreenUtilInit(designSize: phone, builder: (_, _) => home),
  scale: scale,
  dark: dark,
  locale: locale,
  size: size,
  reduced: true,
  overrides: [
    conversationOwnerProvider.overrideWithValue('7'),
    progressSnapshotProvider.overrideWith(
      (ref) async => ProgressSnapshot(
        metrics: ProgressMetrics(
          wordsLearned: 0,
          listeningHours: 0,
          speakingHours: 0,
          readingWords: 0,
          writtenWords: 0,
          knownWords: 0,
          timeSpentMinutes: 0,
          lastUpdated: _now,
        ),
        history: const [],
        today: _now,
      ),
    ),
    progressOnlineProvider.overrideWith((ref) async => true),
    ageTierStatusProvider.overrideWith((ref) async => null),
  ],
);

const _coach = ConversationAnalyticsScreen(language: 'Yoruba');

List<String> _texts(WidgetTester t, String k) => [
  for (final w in t.widgetList<Text>(
    find.descendant(of: _key(k), matching: find.byType(Text)),
  ))
    w.data ?? '',
];

void main() {
  setUpAll(
    () => loadJourneyFonts('test/screens/ai_chat/weekly_suggestion_test.dart'),
  );

  group('weekly suggestion', () {
    final wednesday = _monday.add(const Duration(days: 2, hours: 9));
    SuggestionKind? kind(List<ConversationSession> s, [DateTime? at]) =>
        weeklySuggestion(s, at ?? wednesday)?.kind;

    test('picks one kind in order of need', () {
      expect(
        kind([
          _chat('a', -1, words: 6, corrections: ['Bẹ́ẹ̀ ni.']),
        ]),
        SuggestionKind.reuseFix,
      );
      expect(kind([_chat('a', -1, words: 12)]), SuggestionKind.longerReplies);
      expect(
        kind([_chat('a', -1, messages: 3), _chat('b', -2, messages: 3)]),
        SuggestionKind.longerChats,
      );
      expect(
        weeklySuggestion([
          _chat('a', -1, topics: ['greeting']),
        ], wednesday),
        const WeeklySuggestion(SuggestionKind.newTopic, detail: 'family'),
      );
      expect(kind([_chat('a', -1)]), SuggestionKind.askBack);
    });

    test('refreshes on Monday', () {
      final chats = [
        _chat('a', -3, corrections: ['Bẹ́ẹ̀ ni.']),
        _chat('b', 1, words: 12),
      ];
      expect(kind(chats), SuggestionKind.reuseFix);
      expect(
        kind(chats, DateTime(_monday.year, _monday.month, _monday.day + 7)),
        SuggestionKind.longerReplies,
      );
    });

    test('a first-week suggestion holds for the rest of the week', () {
      final first = _chat('a', 0, words: 12);
      final later = _chat('b', 1, corrections: ['Bẹ́ẹ̀ ni.']);
      expect(kind([later, first]), SuggestionKind.longerReplies);
    });

    test('visits without messages do not count', () {
      expect(kind([_chat('a', -1, messages: 0, words: 0)]), isNull);
    });
  });

  test('saving the same chat again replaces it', () async {
    _store([]);
    final c = ProviderContainer(
      overrides: [conversationOwnerProvider.overrideWithValue('7')],
    );
    addTearDown(c.dispose);
    final service = c.read(conversationAnalyticsServiceProvider);
    await Future.wait([
      service.recordSession(_chat('a', 0, messages: 1), sync: false),
      service.recordSession(_chat('a', 0, messages: 2), sync: false),
      service.recordSession(_chat('b', 0, messages: 3), sync: false),
    ]);
    final stored = await service.readStored('Yoruba');
    expect(stored!.sessions.length, 2);
    expect(stored.totalMessages, 5);
  });

  testWidgets('the Me entry opens Progress', (t) async {
    _store([]);
    await _show(t, const Scaffold(body: ProgressEntry()));
    await tapOn(t, _key('me-progress'));
    expect(find.byType(ProgressDashboardScreen), findsOneWidget);
  });

  testWidgets('insights show exactly one suggestion from last week', (t) async {
    _store(_week);
    await _show(t, _coach);
    expect(_key('coach-suggestion'), findsOneWidget);
    expect(_key('coach-suggestion-empty'), findsNothing);
    expect(_texts(t, 'coach-suggestion').join(' '), contains('Mo wà ní ilé.'));
  });

  testWidgets('new chats this week keep the same suggestion', (t) async {
    _store(_week);
    await _show(t, _coach);
    final before = _texts(t, 'coach-suggestion');
    expect(before, isNotEmpty);
    _store([
      _chat('c', 0, corrections: ['Ó dára.', 'Ó dára.', 'Ó dára.']),
      ..._week,
    ]);
    await _show(t, _coach);
    expect(_texts(t, 'coach-suggestion'), before);
  });

  testWidgets('a first week still gets one suggestion', (t) async {
    _store([_chat('a', 0, words: 12)]);
    await _show(t, _coach);
    expect(_key('coach-suggestion'), findsOneWidget);
    expect(_texts(t, 'coach-suggestion').join(' '), contains('longer'));
  });

  for (final (name, sessions) in [
    ('too few messages', [_chat('a', -2, messages: 2, words: 6)]),
    ('only old chats', [_chat('a', -30)]),
  ]) {
    testWidgets('$name gives an honest empty state', (t) async {
      _store(sessions);
      await _show(t, _coach);
      expect(_key('coach-suggestion'), findsNothing);
      expect(_key('coach-suggestion-empty'), findsOneWidget);
    });
  }

  testWidgets('Progress shows the same metrics as coach insights', (t) async {
    _store(_week);
    await _show(t, _coach, size: const Size(390, 2400));
    final metrics = _texts(t, 'coach-metrics');
    final tip = _texts(t, 'coach-suggestion');
    expect(metrics, containsAll(['2 sessions', '12 messages', '96 words']));

    await _show(
      t,
      const ProgressDashboardScreen(),
      size: const Size(390, 2400),
    );
    expect(_texts(t, 'coach-metrics'), metrics);
    expect(_texts(t, 'coach-suggestion').take(tip.length), tip);
    await tapOn(t, _key('progress-coach-open'));
    final opened = t.widget<ConversationAnalyticsScreen>(
      find.byType(ConversationAnalyticsScreen),
    );
    expect(opened.language, 'Yoruba');
    expect(_texts(t, 'coach-metrics'), metrics);
  });

  testWidgets('Progress says when no chats are saved', (t) async {
    _store([]);
    await _show(
      t,
      const ProgressDashboardScreen(),
      size: const Size(390, 2400),
    );
    expect(_key('progress-coach-empty'), findsOneWidget);
    expect(_key('coach-metrics'), findsNothing);
  });

  testWidgets('Progress offers a retry when chats cannot be read', (t) async {
    SharedPreferences.setMockInitialValues({
      ConversationAnalyticsScope.keyFor('7', 'Yoruba'): '{broken',
    });
    await _show(
      t,
      const ProgressDashboardScreen(),
      size: const Size(390, 2400),
    );
    expect(_key('progress-coach-error'), findsOneWidget);
    _store(_week);
    await tapOn(t, _key('progress-coach-retry'));
    expect(_key('coach-metrics'), findsOneWidget);
  });

  testWidgets('both screens hold at 200% text in Arabic', (t) async {
    _store(_week);
    await _show(t, _coach, scale: 2, locale: 'ar');
    expect(t.takeException(), isNull);
    await _show(
      t,
      const ProgressDashboardScreen(),
      scale: 2,
      locale: 'ar',
      size: const Size(390, 4000),
    );
    expect(_key('coach-metrics'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  for (final dark in [false, true]) {
    final name = dark ? 'dark' : 'light';
    testWidgets('progress coach golden $name', (t) async {
      _store(_week);
      await _show(
        t,
        const Scaffold(
          body: SingleChildScrollView(
            padding: EdgeInsets.all(16),
            child: ProgressCoachSection(),
          ),
        ),
        dark: dark,
      );
      await golden(t, 'progress_coach_$name');
    });
  }

  for (final (name, dark, scale) in [
    ('light', false, 1.0),
    ('dark', true, 1.0),
    ('large', false, 2.0),
  ]) {
    testWidgets('coach suggestion golden $name', (t) async {
      _store(_week);
      await _show(t, _coach, dark: dark, scale: scale);
      await golden(t, 'coach_suggestion_$name');
    });
  }
}
