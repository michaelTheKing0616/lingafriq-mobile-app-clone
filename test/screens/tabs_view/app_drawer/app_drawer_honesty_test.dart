import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/profile_model.dart';
import 'package:lingafriq/providers/age_policy_provider.dart';
import 'package:lingafriq/providers/shared_preferences_provider.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/screens/tabs_view/app_drawer/app_drawer.dart';
import 'package:lingafriq/screens/tabs_view/app_drawer/app_drawer_material3.dart';
import 'package:shared_preferences/shared_preferences.dart';

ProfileModel _profile({required String username}) {
  return ProfileModel(
    id: 7,
    email: 'ada@example.com',
    username: username,
    first_name: 'Adaobi',
    last_name: 'Okafor',
    is_current_user: true,
    rank: null,
    nationality: 'NG',
    agree_to_privacy_terms: true,
    avatar: null,
    completed_point: null,
    learningLanguage: 'igbo',
  );
}

class _FixedUser extends UserProvider {
  _FixedUser(this._user);
  final ProfileModel? _user;

  @override
  ProfileModel? build() => _user;
}

class _FixedAgePolicy extends AgePolicyNotifier {
  @override
  Future<AgePolicyState> build() async {
    return const AgePolicyState(
      ageBand: 'adult',
      socialSurfacesBlocked: false,
    );
  }
}

late SharedPreferences _prefs;

Widget _host(Widget drawer, {ProfileModel? user}) {
  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(
        SharedPreferencesProvider(_prefs),
      ),
      userProvider.overrideWith(() => _FixedUser(user)),
      agePolicyProvider.overrideWith(_FixedAgePolicy.new),
    ],
    child: MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MediaQuery(
        data: const MediaQueryData(size: Size(390, 844)),
        child: ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (_, __) => Scaffold(body: drawer),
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

Future<void> _pumpDrawer(
  WidgetTester tester,
  Widget drawer, {
  ProfileModel? user,
}) async {
  await _setSurface(tester);
  await tester.pumpWidget(_host(drawer, user: user));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  tester.takeException();
  addTearDown(() async {
    await tester.pump(const Duration(seconds: 1));
    tester.takeException();
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    tester.takeException();
  });
}

void _expectUsernameUnlabeled() {
  expect(find.text('User'), findsNothing);
  expect(find.text('Learner'), findsNothing);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    _prefs = await SharedPreferences.getInstance();
  });

  for (final drawerCase in <(String, Widget)>[
    ('classic drawer', const AppDrawer()),
    ('material3 drawer', const AppDrawerMaterial3()),
  ]) {
    final label = drawerCase.$1;
    final drawer = drawerCase.$2;

    testWidgets('$label leaves a missing username unlabeled', (tester) async {
      await _pumpDrawer(tester, drawer);
      _expectUsernameUnlabeled();
    });

    testWidgets('$label leaves a blank username unlabeled', (tester) async {
      await _pumpDrawer(tester, drawer, user: _profile(username: ''));
      _expectUsernameUnlabeled();
    });

    testWidgets('$label leaves a whitespace username unlabeled', (tester) async {
      await _pumpDrawer(tester, drawer, user: _profile(username: '   '));
      _expectUsernameUnlabeled();
    });

    testWidgets('$label still shows a stored username', (tester) async {
      await _pumpDrawer(tester, drawer, user: _profile(username: 'adaobi'));
      expect(find.text('adaobi'), findsOneWidget);
      expect(find.text('User'), findsNothing);
    });
  }
}
