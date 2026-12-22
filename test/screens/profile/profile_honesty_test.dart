import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/language_response.dart';
import 'package:lingafriq/models/profile_model.dart';
import 'package:lingafriq/models/user_gamification_model.dart';
import 'package:lingafriq/providers/dio_provider.dart';
import 'package:lingafriq/providers/gamification_provider.dart';
import 'package:lingafriq/providers/gamification_state.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/screens/profile/profile_screen_material3.dart';
import 'package:lingafriq/screens/profile/user_profile_screen.dart';
import 'package:lingafriq/screens/progress/progress_dashboard_data.dart';
import 'package:lingafriq/screens/settings/edit_profile_screen.dart';
import 'package:lingafriq/screens/tabs_view/home/home_tab_material3.dart';
import 'package:lingafriq/screens/tabs_view/profile/profile_edit_screen.dart';
import 'package:lingafriq/screens/tabs_view/profile/profile_tab.dart';
import 'package:lingafriq/screens/tabs_view/profile/profile_tab_material3.dart';
import 'package:riverpod/misc.dart' show Override;
import 'package:shared_preferences/shared_preferences.dart';

ProfileModel _storedUser({
  int id = 7,
  String username = 'adaobi',
  String firstName = 'Adaobi',
  String lastName = 'Okafor',
  String email = 'ada@example.com',
  String? globalId = 'adaobi',
  String? level = 'A2',
  String? learningLanguage = 'igbo',
  int? streak = 12,
  int? completedPoint = 40,
  int? rank = 4,
}) {
  return ProfileModel(
    id: id,
    email: email,
    username: username,
    first_name: firstName,
    last_name: lastName,
    is_current_user: true,
    rank: rank,
    nationality: 'NG',
    agree_to_privacy_terms: true,
    avatar: null,
    completed_point: completedPoint,
    global_id: globalId,
    level: level,
    learningLanguage: learningLanguage,
    streak: streak,
  );
}

Map<String, dynamic> _storedProfileMap({
  Object? rank = 4,
  bool includeRank = true,
  Object? streak = 12,
  bool includeStreak = true,
  Object? completedPoint = 40,
  bool includeCompletedPoint = true,
  Object? level = 'A2',
  bool includeLevel = true,
}) {
  return <String, dynamic>{
    'id': 7,
    'email': 'ada@example.com',
    'username': 'adaobi',
    'first_name': 'Adaobi',
    'last_name': 'Okafor',
    'is_current_user': true,
    if (includeRank) 'rank': rank,
    'nationality': 'NG',
    'agree_to_privacy_terms': true,
    if (includeCompletedPoint) 'completed_point': completedPoint,
    'global_id': 'adaobi',
    if (includeLevel) 'level': level,
    'learning_language': 'igbo',
    if (includeStreak) 'streak': streak,
  };
}

class _User extends UserProvider {
  _User(this.user);
  final ProfileModel? user;
  int refreshes = 0;

  @override
  ProfileModel? build() => user;

  @override
  Future<void> refreshUser() async {
    refreshes++;
  }
}

class _FailingUser extends UserProvider {
  int refreshes = 0;

  @override
  ProfileModel? build() => null;

  @override
  Future<void> refreshUser() async {
    refreshes++;
    throw Exception('offline');
  }
}

class _StoredGamification extends GamificationProvider {
  _StoredGamification({
    this.model,
    this.balanceError,
  });

  final UserGamificationModel? model;
  final String? balanceError;

  @override
  GamificationState build() => GamificationState(
        gamification: model ?? UserGamificationModel(),
        serverBalanceError: balanceError,
      );

  @override
  UserGamificationModel get gamification =>
      model ?? UserGamificationModel();

  @override
  String? get serverBalanceError => balanceError;

  @override
  Future<void> refreshGamification() async {}
}

class _SaveAdapter implements HttpClientAdapter {
  _SaveAdapter({
    required this.putBody,
  });

  final String putBody;
  final List<RequestOptions> requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final String path = '${options.method} ${options.path} ${options.uri.path}';
    if (options.method == 'PUT' && path.contains('accounts/auth/users/me')) {
      return _json(putBody, 200);
    }
    return _json('{"ok":false}', 500);
  }

  ResponseBody _json(String body, int statusCode) {
    return ResponseBody.fromString(
      body,
      statusCode,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Widget _host(Widget home, {List<Override> overrides = const []}) {
  return ProviderScope(
    overrides: overrides,
    child: MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MediaQuery(
        data: const MediaQueryData(size: Size(390, 844)),
        child: ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (_, __) => home,
        ),
      ),
    ),
  );
}

