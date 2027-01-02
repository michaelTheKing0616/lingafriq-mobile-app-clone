import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/providers/age_policy_provider.dart';
import 'package:lingafriq/providers/shared_preferences_provider.dart';
import 'package:lingafriq/screens/onboarding/v2/journey_in_app.dart';
import 'package:lingafriq/screens/onboarding/steps/language_step.dart';
import 'package:lingafriq/screens/onboarding/steps/plan_settings_screen.dart';
import 'package:lingafriq/services/account_link_service.dart';
import 'package:lingafriq/services/age_band_service.dart';
import 'package:lingafriq/services/age_tier_service.dart';
import 'package:lingafriq/services/device_timezone.dart';
import 'package:lingafriq/services/journey_account_scope.dart';
import 'package:lingafriq/services/journey_age_sync.dart';
import 'package:lingafriq/services/journey_platform.dart';
import 'package:lingafriq/services/notification_permission_service.dart';

import 'harness.dart';

const _guest = JourneyRecord(
  joined: true,
  guest: true,
  lessons: ['yo:greeting'],
);
const _member = JourneyRecord(joined: true, lessons: ['yo:greeting']);

Future<Rig> _guestHome() => Rig.create(at: JourneyStep.home, progress: _guest);

Future<Rig> _signedIn() async {
  final rig = await Rig.create(at: JourneyStep.home, progress: _member);
  rig.link.isSignedIn = true;
  return rig;
}

