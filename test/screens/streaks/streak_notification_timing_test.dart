import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/providers/firebase_messaging_provider.dart';
import 'package:lingafriq/providers/notification_provider.dart';
import 'package:lingafriq/screens/settings/reminder_settings_screen.dart';
import 'package:lingafriq/screens/tabs_view/home/home_tab_material3.dart'
    show ageTierStatusProvider;
import 'package:timezone/data/latest.dart' as tz_data;

class _StubNotificationNotifier extends NotificationNotifier {
  _StubNotificationNotifier({this.initiallyEnabled = false});

  final bool initiallyEnabled;
  final List<bool> masterCalls = <bool>[];

  @override
  NotificationState build() {
    return NotificationState(
      studyRemindersEnabled: initiallyEnabled,
      streakRemindersEnabled: true,
      dailyGoalRemindersEnabled: true,
      achievementAlertsEnabled: true,
      reminderTime: const Time(9, 0),
      timezone: 'UTC',
      hasCustomWindow: false,
    );
  }

  @override
  Future<void> setStudyRemindersEnabled(bool enabled) async {
    masterCalls.add(enabled);
    state = state.copyWith(studyRemindersEnabled: enabled);
  }
}

String _read(String path) => File(path).readAsStringSync();

String _methodBody(String source, String signature) {
  final start = source.indexOf(signature);
  expect(start, greaterThanOrEqualTo(0), reason: 'missing $signature');
  final open = source.indexOf('{', start);
  expect(open, greaterThan(start), reason: 'missing body for $signature');
  var depth = 0;
  for (var i = open; i < source.length; i++) {
    final ch = source[i];
    if (ch == '{') depth++;
    if (ch == '}') {
      depth--;
      if (depth == 0) return source.substring(open, i + 1);
    }
  }
  fail('unclosed body for $signature');
}

Future<void> _pumpReminderSettings(
  WidgetTester tester, {
  required _StubNotificationNotifier notifier,
  required Future<bool> Function() requestPermission,
  Future<bool> Function()? permissionStatus,
}) async {
  await tester.binding.setSurfaceSize(const Size(390, 844));
  await ScreenUtil.ensureScreenSize();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        notificationProvider.overrideWith(() => notifier),
        ageTierStatusProvider.overrideWith((ref) async => null),
        reminderPermissionProvider.overrideWith(
          (ref) => (permissionStatus ?? () async => true)(),
        ),
        reminderOnlineProvider.overrideWith((ref) async => true),
        reminderRequestPermissionProvider.overrideWithValue(requestPermission),
      ],
      child: ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, _) => const MaterialApp(home: ReminderSettingsScreen()),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(tz_data.initializeTimeZones);

  test('opening main tabs still starts FCM without a permission prompt', () {
    final tabs = _read('lib/screens/tabs_view/tabs_view.dart');
    final tabsM3 = _read('lib/screens/tabs_view/tabs_view_material3.dart');
    expect(tabs, contains('initFCM()'));
    expect(tabsM3, contains('initFCM()'));
    expect(tabs, isNot(contains('requestPermission')));
    expect(tabsM3, isNot(contains('requestPermission')));
    expect(tabs, isNot(contains('requestNotificationPermission')));
    expect(tabsM3, isNot(contains('requestNotificationPermission')));
  });

  test('initFCM registers listeners and does not request permission', () {
    final source = _read('lib/providers/firebase_messaging_provider.dart');
    final initBody = _methodBody(source, 'Future<void> initFCM()');
    expect(initBody, isNot(contains('requestPermission')));
    expect(initBody, contains('onMessageOpenedApp'));
    expect(initBody, contains('getInitialMessage'));
    expect(initBody, contains('getToken()'));
  });

  test('permission is requested only through the explicit reminder API', () {
    final source = _read('lib/providers/firebase_messaging_provider.dart');
    final requestBody = _methodBody(
      source,
      'Future<bool> requestNotificationPermission()',
    );
    expect(requestBody, contains('messaging.requestPermission()'));
    expect(requestBody, contains('return false'));
    expect(
      FirebaseMessagingProvider.isNotificationPermissionGranted(
        AuthorizationStatus.authorized,
      ),
      isTrue,
    );
    expect(
      FirebaseMessagingProvider.isNotificationPermissionGranted(
        AuthorizationStatus.provisional,
      ),
      isTrue,
    );
    expect(
      FirebaseMessagingProvider.isNotificationPermissionGranted(
        AuthorizationStatus.denied,
      ),
      isFalse,
    );
    expect(
      FirebaseMessagingProvider.isNotificationPermissionGranted(
        AuthorizationStatus.notDetermined,
      ),
      isFalse,
    );
  });

  test('onboarding asks only after the learner turns reminders on', () {
    final source = _read(
      'lib/screens/onboarding/unified/notifications_step.dart',
    );
    expect(source, contains('if (enable)'));
    expect(source, contains('requestNotificationPermission()'));
    expect(source, isNot(contains('?.requestPermission()')));
    expect(source, contains("prefs.setBool('reminders_enabled', remindersOn)"));
    final enableBlockStart = source.indexOf('if (enable)');
    final requestAt = source.indexOf('requestNotificationPermission()');
    expect(requestAt, greaterThan(enableBlockStart));
  });

  testWidgets(
    'turning reminders on asks for permission and enables when granted',
    (tester) async {
      var requests = 0;
      final notifier = _StubNotificationNotifier();
      await _pumpReminderSettings(
        tester,
        notifier: notifier,
        requestPermission: () async {
          requests++;
          return true;
        },
      );

      expect(find.byKey(const Key('rm-preview-time')), findsNothing);
      await tester.tap(find.byKey(const Key('rm-master')));
      await tester.pumpAndSettle();

      expect(requests, 1);
      expect(notifier.masterCalls, <bool>[true]);
      expect(notifier.state.studyRemindersEnabled, isTrue);
      expect(find.byKey(const Key('rm-preview-time')), findsOneWidget);
    },
  );

  testWidgets(
    'denied permission leaves reminders off and does not claim they are on',
    (tester) async {
      var requests = 0;
      final notifier = _StubNotificationNotifier();
      await _pumpReminderSettings(
        tester,
        notifier: notifier,
        permissionStatus: () async => false,
        requestPermission: () async {
          requests++;
          return false;
        },
      );

      await tester.tap(find.byKey(const Key('rm-master')));
      await tester.pumpAndSettle();

      expect(requests, 1);
      expect(notifier.masterCalls, <bool>[false]);
      expect(notifier.state.studyRemindersEnabled, isFalse);
      expect(find.byKey(const Key('rm-preview-time')), findsNothing);
      expect(
        find.text(
          'Reminders are off. Turn them on to get one gentle nudge a day.',
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('rm-blocked')), findsOneWidget);
    },
  );

  testWidgets('turning reminders off does not ask for permission', (
    tester,
  ) async {
    var requests = 0;
    final notifier = _StubNotificationNotifier(initiallyEnabled: true);
    await _pumpReminderSettings(
      tester,
      notifier: notifier,
      requestPermission: () async {
        requests++;
        return true;
      },
    );

    await tester.tap(find.byKey(const Key('rm-master')));
    await tester.pumpAndSettle();

    expect(requests, 0);
    expect(notifier.masterCalls, <bool>[false]);
    expect(notifier.state.studyRemindersEnabled, isFalse);
    expect(find.byKey(const Key('rm-preview-time')), findsNothing);
  });
}
