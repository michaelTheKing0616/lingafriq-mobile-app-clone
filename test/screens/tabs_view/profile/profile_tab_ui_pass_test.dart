import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/models/achievement_model.dart';
import 'package:lingafriq/models/language_response.dart';
import 'package:lingafriq/models/profile_model.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/screens/progress/progress_dashboard_data.dart';
import 'package:lingafriq/screens/tabs_view/home/home_tab_material3.dart';
import 'package:lingafriq/screens/tabs_view/profile/profile_tab.dart';
import 'package:riverpod/misc.dart' show Override;

import '../../../compliance/golden_kit.dart';

ProfileModel _ada({int streak = 12, int xp = 1840}) => ProfileModel(
  id: 1,
  email: 'ada@example.com',
  username: 'adaobi',
  first_name: 'Adaobi',
  last_name: 'Okafor',
  is_current_user: true,
  rank: 37,
  nationality: 'NG',
  agree_to_privacy_terms: true,
  avatar: null,
  completed_point: xp,
  global_id: 'adaobi',
  level: 'A2',
  learningLanguage: 'yo',
  streak: streak,
);

ProfileModel? _profile = _ada();

class _User extends UserProvider {
  @override
  ProfileModel? build() => _profile;
}

class _Pending extends UserProvider {
  @override
  ProfileModel? build() => null;
  @override
  Future<void> refreshUser() => Completer<void>().future;
}

class _Failing extends UserProvider {
  static int calls = 0;
  @override
  ProfileModel? build() => null;
  @override
  Future<void> refreshUser() async {
    calls++;
    throw Exception('offline');
  }
}

Achievement _badge(String id, String name, AchievementType t, bool on) =>
    Achievement(
      id: id,
      name: name,
      description: '',
      type: t,
      rarity: AchievementRarity.common,
      icon: '',
      xpReward: 10,
      isUnlocked: on,
    );

Language _lang(int id, String name, int score, String level) => Language(
  id: id,
  total_score: score,
  total_count: 10,
  completed: 0,
  name: name,
  background: '',
  Inrtoduction: '',
  is_published: true,
  is_featured: false,
  level_language: level,
);

final shared = <String>[];

List<Override> _overrides({UserProvider Function()? user}) => [
  userProvider.overrideWith(user ?? _User.new),
  ageTierStatusProvider.overrideWith((ref) async => null),
  profileOnlineProvider.overrideWith((ref) async => true),
  profileWalletProvider.overrideWithValue((120, 45, 3)),
  profileWeekProvider.overrideWithValue([10, 0, 25, 12, 0, 30, 18]),
  progressClockProvider.overrideWithValue(() => DateTime(2026, 10, 29, 18)),
  profileLanguagesProvider.overrideWith(
    (ref) async => [_lang(1, 'Yoruba', 42, 'A2')],
  ),
  profileBadgesProvider.overrideWithValue([
    _badge('a', 'Week Warrior', AchievementType.streak, true),
    _badge('b', 'First Steps', AchievementType.milestone, true),
    _badge('c', 'Monthly Master', AchievementType.streak, false),
  ]),
  profileShareProvider.overrideWithValue(shared.add),
];

const _ar200 = GoldenVariant(
  'ar_200',
  Size(320, 568),
  locale: Locale('ar'),
  scale: 2,
);