Future<void> _setSurface(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.binding.setSurfaceSize(const Size(390, 844));
  await ScreenUtil.ensureScreenSize();
}

Future<void> _pump(
  WidgetTester tester,
  Widget home, {
  List<Override> overrides = const [],
}) async {
  await _setSurface(tester);
  await tester.pumpWidget(_host(home, overrides: overrides));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
  await tester.pump(const Duration(milliseconds: 400));
  tester.takeException();
}

Finder _retryFinder() {
  return find.byWidgetPredicate((widget) {
    if (widget is Text) {
      final String value = widget.data ?? '';
      return value == 'Retry' || value == 'Try again' || value == 'Try Again';
    }
    return false;
  });
}

void _expectNoInventedIdentity() {
  expect(find.text('User'), findsNothing);
  expect(find.text('username'), findsNothing);
  expect(find.text('@username'), findsNothing);
  expect(find.text('Learner'), findsNothing);
  expect(find.text('Unknown'), findsNothing);
}

List<Override> _baseOverrides({
  required UserProvider Function() user,
  Map<String, dynamic>? profilePayload,
  Map<String, dynamic>? gamificationPayload,
  UserGamificationModel? gamification,
  String? balanceError,
  Dio? dio,
}) {
  return <Override>[
    userProvider.overrideWith(user),
    gamificationProvider.overrideWith(
      () => _StoredGamification(model: gamification, balanceError: balanceError),
    ),
    if (profilePayload != null)
      profileHonestyProfilePayloadProvider.overrideWithValue(profilePayload),
    if (gamificationPayload != null)
      profileHonestyGamificationPayloadProvider.overrideWithValue(
        gamificationPayload,
      ),
    if (dio != null) client.overrideWithValue(dio),
  ];
}

