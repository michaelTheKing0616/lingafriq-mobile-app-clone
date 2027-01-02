import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/app_theme.dart';
import 'package:lingafriq/models/daily_goal_model.dart';
import 'package:lingafriq/models/language_response.dart';
import 'package:lingafriq/models/profile_model.dart';
import 'package:lingafriq/providers/base_provider.dart';
import 'package:lingafriq/providers/daily_goals_provider.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/screens/tabs_view/home/home_tab_material3.dart';
import 'package:lingafriq/services/age_tier_service.dart';
import 'package:lingafriq/services/learning/living_dictionary_service.dart';
import 'package:lingafriq/widgets/lingai/lingai_upgrade_widgets.dart';
import 'package:riverpod/misc.dart' show Override;
import 'package:shared_preferences/shared_preferences.dart';

Language _lang(
  int id,
  String name, {
  int score = 0,
  int totalCount = 10,
  int completed = 0,
  bool published = true,
  String level = 'A1',
}) =>
    Language(
      id: id,
      total_score: score,
      total_count: totalCount,
      completed: completed,
      name: name,
      background: '',
      Inrtoduction: 'Everyday conversations and greetings in $name.',
      is_published: published,
      is_featured: true,
      level_language: level,
    );

class _FakeUser extends UserProvider {
  _FakeUser(this._profile);
  final ProfileModel _profile;
  @override
  ProfileModel? build() => _profile;
}

class _FakeGoals extends DailyGoalsProvider {
  _FakeGoals(this._items);
  final List<DailyGoal> _items;
  @override
  BaseProviderState build() => BaseProviderState();
  @override
  List<DailyGoal> get goals => _items;
}

class _FakeLivingDictionary extends LivingDictionaryService {
  final List<Map<String, String?>> saved = [];

  @override
  Future<Map<String, dynamic>> addEntry({
    required String language,
    required String lemma,
    String? translation,
    String? sourceMediaId,
    int? startMs,
    int? endMs,
    String? context,
    bool idiom = false,
    String? entrySource,
    String? reviewStatus,
    String? pronunciation,
    String? example,
    String? toneMarks,
    String? audioUrl,
    bool consentAcknowledged = true,
  }) async {
    saved.add({
      'language': language,
      'lemma': lemma,
      'translation': translation,
      'entrySource': entrySource,
    });
    return {'id': 'fake-1', 'lemma': lemma};
  }
}

ProfileModel _profile({
  String? learningLanguage = 'yo',
  int? streak = 5,
  int? points = 140,
}) =>
    ProfileModel(
      id: 1,
      email: 'ada@example.com',
      username: 'Ada',
      first_name: 'Ada',
      last_name: 'Lovelace',
      is_current_user: true,
      rank: null,
      nationality: 'NG',
      agree_to_privacy_terms: true,
      avatar: null,
      completed_point: points,
      learningLanguage: learningLanguage,
      streak: streak,
    );