Future<void> _pump(
  WidgetTester t,
  GoldenVariant v,
  List<Override> o, {
  bool settle = true,
}) async {
  t.view.devicePixelRatio = 1;
  await pumpVariant(t, v, const ProfileTab(), overrides: o);
  if (settle) {
    await t.pumpAndSettle();
  } else {
    await t.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  setUpAll(
    () => loadComplianceFonts(
      'test/screens/tabs_view/profile/profile_tab_ui_pass_test.dart',
    ),
  );
  setUp(() {
    _profile = _ada();
    shared.clear();
    _Failing.calls = 0;
  });

  testWidgets('profile shows badges, week strip, and share from local data', (
    t,
  ) async {
    await _pump(t, goldenVariants.first, _overrides());
    expect(find.text('12 days'), findsOneWidget);
    expect(find.text('1840 XP'), findsOneWidget);
    expect(find.byKey(const Key('profile-week')), findsOneWidget);

    await t.scrollUntilVisible(find.byKey(const Key('profile-badges')), 100);
    expect(find.byKey(const Key('profile-badges')), findsOneWidget);
    expect(find.text('Week Warrior'), findsOneWidget);
    expect(find.text('First Steps'), findsOneWidget);
    expect(find.text('2 of 3 unlocked'), findsOneWidget);

    final share = find.byKey(const Key('profile-share-button'));
    await t.ensureVisible(share);
    await t.pumpAndSettle();
    await t.tap(share);
    expect(shared, [
      "I'm learning Yorùbá on LingAfriq: 12-day streak and 1840 XP!",
    ]);
  });

  testWidgets('loading is a matched skeleton, not a bare spinner', (t) async {
    final semantics = t.ensureSemantics();
    await _pump(
      t,
      goldenVariants.first,
      _overrides(user: _Pending.new),
      settle: false,
    );
    expect(find.byKey(const Key('profile-loading')), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.bySemanticsLabel('Loading your profile…'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('error state has a header and Retry', (t) async {
    await _pump(t, goldenVariants.first, _overrides(user: _Failing.new));
    expect(find.byKey(const Key('profile-error')), findsOneWidget);
    expect(find.byKey(const Key('profile-close')), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
    await t.tap(find.text('Retry'));
    await t.pumpAndSettle();
    expect(_Failing.calls, 2);
  });

  testWidgets('Arabic handle stays readable at 200% text scale', (t) async {
    await _pump(t, _ar200, _overrides());
    expectNoLayoutErrors(t);
    expect(
      Directionality.of(t.element(find.byType(ProfileTab))),
      TextDirection.rtl,
    );

    final handleFinder = find.byKey(const Key('profile-handle'));
    expect(handleFinder, findsOneWidget);
    final handle = t.widget<Text>(handleFinder);
    final data = handle.data!;
    expect(data, contains('\u2066@ADAOBI\u2069'));
    expect(data.contains('@ADAOBI'), isTrue);
    expect(data.contains('IBOADA@'), isFalse);

    final box = t.renderObject<RenderBox>(handleFinder);
    expect(box.hasSize, isTrue);
    expect(box.size.width, greaterThan(0));
    expect(box.size.height, greaterThan(0));
    expect(box.size.width, lessThanOrEqualTo(320));

    final paragraph = t.renderObject<RenderParagraph>(handleFinder);
    expect(paragraph.didExceedMaxLines, isFalse);
    expect(paragraph.size.height, greaterThan(20));

    final handleRect = t.getRect(handleFinder);
    expect(handleRect.left, greaterThanOrEqualTo(0));
    expect(handleRect.right, lessThanOrEqualTo(320));
    expect(handleRect.top, greaterThanOrEqualTo(0));
    expect(handleRect.bottom, lessThanOrEqualTo(568));
  });

  testWidgets('missing handle is not painted as username', (t) async {
    _profile = ProfileModel(
      id: 1,
      email: 'ada@example.com',
      username: 'adaobi',
      first_name: 'Adaobi',
      last_name: 'Okafor',
      is_current_user: true,
      rank: 37,
      nationality: 'NG',
      agree_to_privacy_terms: true,
      avatar: null,
      completed_point: 1840,
      global_id: null,
      level: 'A2',
      learningLanguage: 'yo',
      streak: 12,
    );
    await _pump(t, goldenVariants.first, _overrides());
    final handleFinder = find.byKey(const Key('profile-handle'));
    expect(handleFinder, findsOneWidget);
    final handle = t.widget<Text>(handleFinder).data ?? '';
    expect(handle.contains('@ADAOBI'), isFalse);
    expect(handle.contains('ADAOBI'), isFalse);
    expect(find.text('@adaobi'), findsNothing);
    expect(find.text('adaobi'), findsNothing);
    expect(find.text('Learner'), findsNothing);
  });

  testWidgets('missing rank is not labeled Not ranked yet', (t) async {
    _profile = ProfileModel(
      id: 1,
      email: 'ada@example.com',
      username: 'adaobi',
      first_name: 'Adaobi',
      last_name: 'Okafor',
      is_current_user: true,
      rank: null,
      nationality: 'NG',
      agree_to_privacy_terms: true,
      avatar: null,
      completed_point: 1840,
      global_id: 'adaobi',
      level: 'A2',
      learningLanguage: 'yo',
      streak: 12,
    );
    await _pump(t, goldenVariants.first, _overrides());
    expect(find.text('Not ranked yet'), findsNothing);
    expect(find.byKey(const Key('profile-rank')), findsNothing);
    expect(find.text('#0'), findsNothing);
    expect(find.text('Adaobi Okafor'), findsOneWidget);
  });

  testWidgets('missing streak is not labeled Start today', (t) async {
    _profile = ProfileModel(
      id: 1,
      email: 'ada@example.com',
      username: 'adaobi',
      first_name: 'Adaobi',
      last_name: 'Okafor',
      is_current_user: true,
      rank: 37,
      nationality: 'NG',
      agree_to_privacy_terms: true,
      avatar: null,
      completed_point: 1840,
      global_id: 'adaobi',
      level: 'A2',
      learningLanguage: 'yo',
      streak: null,
    );
    await _pump(t, goldenVariants.first, _overrides());
    expect(find.text('Start today'), findsNothing);
    expect(find.text('0 days'), findsNothing);
    expect(find.text('Day streak'), findsNothing);
    expect(find.text('Adaobi Okafor'), findsOneWidget);
  });

  testWidgets('stored 0 streak still shows', (t) async {
    _profile = _ada(streak: 0);
    await _pump(t, goldenVariants.first, _overrides());
    expect(find.text('0 days'), findsOneWidget);
    expect(find.text('Start today'), findsNothing);
  });

  testWidgets('missing XP is not labeled 0 XP', (t) async {
    _profile = ProfileModel(
      id: 1,
      email: 'ada@example.com',
      username: 'adaobi',
      first_name: 'Adaobi',
      last_name: 'Okafor',
      is_current_user: true,
      rank: 37,
      nationality: 'NG',
      agree_to_privacy_terms: true,
      avatar: null,
      completed_point: null,
      global_id: 'adaobi',
      level: 'A2',
      learningLanguage: 'yo',
      streak: 12,
    );
    await _pump(t, goldenVariants.first, _overrides());
    expect(find.text('0 XP'), findsNothing);
    expect(find.text('Total XP'), findsNothing);
    expect(find.text('Adaobi Okafor'), findsOneWidget);
  });

  testWidgets('stored 0 XP still shows', (t) async {
    _profile = _ada(xp: 0);
    await _pump(t, goldenVariants.first, _overrides());
    expect(find.text('0 XP'), findsOneWidget);
  });

  testWidgets('missing level is not labeled Just starting', (t) async {
    _profile = ProfileModel(
      id: 1,
      email: 'ada@example.com',
      username: 'adaobi',
      first_name: 'Adaobi',
      last_name: 'Okafor',
      is_current_user: true,
      rank: 37,
      nationality: 'NG',
      agree_to_privacy_terms: true,
      avatar: null,
      completed_point: 1840,
      global_id: 'adaobi',
      level: null,
      learningLanguage: 'yo',
      streak: 12,
    );
    await _pump(t, goldenVariants.first, _overrides());
    expect(find.text('Just starting'), findsNothing);
    expect(find.text('Level 1'), findsNothing);
    expect(find.text('Adaobi Okafor'), findsOneWidget);
  });

  testWidgets('stored 0 rank still shows', (t) async {
    _profile = ProfileModel(
      id: 1,
      email: 'ada@example.com',
      username: 'adaobi',
      first_name: 'Adaobi',
      last_name: 'Okafor',
      is_current_user: true,
      rank: 0,
      nationality: 'NG',
      agree_to_privacy_terms: true,
      avatar: null,
      completed_point: 1840,
      global_id: 'adaobi',
      level: 'A2',
      learningLanguage: 'yo',
      streak: 12,
    );
    await _pump(t, goldenVariants.first, _overrides());
    expect(find.byKey(const Key('profile-rank')), findsOneWidget);
    expect(find.text('#0'), findsOneWidget);
    expect(find.text('Not ranked yet'), findsNothing);
  });
}
