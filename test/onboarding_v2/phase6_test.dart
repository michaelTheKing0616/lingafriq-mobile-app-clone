import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/screens/onboarding/steps/plan_settings_screen.dart';
import 'package:lingafriq/services/account_link_service.dart';
import 'package:lingafriq/services/notification_permission_service.dart';

import 'harness.dart';

final _one = JourneyRecord(
  lessons: const ['yo:greeting'],
  lastLessonAt: DateTime(2027, 1, 4, 9),
);
final _two = _one.copyWith(
  joined: true,
  guest: true,
  lessons: const ['yo:greeting', 'yo:family'],
);

Future<Rig> _at(JourneyStep s, [JourneyRecord? g]) => Rig.create(
  at: s,
  unit: 'greeting',
  progress: g ?? _one,
  profile: adult.copyWith(minutes: 10),
);

Future<void> _type(WidgetTester t, String v) async {
  await t.enterText(find.byType(EditableText), v);
  await t.pump();
}

void main() {
  setUpAll(() => loadJourneyFonts('test/onboarding_v2/phase6_test.dart'));

  group('P3-083 save progress', () {
    testWidgets('is unreachable before lesson one', (t) async {
      final rig = await _at(JourneyStep.save, const JourneyRecord());
      await rig.pump(t);
      expect(rig.step, JourneyStep.home);
    });

    testWidgets('offers four methods', (t) async {
      final rig = await _at(JourneyStep.save);
      rig.link.missing = {LinkMethod.apple};
      await rig.pump(t);
      for (final m in LinkMethod.values) {
        expect(key('link-${m.name}'), findsOneWidget);
      }
      expect(find.text('Not on this device'), findsOneWidget);
    });

    testWidgets('declining keeps progress and waits a day', (t) async {
      final rig = await _at(JourneyStep.save);
      await rig.pump(t);
      await tapKey(t, 'journey-skip');
      await rig.controller.settled;
      expect(rig.step, JourneyStep.reminder);
      expect(rig.controller.flow.offerSave, isFalse);
      expect(rig.state.progress.lessons, hasLength(1));
      rig.now = rig.now.add(const Duration(hours: 25));
      expect(rig.controller.flow.offerSave, isTrue);
    });

    testWidgets('linking merges and enters the app', (t) async {
      final rig = await _at(JourneyStep.save);
      await rig.pump(t);
      await tapKey(t, 'link-google');
      expect(rig.link.merged, hasLength(1));
      expect(rig.step, JourneyStep.reminder);
      await next(t);
      expect(rig.entered, 1);
      expect(rig.outbox.single['reminders_enabled'], isTrue);
    });

    testWidgets('a failed merge can be retried', (t) async {
      final rig = await _at(JourneyStep.save);
      rig.link.mergeWorks = false;
      await rig.pump(t);
      await tapKey(t, 'link-google');
      expect(key('merge-failed'), findsOneWidget);
      rig.link.mergeWorks = true;
      await tapKey(t, 'merge-retry');
      expect(rig.step, JourneyStep.reminder);
    });

    testWidgets('cancel and offline keep other methods open', (t) async {
      final rig = await _at(JourneyStep.save);
      rig.link.outcome = LinkOutcome.cancelled;
      await rig.pump(t);
      await tapKey(t, 'link-google');
      expect(find.textContaining('Sign-in was stopped'), findsOneWidget);
      rig.link.outcome = LinkOutcome.offline;
      await tapKey(t, 'link-apple');
      expect(find.text('The phone has no network.'), findsOneWidget);
    });

    testWidgets('email link then a new passkey', (t) async {
      final rig = await _at(JourneyStep.save);
      await rig.pump(t);
      await tapKey(t, 'link-passkey');
      await _type(t, 'nope');
      await next(t);
      expect(find.text('Check the email and type it again.'), findsOneWidget);
      await _type(t, 'ada@mail.test');
      await next(t);
      await _type(t, '123456');
      await next(t);
      await tapKey(t, 'passkey-add');
      expect(rig.step, JourneyStep.reminder);
    });
  });

  group('P3-084 reminder', () {
    testWidgets('explains before the system prompt', (t) async {
      final rig = await _at(JourneyStep.reminder);
      await rig.pump(t);
      expect(find.textContaining('One reminder a day'), findsOneWidget);
      expect(rig.reminders.asked, 0);
      await next(t);
      expect(rig.reminders.asked, 1);
      expect(rig.reminders.hour, 8);
      expect(rig.step, JourneyStep.home);
    });

    testWidgets('denial offers settings and never asks again', (t) async {
      final rig = await _at(JourneyStep.reminder);
      rig.reminders.allow = false;
      await rig.pump(t);
      await next(t);
      expect(key('reminder-denied'), findsOneWidget);
      await tapOn(t, find.text('Open phone settings'));
      expect(rig.reminders.settings, 1);
      expect(rig.controller.flow.offerReminder, isFalse);
    });

    testWidgets('without permission the reminder shows in app', (t) async {
      final rig = await Rig.create(
        at: JourneyStep.home,
        progress: _one.copyWith(
          joined: true,
          lastLessonAt: DateTime(2027, 1, 3, 9),
        ),
        prefs: {
          NotificationPermissionService.decisionKey: 'denied',
          NotificationPermissionService.slotKey: 8 * 60,
        },
      );
      await rig.pump(t);
      expect(key('in-app-reminder'), findsOneWidget);
      await rig.pump(t, home: const JourneyFrame(child: PlanSettingsScreen()));
      expect(key('reminder-settings'), findsOneWidget);
    });
  });

  group('P3-085 avatar', () {
    testWidgets('locked before lesson two', (t) async {
      final rig = await _at(JourneyStep.home, _one.copyWith(joined: true));
      await rig.pump(t);
      expect(find.text('Unlocks after lesson 2'), findsOneWidget);
      await tapKey(t, 'avatar-entry');
      expect(rig.step, JourneyStep.home);
    });

    testWidgets('skip leaves the default', (t) async {
      final rig = await _at(JourneyStep.avatar, _two);
      await rig.pump(t);
      await tapKey(t, 'skin-3');
      await tapKey(t, 'journey-skip');
      expect(rig.avatars.config.skinTone, 0);
      expect(rig.state.progress.avatarDue, isFalse);
      expect(rig.step, JourneyStep.home);
    });

    testWidgets('failure keeps the default and retry saves', (t) async {
      final rig = await _at(JourneyStep.avatar, _two);
      rig.avatars.works = false;
      await rig.pump(t);
      await tapKey(t, 'skin-3');
      await next(t);
      expect(key('avatar-failed'), findsOneWidget);
      expect(rig.avatars.config.skinTone, 0);
      rig.avatars.works = true;
      await next(t);
      expect(rig.avatars.config.skinTone, 3);
      expect(rig.state.progress.avatarChosen, isTrue);
    });
  });

  testWidgets('home opens the next lesson', (t) async {
    final rig = await _at(JourneyStep.home, _one.copyWith(joined: true));
    await rig.pump(t);
    await next(t);
    expect(rig.step, JourneyStep.lesson);
    expect(rig.state.lessonUnit, 'family');
  });

  screenGoldens('save', () => _at(JourneyStep.save));
  screenGoldens('reminder', () => _at(JourneyStep.reminder));
  screenGoldens('avatar', () => _at(JourneyStep.avatar, _two));
  screenGoldens(
    'home',
    () => _at(JourneyStep.home, _one.copyWith(joined: true, guest: true)),
  );
}