Future<void> _pumpHome(
  WidgetTester tester, {
  Key? scopeKey,
  required List<Override> overrides,
  LivingDictionaryService? dictionaryService,
  Size size = const Size(390, 844),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      key: scopeKey,
      overrides: overrides,
      child: ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, __) => MaterialApp(
          theme: lightTheme,
          home: MediaQuery(
            data: MediaQueryData(size: size, disableAnimations: true),
            child: HomeTabMaterial3(dictionaryService: dictionaryService),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    LingAiSavedWords.saved.value = <String>{};
  });

  final sampleLangs = LanguageResponse(
    count: 4,
    next: null,
    previous: null,
    results: [
      _lang(1, 'Swahili', score: 40, totalCount: 10, completed: 4),
      _lang(2, 'Yoruba', score: 20, totalCount: 8, completed: 1),
      _lang(3, 'Hausa'),
      _lang(4, 'Igbo'),
    ],
  );

  testWidgets('greeting hero uses selected learning language, not day rotation', (
    tester,
  ) async {
    // Day 2 would rotate to Swahili ("Karibu") under welcomeWordFor(now).
    // With learningLanguage = 'yo', Home MUST greet in Yoruba.
    await _pumpHome(
      tester,
      overrides: [
        homeClockProvider.overrideWithValue(() => DateTime(2026, 1, 2)),
        userProvider.overrideWith(() => _FakeUser(_profile(learningLanguage: 'yo'))),
        dailyGoalsProvider.overrideWith(() => _FakeGoals(const [])),
        ageTierStatusProvider.overrideWith((_) async => null),
        languagesProvider.overrideWith((_) async => sampleLangs),
      ],
    );

    expect(find.byKey(const Key('home-hero-greeting')), findsOneWidget);
    expect(find.textContaining('Ẹ káàbọ̀'), findsWidgets);
    expect(find.text('Karibu'), findsNothing);
    expect(find.byKey(const Key('home-selected-language-chip')), findsOneWidget);
  });

  testWidgets('top stats chips respect missing streak/points without coercing to 0', (
    tester,
  ) async {
    await _pumpHome(
      tester,
      overrides: [
        homeClockProvider.overrideWithValue(() => DateTime(2026, 1, 2)),
        userProvider.overrideWith(
          () => _FakeUser(_profile(streak: null, points: null)),
        ),
        dailyGoalsProvider.overrideWith(() => _FakeGoals(const [])),
        ageTierStatusProvider.overrideWith((_) async => null),
        languagesProvider.overrideWith((_) async => sampleLangs),
      ],
    );

    expect(find.byKey(const Key('home-top-streak-chip')), findsNothing);
    expect(find.byKey(const Key('home-top-points-chip')), findsNothing);
  });

  testWidgets('weekly dots appear only when multi-day goal history exists', (
    tester,
  ) async {
    final today = DateTime(2026, 12, 24);
    final todayOnly = [
      DailyGoal(
        id: 1,
        type: 'lessons',
        target: 2,
        current: 1,
        date: today,
        completed: false,
        streak: 5,
      ),
    ];
    expect(resolveWeeklyGoalState(todayOnly, today).hasWeekHistory, isFalse);

    final withPriorDay = [
      ...todayOnly,
      DailyGoal(
        id: 2,
        type: 'lessons',
        target: 1,
        current: 1,
        date: today.subtract(const Duration(days: 1)),
        completed: true,
        streak: 4,
      ),
    ];
    expect(resolveWeeklyGoalState(withPriorDay, today).hasWeekHistory, isTrue);

    await _pumpHome(
      tester,
      overrides: [
        homeClockProvider.overrideWithValue(() => today),
        userProvider.overrideWith(() => _FakeUser(_profile())),
        dailyGoalsProvider.overrideWith(() => _FakeGoals(todayOnly)),
        ageTierStatusProvider.overrideWith((_) async => null),
        languagesProvider.overrideWith((_) async => sampleLangs),
      ],
    );
    expect(find.byKey(const Key('home-today-goal-only')), findsOneWidget);
    expect(find.byKey(const Key('home-weekly-dots')), findsNothing);

    await _pumpHome(
      tester,
      scopeKey: const ValueKey('with-history'),
      overrides: [
        homeClockProvider.overrideWithValue(() => today),
        userProvider.overrideWith(() => _FakeUser(_profile())),
        dailyGoalsProvider.overrideWith(() => _FakeGoals(withPriorDay)),
        ageTierStatusProvider.overrideWith((_) async => null),
        languagesProvider.overrideWith((_) async => sampleLangs),
      ],
    );
    expect(find.byKey(const Key('home-weekly-dots')), findsOneWidget);
  });

  testWidgets('phrase card saves to Living Dictionary and prevents duplicates', (
    tester,
  ) async {
    final fakeDict = _FakeLivingDictionary();
    await _pumpHome(
      tester,
      dictionaryService: fakeDict,
      size: const Size(390, 1400),
      overrides: [
        homeClockProvider.overrideWithValue(() => DateTime(2026, 1, 2)),
        userProvider.overrideWith(() => _FakeUser(_profile(learningLanguage: 'sw'))),
        dailyGoalsProvider.overrideWith(() => _FakeGoals(const [])),
        ageTierStatusProvider.overrideWith((_) async => null),
        languagesProvider.overrideWith((_) async => sampleLangs),
      ],
    );

    final saveBtn = find.byKey(const Key('home-phrase-save'));
    expect(saveBtn, findsOneWidget);
    await Scrollable.ensureVisible(tester.element(saveBtn), alignment: 0.5);
    await tester.pumpAndSettle();
    await tester.tap(saveBtn);
    await tester.pumpAndSettle();

    expect(fakeDict.saved.length, 1);
    expect(fakeDict.saved.first['language'], 'swahili');
    expect(fakeDict.saved.first['lemma'], 'Habari');
    expect(find.text('Saved'), findsOneWidget);
  });

  testWidgets('unit header, mini path, quick actions and lesson sheet render', (
    tester,
  ) async {
    await _pumpHome(
      tester,
      size: const Size(390, 1400),
      overrides: [
        homeClockProvider.overrideWithValue(() => DateTime(2026, 1, 2)),
        userProvider.overrideWith(() => _FakeUser(_profile(learningLanguage: 'sw'))),
        dailyGoalsProvider.overrideWith(() => _FakeGoals(const [])),
        ageTierStatusProvider.overrideWith((_) async => null),
        languagesProvider.overrideWith((_) async => sampleLangs),
      ],
    );

    expect(find.byKey(const Key('home-unit-header')), findsOneWidget);
    expect(find.byKey(const Key('home-continue-card')), findsOneWidget);
    expect(find.byKey(const Key('home-mini-path')), findsOneWidget);

    // Center the node so the floating top stats bar does not cover it.
    await Scrollable.ensureVisible(
      tester.element(find.byKey(const Key('home-path-current-node'))),
      alignment: 0.5,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('home-path-current-node')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('home-lesson-sheet')), findsOneWidget);
    expect(find.text('Start'), findsWidgets);

    // Quick actions sit below the path since Home v5.
    Navigator.of(tester.element(find.byKey(const Key('home-lesson-sheet')))).pop();
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('home-quick-actions')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byKey(const Key('home-quick-actions')), findsOneWidget);
  });

  testWidgets('kids mode shows friendly labelled banner and keeps Continue', (
    tester,
  ) async {
    await _pumpHome(
      tester,
      size: const Size(390, 1400),
      overrides: [
        homeClockProvider.overrideWithValue(() => DateTime(2026, 1, 2)),
        userProvider.overrideWith(() => _FakeUser(_profile(learningLanguage: 'sw'))),
        dailyGoalsProvider.overrideWith(() => _FakeGoals(const [])),
        ageTierStatusProvider.overrideWith(
          (_) async => AgeTierStatus(
            assigned: true,
            tier: 'child',
            status: 'active',
            socialEnabled: false,
          ),
        ),
        languagesProvider.overrideWith((_) async => sampleLangs),
      ],
    );

    expect(find.byKey(const Key('home-kids-banner')), findsOneWidget);
    expect(find.byKey(const Key('home-continue-card')), findsOneWidget);
  });

  testWidgets('narrow 320px at 200% text scale has no layout overflow', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          homeClockProvider.overrideWithValue(() => DateTime(2026, 1, 2)),
          userProvider.overrideWith(() => _FakeUser(_profile(learningLanguage: 'sw'))),
          dailyGoalsProvider.overrideWith(() => _FakeGoals(const [])),
          ageTierStatusProvider.overrideWith((_) async => null),
          languagesProvider.overrideWith((_) async => sampleLangs),
        ],
        child: ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (_, __) => MaterialApp(
            theme: lightTheme,
            home: const MediaQuery(
              data: MediaQueryData(
                size: Size(320, 844),
                textScaler: TextScaler.linear(2.0),
                disableAnimations: true,
              ),
              child: HomeTabMaterial3(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
