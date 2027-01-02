import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/learning/reminders/reminder_policy.dart';
import 'package:lingafriq/providers/dio_provider.dart' show client;
import 'package:lingafriq/providers/firebase_messaging_provider.dart';
import 'package:lingafriq/providers/notification_provider.dart';
import 'package:lingafriq/providers/shared_preferences_provider.dart';
import 'package:lingafriq/services/device_timezone.dart';
import 'package:lingafriq/services/journey_platform.dart'
    show guardJourneyGuestRequests;
import 'package:lingafriq/utils/structured_logger.dart';
import 'package:permission_handler/permission_handler.dart'
    show openAppSettings;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;

const String _logTag = 'reminder_permission';
const int _minutesPerHour = 60;

/// The learner's answer to the reminder ask (P3-084).
enum ReminderDecision { unasked, granted, denied, declined }

/// Wall-clock time of the daily reminder.
typedef ReminderSlot = ({int hour, int minute});

/// System notification access and scheduling.
abstract class ReminderGateway {
  /// Shows the system prompt. True only when permission is granted.
  Future<bool> requestPermission();

  /// Schedules one daily reminder. Throws when it cannot be scheduled.
  Future<void> schedule(int hour, int minute);

  /// Opens system settings. Throws when they cannot be opened.
  Future<void> openSettings();
}

/// A gateway that can read the permission without prompting.
abstract class ReminderStatusReader {
  Future<bool> isAllowed();
}

/// Owns the reminder decision, the chosen slot and the in-app fallback.
class NotificationPermissionService {
  NotificationPermissionService(this._prefs, this._gateway, {this.isAllowed});

  /// Reads the system permission without prompting.
  final Future<bool> Function()? isAllowed;

  static const String decisionKey = 'reminder_decision';
  static const String slotKey = 'reminder_slot_minute';
  static const String unscheduledKey = 'reminder_unscheduled';

  final SharedPreferences _prefs;
  final ReminderGateway _gateway;
  Future<ReminderDecision>? _enabling;

  ReminderDecision get decision {
    final stored = _prefs.get(decisionKey);
    for (final value in ReminderDecision.values) {
      if (value.name == stored) return value;
    }
    return ReminderDecision.unasked;
  }

  /// The stored slot, or null before the learner answered.
  ReminderSlot? get slot {
    final stored = _prefs.get(slotKey);
    if (stored is! int ||
        stored < 0 ||
        stored >= ReminderPolicy.minutesPerDay) {
      return null;
    }
    return _slotOf(_allowedMinute(stored));
  }

  /// Moves a time inside quiet hours to the end of the quiet window, the
  /// same rule [ReminderPolicy.nextReminderSlot] applies.
  static ReminderSlot allowedSlot(int hour, int minute) {
    RangeError.checkValueInInterval(hour, 0, 23, 'hour');
    RangeError.checkValueInInterval(minute, 0, 59, 'minute');
    return _slotOf(_allowedMinute(hour * _minutesPerHour + minute));
  }

  /// Asks for permission once and schedules the reminder.
  ///
  /// After a denial this never prompts again and returns
  /// [ReminderDecision.denied]. When permission is granted but scheduling
  /// fails, the result is still granted and [inAppReminderDue] takes over.
  Future<ReminderDecision> enable(int hour, int minute) {
    final chosen = allowedSlot(hour, minute);
    return _enabling ??= _enable(chosen).whenComplete(() => _enabling = null);
  }

  /// Keeps the slot for in-app reminders without asking the system.
  /// An earlier system denial stays recorded.
  Future<void> decline(int hour, int minute) async {
    await _storeSlot(allowedSlot(hour, minute));
    if (decision == ReminderDecision.denied) return;
    await _storeDecision(ReminderDecision.declined);
  }