List<Override> _profileTabOverrides({
  required UserProvider Function() user,
}) {
  return <Override>[
    ..._baseOverrides(
      user: user,
      gamificationPayload: const <String, dynamic>{},
    ),
    ageTierStatusProvider.overrideWith((ref) async => null),
    profileOnlineProvider.overrideWith((ref) async => true),
    profileWalletProvider.overrideWithValue((120, 45, 3)),
    profileWeekProvider.overrideWithValue(<int>[10, 0, 25, 12, 0, 30, 18]),
    progressClockProvider.overrideWithValue(() => DateTime(2026, 10, 29, 18)),
    profileLanguagesProvider.overrideWith((ref) async => <Language>[]),
    profileBadgesProvider.overrideWithValue(const []),
  ];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets('stored name and stored handle show', (tester) async {
    await _pump(
      tester,
      const ProfileScreenMaterial3(),
      overrides: _baseOverrides(
        user: () => _User(_storedUser()),
        gamificationPayload: <String, dynamic>{
          'xp': 40,
          'level': 3,
          'dailyStreak': 12,
        },
      ),
    );
    expect(find.text('Adaobi Okafor'), findsOneWidget);
    expect(find.text('@adaobi'), findsOneWidget);
    _expectNoInventedIdentity();
  });

  testWidgets('missing name is not labeled User', (tester) async {
    await _pump(
      tester,
      const ProfileScreenMaterial3(),
      overrides: _baseOverrides(
        user: () => _User(
          _storedUser(username: '', firstName: '', lastName: '', globalId: ''),
        ),
        gamificationPayload: const <String, dynamic>{},
      ),
    );
    expect(find.text('User'), findsNothing);
    _expectNoInventedIdentity();
  });

  testWidgets('missing handle is not labeled username', (tester) async {
    await _pump(
      tester,
      const ProfileScreenMaterial3(),
      overrides: _baseOverrides(
        user: () => _User(
          _storedUser(username: 'adaobi', firstName: 'Adaobi', globalId: null),
        ),
        gamificationPayload: const <String, dynamic>{},
      ),
    );
    expect(find.text('username'), findsNothing);
    expect(find.text('@username'), findsNothing);
    expect(find.text('@adaobi'), findsNothing);
    expect(find.text('adaobi'), findsNothing);
    expect(find.text('Learner'), findsNothing);
    expect(find.text('Adaobi Okafor'), findsOneWidget);
  });

  testWidgets('missing level is not shown as 1', (tester) async {
    await _pump(
      tester,
      const ProfileTabMaterial3(),
      overrides: _baseOverrides(
        user: () => _User(_storedUser(level: null, streak: 12)),
        profilePayload: <String, dynamic>{'streak': 12},
        gamificationPayload: const <String, dynamic>{},
      ),
    );
    expect(find.text('Level 1'), findsNothing);
    expect(find.textContaining('Level 1'), findsNothing);
  });

  testWidgets('missing streak is not shown as 0', (tester) async {
    await _pump(
      tester,
      const ProfileTabMaterial3(),
      overrides: _baseOverrides(
        user: () => _User(_storedUser(streak: 0)),
        profilePayload: const <String, dynamic>{},
        gamificationPayload: const <String, dynamic>{},
      ),
    );
    expect(find.text('Streak 0'), findsNothing);
    expect(find.text('0'), findsNothing);
  });

  test('omitted stored rank stays missing', () {
    final ProfileModel missing = ProfileModel.fromMap(
      _storedProfileMap(includeRank: false),
    );
    expect(missing.rank, isNull);

    final ProfileModel explicitNull = ProfileModel.fromMap(
      _storedProfileMap(rank: null),
    );
    expect(explicitNull.rank, isNull);
  });

  test('stored 0 rank stays 0', () {
    expect(ProfileModel.fromMap(_storedProfileMap(rank: 0)).rank, 0);
    expect(ProfileModel.fromMap(_storedProfileMap(rank: '0')).rank, 0);
  });

  testWidgets('missing rank is not shown as 0', (tester) async {
    await _pump(
      tester,
      const ProfileTabMaterial3(),
      overrides: _baseOverrides(
        user: () => _User(ProfileModel.fromMap(_storedProfileMap(includeRank: false))),
        profilePayload: _storedProfileMap(includeRank: false),
        gamificationPayload: const <String, dynamic>{},
      ),
    );
    expect(find.text('#0'), findsNothing);
    expect(find.text('Global rank: 0'), findsNothing);
    expect(find.text('Rank #0'), findsNothing);
    expect(find.text('Global Ranking'), findsNothing);
    expect(find.text('adaobi'), findsOneWidget);
    _expectNoInventedIdentity();
  });

  testWidgets('stored 0 rank still shows', (tester) async {
    await _pump(
      tester,
      const ProfileTabMaterial3(),
      overrides: _baseOverrides(
        user: () => _User(ProfileModel.fromMap(_storedProfileMap(rank: 0))),
        profilePayload: _storedProfileMap(rank: 0),
        gamificationPayload: const <String, dynamic>{},
      ),
    );
    expect(find.text('#0'), findsOneWidget);
    expect(find.text('Global Ranking'), findsOneWidget);
  });

  testWidgets('stored 0 streak still shows', (tester) async {
    await _pump(
      tester,
      const ProfileTabMaterial3(),
      overrides: _baseOverrides(
        user: () => _User(_storedUser(streak: 0)),
        profilePayload: <String, dynamic>{'streak': 0},
        gamificationPayload: <String, dynamic>{'dailyStreak': 0},
      ),
    );
    expect(find.text('Streak 0'), findsWidgets);
  });

  testWidgets('failed profile load shows Retry', (tester) async {
    await _pump(
      tester,
      const ProfileTabMaterial3(),
      overrides: _baseOverrides(
        user: _FailingUser.new,
        gamificationPayload: const <String, dynamic>{},
      ),
    );
    expect(_retryFinder(), findsWidgets);
    _expectNoInventedIdentity();
  });

  testWidgets('ProfileTab failed load shows Retry, not Try again', (
    tester,
  ) async {
    await _pump(
      tester,
      const ProfileTab(),
      overrides: _profileTabOverrides(user: _FailingUser.new),
    );
    expect(find.byKey(const Key('profile-error')), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
    _expectNoInventedIdentity();
  });

  testWidgets('ProfileTab missing rank is not labeled Not ranked yet', (
    tester,
  ) async {
    await _pump(
      tester,
      const ProfileTab(),
      overrides: _profileTabOverrides(
        user: () => _User(
          ProfileModel.fromMap(_storedProfileMap(includeRank: false)),
        ),
      ),
    );
    expect(find.text('Not ranked yet'), findsNothing);
    expect(find.byKey(const Key('profile-rank')), findsNothing);
    expect(find.text('#0'), findsNothing);
    expect(find.text('Adaobi Okafor'), findsOneWidget);
    _expectNoInventedIdentity();
  });

  testWidgets('ProfileTab stored 0 rank still shows', (tester) async {
    await _pump(
      tester,
      const ProfileTab(),
      overrides: _profileTabOverrides(
        user: () => _User(ProfileModel.fromMap(_storedProfileMap(rank: 0))),
      ),
    );
    expect(find.byKey(const Key('profile-rank')), findsOneWidget);
    expect(find.text('#0'), findsOneWidget);
    expect(find.text('Not ranked yet'), findsNothing);
  });

  test('omitted stored streak stays missing', () {
    final ProfileModel missing = ProfileModel.fromMap(
      _storedProfileMap(includeStreak: false),
    );
    expect(missing.streak, isNull);

    final ProfileModel explicitNull = ProfileModel.fromMap(
      _storedProfileMap(streak: null),
    );
    expect(explicitNull.streak, isNull);
  });

  test('stored 0 streak stays 0', () {
    expect(ProfileModel.fromMap(_storedProfileMap(streak: 0)).streak, 0);
    expect(ProfileModel.fromMap(_storedProfileMap(streak: '0')).streak, 0);
  });

  test('omitted stored XP stays missing', () {
    final ProfileModel missing = ProfileModel.fromMap(
      _storedProfileMap(includeCompletedPoint: false),
    );
    expect(missing.completed_point, isNull);

    final ProfileModel explicitNull = ProfileModel.fromMap(
      _storedProfileMap(completedPoint: null),
    );
    expect(explicitNull.completed_point, isNull);
  });

  test('stored 0 XP stays 0', () {
    expect(
      ProfileModel.fromMap(_storedProfileMap(completedPoint: 0)).completed_point,
      0,
    );
    expect(
      ProfileModel.fromMap(
        _storedProfileMap(completedPoint: '0'),
      ).completed_point,
      0,
    );
  });

  testWidgets('ProfileTab missing streak is not labeled Start today', (
    tester,
  ) async {
    await _pump(
      tester,
      const ProfileTab(),
      overrides: _profileTabOverrides(
        user: () => _User(
          ProfileModel.fromMap(_storedProfileMap(includeStreak: false)),
        ),
      ),
    );
    expect(find.text('Start today'), findsNothing);
    expect(find.text('0 days'), findsNothing);
    expect(find.text('Day streak'), findsNothing);
    expect(find.text('Adaobi Okafor'), findsOneWidget);
    _expectNoInventedIdentity();
  });

  testWidgets('ProfileTab stored 0 streak still shows', (tester) async {
    await _pump(
      tester,
      const ProfileTab(),
      overrides: _profileTabOverrides(
        user: () => _User(ProfileModel.fromMap(_storedProfileMap(streak: 0))),
      ),
    );
    expect(find.text('0 days'), findsOneWidget);
    expect(find.text('Start today'), findsNothing);
    expect(find.text('Day streak'), findsOneWidget);
  });

  testWidgets('ProfileTab missing XP is not labeled 0 XP', (tester) async {
    await _pump(
      tester,
      const ProfileTab(),
      overrides: _profileTabOverrides(
        user: () => _User(
          ProfileModel.fromMap(
            _storedProfileMap(includeCompletedPoint: false),
          ),
        ),
      ),
    );
    expect(find.text('0 XP'), findsNothing);
    expect(find.text('Total XP'), findsNothing);
    expect(find.text('Adaobi Okafor'), findsOneWidget);
    _expectNoInventedIdentity();
  });

  testWidgets('ProfileTab stored 0 XP still shows', (tester) async {
    await _pump(
      tester,
      const ProfileTab(),
      overrides: _profileTabOverrides(
        user: () => _User(
          ProfileModel.fromMap(_storedProfileMap(completedPoint: 0)),
        ),
      ),
    );
    expect(find.text('0 XP'), findsOneWidget);
    expect(find.text('Total XP'), findsOneWidget);
  });

  testWidgets('ProfileTab missing level is not labeled Just starting', (
    tester,
  ) async {
    await _pump(
      tester,
      const ProfileTab(),
      overrides: _profileTabOverrides(
        user: () => _User(
          ProfileModel.fromMap(_storedProfileMap(includeLevel: false)),
        ),
      ),
    );
    expect(find.text('Just starting'), findsNothing);
    expect(find.text('Level 1'), findsNothing);
    expect(find.text('Adaobi Okafor'), findsOneWidget);
    _expectNoInventedIdentity();
  });

  testWidgets('ProfileTab blank level is not labeled Just starting', (
    tester,
  ) async {
    await _pump(
      tester,
      const ProfileTab(),
      overrides: _profileTabOverrides(
        user: () => _User(ProfileModel.fromMap(_storedProfileMap(level: '  '))),
      ),
    );
    expect(find.text('Just starting'), findsNothing);
    expect(find.text('Level 1'), findsNothing);
    expect(find.text('Adaobi Okafor'), findsOneWidget);
  });

  testWidgets('ProfileTab stored level still shows', (tester) async {
    await _pump(
      tester,
      const ProfileTab(),
      overrides: _profileTabOverrides(
        user: () => _User(ProfileModel.fromMap(_storedProfileMap(level: 'A2'))),
      ),
    );
    expect(find.text('A2'), findsOneWidget);
    expect(find.text('Just starting'), findsNothing);
  });

  testWidgets('failed stats load shows Retry', (tester) async {
    await _pump(
      tester,
      const ProfileScreenMaterial3(),
      overrides: _baseOverrides(
        user: () => _User(_storedUser()),
        gamificationPayload: const <String, dynamic>{},
        balanceError: 'balance_unavailable',
      ),
    );
    expect(_retryFinder(), findsWidgets);
    expect(find.text('0'), findsNothing);
    expect(find.text('1'), findsNothing);
  });

  testWidgets('save without a stored profile id does not look successful', (
    tester,
  ) async {
    final adapter = _SaveAdapter(putBody: '{"ok":true}');
    final dio = Dio()..httpClientAdapter = adapter;
    await _pump(
      tester,
      const EditProfileScreen(),
      overrides: _baseOverrides(
        user: () => _User(_storedUser()),
        dio: dio,
      ),
    );
    await tester.enterText(find.byType(TextFormField).first, 'Adaeze');
    await tester.tap(find.text('Save Changes'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Profile updated successfully!'), findsNothing);
    expect(find.byType(EditProfileScreen), findsOneWidget);
  });

  testWidgets('ProfileEditScreen save without stored id stays unsuccessful', (
    tester,
  ) async {
    await _pump(
      tester,
      const ProfileEditScreen(),
      overrides: <Override>[
        userProvider.overrideWith(() => _User(_storedUser(id: 0))),
        profileSaveProvider.overrideWithValue((_) async => true),
        gamificationProvider.overrideWith(() => _StoredGamification()),
      ],
    );
    await tester.enterText(find.byKey(const Key('pe-first')), 'Adaeze');
    await tester.pump();
    await tester.tap(find.byKey(const Key('pe-save')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Profile saved'), findsNothing);
    expect(find.byKey(const Key('pe-error')), findsOneWidget);
  });

  testWidgets(
    'UserProfileScreen does not default language to yoruba or member-since to now',
    (tester) async {
      final DateTime now = DateTime.now();
      final String inventedMonth = '${_monthName(now.month)} ${now.year}';
      await _pump(
        tester,
        const UserProfileScreen(),
        overrides: _baseOverrides(
          user: () => _User(
            _storedUser(
              username: '',
              firstName: '',
              lastName: '',
              learningLanguage: null,
            ),
          ),
          gamification: UserGamificationModel(),
          gamificationPayload: const <String, dynamic>{},
        ),
      );
      expect(find.text('YORUBA'), findsNothing);
      expect(find.text('yoruba'), findsNothing);
      expect(find.text(inventedMonth), findsNothing);
      expect(find.text('User'), findsNothing);
      expect(find.text('U'), findsNothing);
    },
  );

  testWidgets('UserProfileScreen shows stored language when present', (
    tester,
  ) async {
    await _pump(
      tester,
      const UserProfileScreen(),
      overrides: _baseOverrides(
        user: () => _User(_storedUser(learningLanguage: 'igbo')),
        gamificationPayload: <String, dynamic>{
          'level': 4,
          'xp': 90,
          'dailyStreak': 2,
          'lastLogin': '2024-03-01T00:00:00.000',
        },
      ),
    );
    expect(find.text('IGBO'), findsOneWidget);
    expect(find.text('March 2024'), findsOneWidget);
    expect(find.text('YORUBA'), findsNothing);
  });
}

String _monthName(int month) {
  const names = <String>[
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  return names[month - 1];
}