Future<void> _drain(JourneyController c) async {
  for (var i = 0; i < 5; i++) {
    await c.settled;
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  setUpAll(() => loadJourneyFonts('test/onboarding_v2/recovery_test.dart'));

  group('child lock', () {
    test('no way back from the guardian route', () async {
      final rig = await Rig.create(
        at: JourneyStep.age,
        profile: const LearnerProfile(language: 'yo'),
      );
      final c = await rig.boot();
      await c.submitAge('2019');
      expect(rig.step, JourneyStep.guardian);
      expect(c.back(), isFalse);
      expect(c.maySignIn, isFalse);
      await c.settled;
      await rig.boot();
      expect(rig.state.canGoBack, isFalse);
    });

    test('a saved Welcome step reopens on the guardian route', () async {
      final rig = await Rig.create(
        at: JourneyStep.welcome,
        profile: adult.copyWith(ageBand: AgeBand.child),
      );
      await rig.boot();
      expect(rig.step, JourneyStep.guardian);
    });

    testWidgets('Welcome hides sign-in while locked', (t) async {
      final rig = await Rig.create(prefs: {AgeBandService.yearKey: 2019});
      await rig.pump(t);
      expect(rig.step, JourneyStep.welcome);
      expect(find.text('Sign in to my account'), findsNothing);
    });
  });

  group('server age tier', () {
    test('a failed delivery is retried on the next launch', () async {
      final rig = await _signedIn();
      rig.age.down = true;
      var c = await rig.boot();
      await c.enterApp();
      await _drain(c);
      expect(rig.container.read(journeyAgeSyncProvider).isPending, isTrue);

      rig.age
        ..down = false
        ..result = AgeTierAssignmentResult(ok: true, tier: '13_15');
      c = await rig.boot();
      await c.catchUp();
      expect(rig.age.sent, [1995]);
      expect(rig.prefs.getString(AgeBandService.bandKey), 'teen');
      expect(rig.profile.ageBand, AgeBand.teen);
      expect(rig.container.read(journeyAgeSyncProvider).isPending, isFalse);
    });

    test('the server cannot widen a teen answer', () async {
      final rig = await Rig.create(
        at: JourneyStep.home,
        profile: adult.copyWith(ageBand: AgeBand.teen),
        progress: _member,
      );
      rig.link.isSignedIn = true;
      final c = await rig.boot();
      await c.mergeIntoAccount();
      await _drain(c);
      expect(
        AgeBandService(rig.prefs, now: () => rig.now).storedBand,
        AgeBand.teen,
      );
    });

    test('pending guardian narrows access until consent arrives', () async {
      final rig = await _signedIn();
      rig.age.result = AgeTierAssignmentResult(
        ok: true,
        tier: 'under_13',
        pendingGuardian: true,
      );
      final c = await rig.boot();
      await c.mergeIntoAccount();
      await _drain(c);
      expect(rig.prefs.getString(AgeBandService.bandKey), 'child');
      expect(rig.prefs.getBool(AgeBandService.guardianKey), isTrue);

      rig.age.known = AgeTierStatus(
        assigned: true,
        tier: 'adult',
        status: 'active',
      );
      await c.catchUp();
      expect(rig.prefs.getString(AgeBandService.bandKey), 'adult');
      expect(rig.prefs.containsKey(AgeBandService.guardianKey), isFalse);
    });

    test('a blocked retry keeps the stricter access', () async {
      final rig = await _signedIn();
      rig.age.result = AgeTierAssignmentResult(
        ok: false,
        code: JourneyAgeSyncService.retryBlocked,
      );
      final c = await rig.boot();
      await c.mergeIntoAccount();
      await _drain(c);
      expect(rig.prefs.getString(AgeBandService.bandKey), 'child');

      rig.age.result = AgeTierAssignmentResult(ok: true, tier: 'adult');
      await c.catchUp();
      expect(rig.age.sent, hasLength(1));
      rig.now = rig.now.add(AgeBandService.retryLock);
      await c.catchUp();
      expect(rig.age.sent, hasLength(2));
      expect(rig.prefs.getString(AgeBandService.bandKey), 'adult');
    });
  });

  group('an account that took over the device', () {
    Future<Rig> second() async {
      final rig = await _signedIn();
      final scope = JourneyAccountScope(rig.prefs);
      await scope.claim('1');
      await scope.claim('2');
      return rig;
    }

    const shell = JourneyAppHost(child: Text('shell'));

    test('adopts the tier the server holds', () async {
      final rig = await second();
      rig.age.known = AgeTierStatus(assigned: true, tier: 'adult');
      final c = await rig.boot();
      await c.catchUp();
      expect(rig.prefs.getString(AgeBandService.bandKey), 'adult');
      expect(c.mustAskAge, isFalse);
    });

    testWidgets('is asked for its year when the server has none', (t) async {
      final rig = await second();
      await rig.pump(t, home: shell);
      expect(find.text('shell'), findsNothing);
      await t.enterText(find.byType(EditableText), '1990');
      await next(t);
      expect(find.text('shell'), findsOneWidget);
      expect(rig.age.sent, [1990]);
      expect(rig.prefs.getString(AgeBandService.bandKey), 'adult');
    });

    test('does not inherit the previous age policy', () async {
      final rig = await _signedIn();
      final scope = JourneyAccountScope(rig.prefs);
      await scope.claim('1');
      await rig.boot();
      final sub = rig.container.listen(agePolicyProvider, (_, _) {});
      addTearDown(sub.close);
      expect(
        (await rig.container.read(agePolicyProvider.future)).ageBand,
        'adult',
      );
      await scope.claim('2');
      final after = await rig.container.read(agePolicyProvider.future);
      expect(after.ageBand, isNull);
      expect(after.socialSurfacesBlocked, isTrue);
    });
  });

  test('a year from v1 is hashed only with a salt', () async {
    final rig = await Rig.create(prefs: {AgeBandService.yearKey: 1990});
    expect(
      AgeBandService(rig.prefs).syncPayload(),
      isNot(contains('age_check')),
    );
    final c = await rig.boot();
    await c.settled;
    expect(rig.prefs.getString(AgeBandService.saltKey), isNotEmpty);
    expect(c.syncPayload()['age_check'], hasLength(64));
  });

  group('accounts on one device', () {
    test('each account sees only its own journey', () async {
      final rig = await _signedIn();
      final scope = JourneyAccountScope(rig.prefs);
      await scope.claim('1');
      final c = await rig.boot();
      rig.link.mergeWorks = false;
      await c.commitEdits();
      await _drain(c);
      expect(rig.prefs.containsKey(AccountLinkService.pendingMergeKey), isTrue);

      await scope.claim('2');
      expect(rig.state.progress.joined, isFalse);
      expect(rig.profile.language, isNull);
      expect(
        rig.prefs.containsKey(AccountLinkService.pendingMergeKey),
        isFalse,
      );
      expect(rig.prefs.containsKey(AgeBandService.yearKey), isFalse);
      expect(rig.prefs.containsKey('onboarding_data'), isFalse);

      await scope.claim('1');
      expect(rig.state.progress.lessons, ['yo:greeting']);
      expect(rig.profile.language, 'yo');
      expect(rig.prefs.getInt(AgeBandService.yearKey), 1995);
    });

    test('deleting an account removes its journey', () async {
      final rig = await _signedIn();
      final scope = JourneyAccountScope(rig.prefs);
      await scope.claim('1');
      await scope.forget();
      expect(JourneyProgressStore(rig.prefs).read().joined, isFalse);
      expect(scope.owner, isNull);
    });

    test('a child lock survives an account change', () async {
      final rig = await Rig.create(
        at: JourneyStep.guardian,
        profile: adult.copyWith(ageBand: AgeBand.child),
        progress: _member,
      );
      final scope = JourneyAccountScope(rig.prefs);
      await scope.claim('1');
      await scope.claim('2');
      await scope.forget();
      expect(AgeBandService(rig.prefs).isLocked, isTrue);
    });

    test('queued answers go only to their owner', () async {
      final rig = await _signedIn();
      final scope = JourneyAccountScope(rig.prefs);
      await scope.claim('1');
      final row = <String, dynamic>{
        'a': 1,
        JourneyAccountScope.outboxOwnerField: '1',
      };
      expect(await JourneyAccountScope.releaseOutbox(row), {'a': 1});
      await scope.claim('2');
      expect(await JourneyAccountScope.releaseOutbox(row), isNull);
    });
  });

  group('reminders', () {
    test('Android declares the scheduled notification receivers', () {
      final xml = File(
        'android/app/src/main/AndroidManifest.xml',
      ).readAsStringSync();
      expect(xml, contains('ScheduledNotificationReceiver'));
      expect(xml, contains('ScheduledNotificationBootReceiver'));
      expect(xml, contains('RECEIVE_BOOT_COMPLETED'));
    });

    test('the device zone matches its offset', () {
      ensureDeviceTimezone();
      final zone = matchDeviceTimezone(
        DateTime(2027),
        offsetAt: (_) => const Duration(hours: 1),
      );
      expect(zone.name, 'Africa/Lagos');
    });

    testWidgets('allowing alerts in settings schedules on resume', (t) async {
      final rig = await Rig.create(
        at: JourneyStep.home,
        progress: _guest,
        prefs: {
          NotificationPermissionService.decisionKey: 'denied',
          NotificationPermissionService.slotKey: 18 * 60,
        },
      );
      await rig.pump(t, home: const JourneyFrame(child: PlanSettingsScreen()));
      expect(key('reminder-settings'), findsOneWidget);
      rig.reminders.allowedInSettings = true;
      await rig.controller.catchUp();
      await t.pumpAndSettle();
      expect(rig.reminders.hour, 18);
      expect(rig.reminders.asked, 0);
      expect(key('reminder-settings'), findsNothing);
      expect(rig.prefs.getBool('reminders_enabled'), isTrue);
    });

    testWidgets('returning to the app rechecks permission', (t) async {
      final rig = await Rig.create(
        at: JourneyStep.home,
        progress: _guest,
        prefs: {
          NotificationPermissionService.decisionKey: 'denied',
          NotificationPermissionService.slotKey: 18 * 60,
        },
      );
      await rig.pump(t);
      rig.reminders.allowedInSettings = true;
      for (final s in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        t.binding.handleAppLifecycleStateChanged(s);
      }
      await t.pumpAndSettle();
      expect(rig.reminders.hour, 18);
    });
  });

  test('guest events survive an app restart', () async {
    final rig = await _guestHome();
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(
          SharedPreferencesProvider(rig.prefs),
        ),
      ],
    );
    container.read(journeyTelemetryProvider)('retention_return', {'day': 1});
    container.dispose();
    expect(
      rig.prefs.getString(JourneyAccountScope.heldEventsKey),
      contains('retention_return'),
    );
  });

  group('guest home', () {
    testWidgets('offers sign-in before the first lesson', (t) async {
      final rig = await Rig.create(
        at: JourneyStep.home,
        progress: const JourneyRecord(joined: true, guest: true),
      );
      await rig.pump(t);
      await tapKey(t, 'home-sign-in');
      expect(rig.signIns, 1);
    });

    testWidgets('switches language and keeps progress', (t) async {
      final rig = await _guestHome();
      await rig.pump(t);
      await tapKey(t, 'home-language');
      await tapKey(t, 'lang-ig');
      expect(rig.profile.language, 'yo');
      await next(t);
      expect(rig.profile.language, 'ig');
      expect(rig.prefs.getString('learning_language'), 'ig');
      expect(rig.state.progress.lessons, ['yo:greeting']);
      expect(find.byType(LanguageStep), findsNothing);
    });

    screenGoldens(
      'home_menu',
      _guestHome,
      act: (t) => t.ensureVisible(key('home-sign-in')),
    );
    screenGoldens(
      'switch_language',
      _guestHome,
      home: const JourneyFrame(child: LanguageStep(switching: true)),
    );
  });

  test('plan edits made offline are delivered later', () async {
    final rig = await _signedIn();
    rig.link.mergeWorks = false;
    final c = await rig.boot();
    await c.commitEdits();
    await _drain(c);
    rig.link.mergeWorks = true;
    await (await rig.boot()).catchUp();
    expect(rig.link.merged, hasLength(1));
  });

  test('a guest avatar reaches the account once', () async {
    final rig = await Rig.create(
      at: JourneyStep.avatar,
      progress: const JourneyRecord(
        joined: true,
        guest: true,
        lessons: ['yo:greeting', 'yo:family'],
      ),
    );
    final c = await rig.boot();
    c.avatarAnswered(created: true);
    await _drain(c);
    rig
      ..avatarUploadWorks = false
      ..link.isSignedIn = true;
    await c.mergeIntoAccount();
    await _drain(c);
    expect(rig.avatarUploads, 0);
    rig.avatarUploadWorks = true;
    await c.catchUp();
    await c.catchUp();
    expect(rig.avatarUploads, 1);
  });
}