  /// Whether to show the in-app reminder at [now].
  ///
  /// True when no system reminder is active, the slot has passed today,
  /// [now] is outside quiet hours and no lesson was finished today.
  bool inAppReminderDue(DateTime now, {DateTime? lastLesson}) {
    final chosen = slot;
    if (chosen == null || !_usesInAppReminder) return false;
    if (ReminderPolicy.inQuietAt(now)) return false;
    if (_minuteOf(now.hour, now.minute) <
        _minuteOf(chosen.hour, chosen.minute)) {
      return false;
    }
    if (lastLesson == null) return true;
    final last = now.isUtc ? lastLesson.toUtc() : lastLesson.toLocal();
    final sameDay =
        last.year == now.year && last.month == now.month && last.day == now.day;
    return !sameDay && last.isBefore(now);
  }

  Future<void> openSettings() => _gateway.openSettings();

  /// Picks up permission the learner granted in system settings after a
  /// denial, and retries a reminder that could not be scheduled.
  /// True when the decision or the schedule changed. Never throws.
  Future<bool> recheck() async {
    final chosen = slot;
    final before = decision;
    final waiting =
        before == ReminderDecision.denied ||
        (before == ReminderDecision.granted && _usesInAppReminder);
    if (chosen == null || !waiting || isAllowed == null) return false;
    try {
      if (!await isAllowed!()) return false;
      await _storeDecision(ReminderDecision.granted);
      await enable(chosen.hour, chosen.minute);
      return before != decision || !_usesInAppReminder;
    } catch (error) {
      logger.warn('reminder not rechecked', tag: _logTag, error: error);
      return false;
    }
  }

  bool get _usesInAppReminder => switch (decision) {
    ReminderDecision.unasked => false,
    ReminderDecision.denied || ReminderDecision.declined => true,
    ReminderDecision.granted => _prefs.get(unscheduledKey) == true,
  };

  Future<ReminderDecision> _enable(ReminderSlot chosen) async {
    await _storeSlot(chosen);
    final current = decision;
    if (current == ReminderDecision.denied) return current;
    if (current != ReminderDecision.granted) {
      var granted = false;
      try {
        granted = await _gateway.requestPermission();
      } catch (error) {
        logger.warn('permission request failed', tag: _logTag, error: error);
        granted = false;
      }
      if (!granted) {
        await _storeDecision(ReminderDecision.denied);
        return ReminderDecision.denied;
      }
      await _storeDecision(ReminderDecision.granted);
    }
    var scheduled = true;
    try {
      await _gateway.schedule(chosen.hour, chosen.minute);
    } catch (error) {
      logger.warn('reminder not scheduled', tag: _logTag, error: error);
      scheduled = false;
    }
    await _store(_prefs.setBool(unscheduledKey, !scheduled));
    return ReminderDecision.granted;
  }

  Future<void> _storeSlot(ReminderSlot chosen) =>
      _store(_prefs.setInt(slotKey, _minuteOf(chosen.hour, chosen.minute)));

  Future<void> _storeDecision(ReminderDecision value) =>
      _store(_prefs.setString(decisionKey, value.name));

  Future<void> _store(Future<bool> write) async {
    if (!await write) throw StateError('reminder_not_saved');
  }

  static int _minuteOf(int hour, int minute) => hour * _minutesPerHour + minute;

  static int _allowedMinute(int minuteOfDay) => ReminderPolicy.nextReminderSlot(
    nowMinute: 0,
    reminderMinute: minuteOfDay,
  ).minuteOfDay;

  static ReminderSlot _slotOf(int minuteOfDay) => (
    hour: minuteOfDay ~/ _minutesPerHour,
    minute: minuteOfDay % _minutesPerHour,
  );
}

/// Production gateway over [firebaseMessagingProvider] and
/// [notificationProvider].
class AppReminderGateway implements ReminderGateway, ReminderStatusReader {
  AppReminderGateway(this._ref);

