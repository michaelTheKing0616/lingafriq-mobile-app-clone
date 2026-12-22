import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/models/language_response.dart';
import 'package:lingafriq/models/profile_model.dart';
import 'package:lingafriq/providers/base_provider.dart';
import 'package:lingafriq/providers/daily_goals_provider.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/screens/tabs_view/home/home_tab_material3.dart';
import 'package:lingafriq/services/age_tier_service.dart';
import 'package:lingafriq/widgets/points_and_profile_image_builder.dart';
import 'package:riverpod/misc.dart' show Override;
import 'package:shared_preferences/shared_preferences.dart';

ProfileModel _profile({
  String username = 'Ada',
  String firstName = 'Ada',
  String lastName = 'Lovelace',
  int? streak = 5,
  int? completedPoint = 40,
}) {
  return ProfileModel(
    id: 1,
    email: 'ada@example.com',
    username: username,
    first_name: firstName,
    last_name: lastName,
    is_current_user: true,
    rank: null,
    nationality: 'NG',
    agree_to_privacy_terms: true,
    avatar: null,
    completed_point: completedPoint,
    streak: streak,
  );
}

class _FakeUserProvider extends UserProvider {
  _FakeUserProvider(this._user);
  final ProfileModel? _user;

  @override
  ProfileModel? build() => _user;
}

class _FakeDailyGoalsProvider extends DailyGoalsProvider {
  @override
  BaseProviderState build() => BaseProviderState();
}

LanguageResponse _languages() => LanguageResponse(
  count: 1,
  next: null,
  previous: null,
  results: [
    Language(
      id: 1,
      total_score: 40,
      total_count: 10,
      completed: 0,
      name: 'Swahili',
      background: '',
      Inrtoduction: '',
      is_published: true,
      is_featured: false,
      level_language: 'A1',
    ),
  ],
);

Future<void> _pump(
  WidgetTester tester,
  Widget home, {
  required List<Override> overrides,
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.binding.setSurfaceSize(const Size(390, 844));
  await ScreenUtil.ensureScreenSize();

  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, __) => MaterialApp(home: home),
      ),
    ),
  );
}

List<Override> _homeOverrides(ProfileModel? user) => [
  languagesProvider.overrideWith((ref) async => _languages()),
  userProvider.overrideWith(() => _FakeUserProvider(user)),
  dailyGoalsProvider.overrideWith(() => _FakeDailyGoalsProvider()),
  ageTierStatusProvider.overrideWith((ref) async => null),
];

void _expectNoInventedIdentity() {
  expect(find.text('Learner'), findsNothing);
  expect(find.text('User'), findsNothing);
  expect(find.text('Yoruba'), findsNothing);
  expect(find.text('yo'), findsNothing);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('missing streak stays unlabeled on Home', (tester) async {
    await _pump(
      tester,
      const HomeTabMaterial3(),
      overrides: _homeOverrides(_profile(streak: null)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Welcome back, Ada'), findsOneWidget);
    expect(
      find.text('Pick a language and start your streak today.'),
      findsNothing,
    );
    expect(find.text('0 days'), findsNothing);
    expect(find.textContaining('day streak'), findsNothing);
    expect(find.byIcon(Icons.local_fire_department_rounded), findsNothing);
    _expectNoInventedIdentity();
  });

  testWidgets('stored 0 streak still shows on Home', (tester) async {
    await _pump(
      tester,
      const HomeTabMaterial3(),
      overrides: _homeOverrides(_profile(streak: 0)),
    );
    await tester.pumpAndSettle();

    expect(find.text('0 days'), findsWidgets);
    expect(
      find.text('Pick a language and start your streak today.'),
      findsNothing,
    );
    expect(find.byIcon(Icons.local_fire_department_rounded), findsOneWidget);
  });

  testWidgets('missing Home name is not labeled Learner', (tester) async {
    await _pump(
      tester,
      const HomeTabMaterial3(),
      overrides: _homeOverrides(
        _profile(username: '', firstName: '', lastName: '', streak: 5),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Welcome back'), findsNothing);
    _expectNoInventedIdentity();
  });

  testWidgets('missing header XP stays unlabeled', (tester) async {
    await _pump(
      tester,
      const Scaffold(body: PointsAndProfileImageBuilder()),
      overrides: [
        userProvider.overrideWith(
          () => _FakeUserProvider(_profile(completedPoint: null)),
        ),
      ],
    );
    await tester.pump();

    expect(find.text('0 Points'), findsNothing);
    expect(find.textContaining('Points'), findsNothing);
    expect(find.byKey(const Key('header-avatar-disc')), findsOneWidget);
  });

  testWidgets('stored 0 header XP still shows', (tester) async {
    await _pump(
      tester,
      const Scaffold(body: PointsAndProfileImageBuilder()),
      overrides: [
        userProvider.overrideWith(
          () => _FakeUserProvider(_profile(completedPoint: 0)),
        ),
      ],
    );
    await tester.pump();

    expect(find.text('0 Points'), findsOneWidget);
  });

  testWidgets('signed-out header XP stays unlabeled', (tester) async {
    await _pump(
      tester,
      const Scaffold(body: PointsAndProfileImageBuilder()),
      overrides: [userProvider.overrideWith(() => _FakeUserProvider(null))],
    );
    await tester.pump();

    expect(find.text('0 Points'), findsNothing);
    expect(find.textContaining('Points'), findsNothing);
  });
}
