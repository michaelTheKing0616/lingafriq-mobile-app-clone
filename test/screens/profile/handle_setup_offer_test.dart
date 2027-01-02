import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/models/profile_model.dart';
import 'package:lingafriq/models/user_gamification_model.dart';
import 'package:lingafriq/providers/gamification_provider.dart';
import 'package:lingafriq/providers/gamification_state.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/screens/onboarding/v2/journey_app_exits.dart';
import 'package:lingafriq/screens/onboarding/v2/onboarding_journey.dart';
import 'package:lingafriq/screens/profile/global_handle_edit_screen.dart';
import 'package:lingafriq/screens/profile/profile_screen_material3.dart';
import 'package:lingafriq/screens/tabs_view/profile/profile_tab.dart';
import 'package:lingafriq/screens/tabs_view/profile/profile_tab_material3.dart';
import 'package:lingafriq/services/age_band_service.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../onboarding_v2/harness.dart';

/// Stands in for the accounts server behind the real handle client.
class _Server implements HttpClientAdapter {
  String? handle;
  int meStatus = 200;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final path = options.uri.path;
    if (path.contains('check-handle')) {
      return _json({'unique': true, 'profanity_clear': true});
    }
    if (options.method == 'PATCH') {
      handle = (options.data as Map)['global_id'] as String;
      return _json({'id': 7, 'global_id': handle});
    }
    if (path.contains('accounts/auth/users/me')) {
      return _json({
        'id': 7,
        'username': 'adaobi',
        if (handle != null) 'global_id': handle,
      }, meStatus);
    }
    return _json({'detail': 'unexpected'}, 500);
  }

  ResponseBody _json(Object body, [int status = 200]) =>
      ResponseBody.fromString(
        jsonEncode(body),
        status,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );

  @override
  void close({bool force = false}) {}
}

class _User extends UserProvider {
  _User(this.user);
  final ProfileModel user;
  @override
  ProfileModel? build() => user;
  @override
  Future<void> refreshUser() async {}
}

class _Stats extends GamificationProvider {
  @override
  GamificationState build() =>
      GamificationState(gamification: UserGamificationModel());
  @override
  UserGamificationModel get gamification => UserGamificationModel();
  @override
  Future<void> refreshGamification() async {}
}

ProfileModel _user({String? handle}) => ProfileModel.fromMap({
  'id': 7,
  'username': 'adaobi',
  'first_name': 'Ada',
  'last_name': 'Okafor',
  'email': 'ada@mail.test',
  'is_current_user': true,
  'global_id': ?handle,
});