  /// Same id and channel as the study reminder in [NotificationNotifier],
  /// so the two never stack.
  static const int _studyReminderId = 0;
  static const String _channelId = 'study_reminder';
  static const String _channelName = 'Study Reminders';
  static const Duration _readyLimit = Duration(seconds: 4);

  final Ref _ref;

  static bool get _isSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  @override
  Future<bool> requestPermission() async {
    if (!_isSupported) return false;
    return _ref.read(firebaseMessagingProvider).requestNotificationPermission();
  }

  @override
  Future<bool> isAllowed() async {
    if (!_isSupported) return false;
    final messaging = _ref.read(firebaseMessagingProvider).messaging;
    if (messaging != null) {
      final settings = await messaging.getNotificationSettings();
      return FirebaseMessagingProvider.isNotificationPermissionGranted(
        settings.authorizationStatus,
      );
    }
    final plugin = FlutterLocalNotificationsPlugin();
    if (defaultTargetPlatform == TargetPlatform.android) {
      return await plugin
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >()
              ?.areNotificationsEnabled() ??
          false;
    }
    final ios = await plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()
        ?.checkPermissions();
    return ios?.isEnabled ?? false;
  }

  @override
  Future<void> schedule(int hour, int minute) async {
    if (!_isSupported) throw UnsupportedError('reminders_unsupported');
    guardJourneyGuestRequests(_ref.read(client));
    try {
      final notifier = _ref.read(notificationProvider.notifier);
      await notifier.ready.timeout(_readyLimit);
      if (!_ref.read(notificationProvider).studyRemindersEnabled) {
        await notifier.setStudyRemindersEnabled(true);
      }
      await notifier.updateReminderTime(Time(hour, minute));
    } catch (error) {
      // The notifier pushes to the server before it schedules, so a guest
      // or an offline device would otherwise get no reminder.
      logger.warn('scheduling reminder locally', tag: _logTag, error: error);
      await _scheduleLocally(hour, minute);
    }
  }

  @override
  Future<void> openSettings() async {
    if (!_isSupported || !await openAppSettings()) {
      throw StateError('settings_unavailable');
    }
  }

  Future<void> _scheduleLocally(int hour, int minute) async {
    final prefs = _ref.read(sharedPreferencesProvider).prefs;
    await prefs.setInt('notif_reminder_hour', hour);
    await prefs.setInt('notif_reminder_minute', minute);
    await prefs.setBool('notif_study_enabled', true);

    ensureDeviceTimezone();
    final plugin = FlutterLocalNotificationsPlugin();
    await plugin.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
    final now = DateTime.now();
    final next = ReminderPolicy.nextReminderSlot(
      nowMinute: now.hour * _minutesPerHour + now.minute,
      reminderMinute: hour * _minutesPerHour + minute,
    );
    final fireHour = next.minuteOfDay ~/ _minutesPerHour;
    final fireAt = DateTime(
      now.year,
      now.month,
      now.day + next.dayOffset,
      fireHour,
      next.minuteOfDay % _minutesPerHour,
    );
    final copy = ReminderPolicy.composeStudyReminder(
      streakDays: 0,
      localHour: fireHour,
    );
    await plugin.cancel(_studyReminderId);
    await plugin.zonedSchedule(
      _studyReminderId,
      copy.title,
      copy.body,
      tz.TZDateTime.from(fireAt, tz.local),
      const NotificationDetails(
        android: AndroidNotificationDetails(_channelId, _channelName),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }
}

/// Override in tests to swap the system notification backend.
final reminderGatewayProvider = Provider<ReminderGateway>(
  AppReminderGateway.new,
);

final notificationPermissionServiceProvider =
    Provider<NotificationPermissionService>((ref) {
      final gateway = ref.watch(reminderGatewayProvider);
      return NotificationPermissionService(
        ref.watch(sharedPreferencesProvider).prefs,
        gateway,
        isAllowed: gateway is ReminderStatusReader
            ? (gateway as ReminderStatusReader).isAllowed
            : null,
      );
    });