Future<void> _frames(WidgetTester t) async {
  for (var i = 0; i < 8; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

Future<ProviderContainer> _profile(
  WidgetTester t,
  Widget screen, {
  String? handle,
}) async {
  SharedPreferences.setMockInitialValues({});
  t.view.physicalSize = phone;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  final c = ProviderContainer(
    overrides: [
      userProvider.overrideWith(() => _User(_user(handle: handle))),
      gamificationProvider.overrideWith(_Stats.new),
      profileHonestyProfilePayloadProvider.overrideWithValue({}),
      profileHonestyGamificationPayloadProvider.overrideWithValue({}),
    ],
  );
  addTearDown(c.dispose);
  await t.pumpWidget(
    UncontrolledProviderScope(
      container: c,
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ScreenUtilInit(designSize: phone, builder: (_, _) => screen),
      ),
    ),
  );
  await _frames(t);
  return c;
}

Future<void> _claim(WidgetTester t, String handle) async {
  await t.enterText(find.byKey(GlobalHandleEditScreen.fieldKey), handle);
  await t.tap(find.byKey(GlobalHandleEditScreen.saveKey));
  await _frames(t);
  expect(find.byKey(GlobalHandleEditScreen.savedKey), findsOneWidget);
  await t.ensureVisible(key('me-handle-done'));
  await t.tap(key('me-handle-done'));
  await _frames(t);
}

Future<Rig> _onboarding(
  WidgetTester t, {
  LearnerProfile profile = adult,
  String? handle,
  double scale = 1,
  bool dark = false,
  String locale = 'en',
}) async {
  final rig = await Rig.create(
    at: JourneyStep.save,
    profile: profile,
    unit: 'greeting',
    progress: JourneyRecord(
      lessons: const ['yo:greeting'],
      lastLessonAt: DateTime(2027, 1, 4, 9),
    ),
  );
  final all = rig.overrides;
  rig.container = ProviderContainer(
    retry: (_, _) => null,
    overrides: [
      // The harness puts its own exits last; use the app's exits here.
      ...all.take(all.length - 1),
      journeyExitsProvider.overrideWith(appJourneyExits),
      userProvider.overrideWith(() => _User(_user(handle: handle))),
    ],
  );
  addTearDown(rig.container.dispose);
  await pumpJourney(
    t,
    const OnboardingJourney(),
    container: rig.container,
    scale: scale,
    dark: dark,
    locale: locale,
  );
  await tapKey(t, 'link-google');
  return rig;
}

void main() {
  late _Server server;
  setUpAll(
    () => loadJourneyFonts('test/screens/profile/handle_setup_offer_test.dart'),
  );
  setUp(() {
    server = _Server();
    ApiService.bindSharedDio(
      Dio(BaseOptions(baseUrl: 'https://api.test/'))
        ..httpClientAdapter = server,
    );
  });

  const screens = {
    'profile tab': ProfileTabMaterial3(),
    'drawer profile': ProfileScreenMaterial3(),
  };
  for (final MapEntry(key: name, value: screen) in screens.entries) {
    testWidgets('$name offers setup and keeps the saved handle', (t) async {
      final c = await _profile(t, screen);
      expect(key('profile-handle-setup'), findsOneWidget);
      expect(
        t.getSize(key('profile-handle-setup')).height,
        greaterThanOrEqualTo(48),
      );
      await t.ensureVisible(key('profile-handle-setup'));
      await t.tap(key('profile-handle-setup'));
      await _frames(t);
      expect(find.byType(GlobalHandleEditScreen), findsOneWidget);
      final route = ModalRoute.of(
        t.element(find.byType(GlobalHandleEditScreen)),
      )!;
      expect(route.settings.name, GlobalHandleEditScreen.routePath);

      await _claim(t, 'ada_ok');
      expect(server.handle, 'ada_ok');
      expect(c.read(userProvider)!.global_id, 'ada_ok');
      expect(key('profile-handle-setup'), findsNothing);
      expect(find.textContaining('@ada_ok'), findsOneWidget);
    });

    testWidgets('$name hides setup when a handle is stored', (t) async {
      await _profile(t, screen, handle: 'ada');
      expect(key('profile-handle-setup'), findsNothing);
    });

    testWidgets('$name keeps the offer when setup is left unsaved', (t) async {
      await _profile(t, screen);
      await t.ensureVisible(key('profile-handle-setup'));
      await t.tap(key('profile-handle-setup'));
      await _frames(t);
      await t.tap(key('me-handle-close'));
      await _frames(t);
      expect(find.byType(GlobalHandleEditScreen), findsNothing);
      expect(key('profile-handle-setup'), findsOneWidget);
    });
  }

  testWidgets('after sign-up a new handle is offered and saved', (t) async {
    final rig = await _onboarding(t);
    expect(key('onboarding-handle-offer'), findsOneWidget);
    await tapKey(t, 'onboarding-handle-setup');
    await _claim(t, 'ada_ok');
    await t.pumpAndSettle();
    expect(rig.container.read(userProvider)!.global_id, 'ada_ok');
    expect(rig.step, JourneyStep.reminder);
  });

  testWidgets('after sign-up the offer can be skipped', (t) async {
    final rig = await _onboarding(t);
    await tapKey(t, 'onboarding-handle-skip');
    expect(rig.step, JourneyStep.reminder);
    expect(server.handle, isNull);
  });

  testWidgets('after sign-up an existing handle skips the offer', (t) async {
    server.handle = 'ada';
    final rig = await _onboarding(t, handle: 'ada');
    expect(key('onboarding-handle-offer'), findsNothing);
    expect(rig.step, JourneyStep.reminder);
  });

  testWidgets('a handle only the server knows skips the offer', (t) async {
    server.handle = 'ada';
    final rig = await _onboarding(t);
    expect(rig.step, JourneyStep.reminder);
  });

  testWidgets('an unanswered handle lookup never blocks onboarding', (t) async {
    server.meStatus = 404;
    final rig = await _onboarding(t);
    expect(rig.step, JourneyStep.reminder);
  });

  testWidgets('teens get the nickname tip', (t) async {
    await _onboarding(
      t,
      profile: const LearnerProfile(language: 'yo', ageBand: AgeBand.teen),
    );
    expect(key('handle-minor-tip'), findsOneWidget);
  });

  testWidgets('the offer holds at 200% text in Arabic', (t) async {
    await _onboarding(t, scale: 2, locale: 'ar');
    expect(key('onboarding-handle-offer'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  for (final dark in [false, true]) {
    final mode = dark ? 'dark' : 'light';
    testWidgets('onboarding offer golden $mode', (t) async {
      await _onboarding(t, dark: dark);
      await golden(t, 'handle_offer_$mode');
    });
  }
}
