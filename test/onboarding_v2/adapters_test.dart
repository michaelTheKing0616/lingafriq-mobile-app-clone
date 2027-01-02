import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/providers/shared_preferences_provider.dart';
import 'package:lingafriq/services/account_link_service.dart';
import 'package:lingafriq/services/journey_avatar_service.dart';
import 'package:lingafriq/services/journey_placement_source.dart';
import 'package:lingafriq/services/journey_platform.dart';
import 'package:lingafriq/services/notification_permission_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeLinkGateway implements AccountLinkGateway {
  bool signedIn = false;
  bool accepts = true;
  bool throws = false;
  final List<Map<String, Object?>> sent = [];

  @override
  bool get isSignedIn => signedIn;

  @override
  bool supports(LinkMethod m) => true;

  @override
  Future<LinkOutcome> linkWithProvider(LinkMethod m) async =>
      LinkOutcome.linked;

  @override
  Future<LinkOutcome> sendEmailLink(String email) async => LinkOutcome.linkSent;

  @override
  Future<LinkOutcome> verifyEmailLink(String token) async => LinkOutcome.linked;

  @override
  Future<LinkOutcome> signInWithPasskey() async => LinkOutcome.linked;

  @override
  Future<LinkOutcome> addPasskey() async => LinkOutcome.linked;

  @override
  Future<bool> merge(Map<String, Object?> payload) async {
    sent.add(payload);
    if (throws) throw StateError('merge');
    return accepts;
  }
}

class _FakeReminderGateway implements ReminderGateway {
  bool grants = true;
  bool scheduleFails = false;
  int prompts = 0;
  int settingsOpened = 0;
  final List<ReminderSlot> scheduled = [];

  @override
  Future<bool> requestPermission() async {
    prompts++;
    return grants;
  }

  @override
  Future<void> schedule(int hour, int minute) async {
    if (scheduleFails) throw StateError('schedule');
    scheduled.add((hour: hour, minute: minute));
  }

  @override
  Future<void> openSettings() async => settingsOpened++;
}

class _UnauthorizedAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => ResponseBody.fromString('', 401);

  @override
  void close({bool force = false}) {}
}

void main() {
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  group('AccountLinkService', () {
    late _FakeLinkGateway gateway;
    late DateTime now;
    late AccountLinkService service;

    setUp(() {
      gateway = _FakeLinkGateway();
      now = DateTime(2027, 1, 2, 10);
      service = AccountLinkService(prefs, gateway, now: () => now);
    });

    test('waits for the first finished lesson', () {
      expect(service.shouldPrompt(completedLessons: 0), isFalse);
      expect(service.shouldPrompt(completedLessons: 1), isTrue);
    });

    test('does not prompt a signed-in learner', () {
      gateway.signedIn = true;
      expect(service.shouldPrompt(completedLessons: 3), isFalse);
    });

    test('prompts at most once a day after a decline', () async {
      await service.decline();
      now = now.add(const Duration(hours: 23));
      expect(service.shouldPrompt(completedLessons: 2), isFalse);
      now = now.add(const Duration(hours: 1));
      expect(service.shouldPrompt(completedLessons: 2), isTrue);
      await service.markPrompted();
      expect(service.shouldPrompt(completedLessons: 2), isFalse);
    });

    test('keeps a failed merge and clears it after a retry', () async {
      gateway.accepts = false;
      final payload = <String, Object?>{
        'learning_language': 'yo',
        'learning_reasons': ['family'],
      };
      expect(await service.mergeProgress(payload), isFalse);
      expect(service.hasPendingMerge, isTrue);

      gateway.accepts = true;
      expect(await service.retryMerge(), isTrue);
      expect(service.hasPendingMerge, isFalse);
      expect(gateway.sent.last, payload);
    });

    test('treats a thrown merge error as a failure', () async {
      gateway.throws = true;
      expect(await service.mergeProgress({'lessons': 1}), isFalse);
      expect(service.hasPendingMerge, isTrue);
    });

    test('retry with nothing pending succeeds without a request', () async {
      expect(await service.retryMerge(), isTrue);
      expect(gateway.sent, isEmpty);
    });

    test('maps a connection error to offline', () {
      final error = DioException.connectionError(
        requestOptions: RequestOptions(path: 'auth'),
        reason: 'down',
      );
      expect(linkOutcomeForError(error), LinkOutcome.offline);
    });

    test('provider uses the overridden gateway', () {
      final container = ProviderContainer.test(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(
            SharedPreferencesProvider(prefs),
          ),
          accountLinkGatewayProvider.overrideWithValue(gateway),
        ],
      );
      expect(container.read(accountLinkServiceProvider).gateway, gateway);
    });
  });

  group('NotificationPermissionService', () {
    late _FakeReminderGateway gateway;
    late NotificationPermissionService service;

    setUp(() {
      gateway = _FakeReminderGateway();
      service = NotificationPermissionService(prefs, gateway);
    });

    test('starts unasked with no slot and no in-app reminder', () {
      expect(service.decision, ReminderDecision.unasked);
      expect(service.slot, isNull);
      expect(service.inAppReminderDue(DateTime(2027, 1, 2, 20)), isFalse);
    });

    test('schedules once granted and skips the in-app reminder', () async {
      expect(await service.enable(18, 30), ReminderDecision.granted);
      expect(gateway.scheduled, [(hour: 18, minute: 30)]);
      expect(service.slot, (hour: 18, minute: 30));
      expect(service.inAppReminderDue(DateTime(2027, 1, 2, 20)), isFalse);
    });

    test('never prompts again after a denial', () async {
      gateway.grants = false;
      expect(await service.enable(18, 0), ReminderDecision.denied);
      await service.decline(18, 0);
      gateway.grants = true;
      final reopened = NotificationPermissionService(prefs, gateway);
      expect(await reopened.enable(19, 0), ReminderDecision.denied);
      expect(gateway.prompts, 1);
      expect(gateway.scheduled, isEmpty);
      await reopened.openSettings();
      expect(gateway.settingsOpened, 1);
    });

    test('a double tap prompts once', () async {
      await Future.wait([service.enable(18, 0), service.enable(18, 0)]);
      expect(gateway.prompts, 1);
    });

    test('moves a quiet-hours slot to the morning', () async {
      await service.enable(23, 15);
      expect(gateway.scheduled, [(hour: 7, minute: 0)]);
    });

    test('in-app reminder is due after the slot without a lesson', () async {
      await service.decline(18, 0);
      expect(service.decision, ReminderDecision.declined);
      expect(gateway.prompts, 0);
      expect(service.inAppReminderDue(DateTime(2027, 1, 2, 17, 59)), isFalse);
      final evening = DateTime(2027, 1, 2, 18, 5);
      expect(service.inAppReminderDue(evening), isTrue);
      expect(
        service.inAppReminderDue(evening, lastLesson: DateTime(2027, 1, 1, 9)),
        isTrue,
      );
      expect(
        service.inAppReminderDue(evening, lastLesson: DateTime(2027, 1, 2, 9)),
        isFalse,
      );
      expect(service.inAppReminderDue(DateTime(2027, 1, 2, 22, 30)), isFalse);
    });

    test('falls back to in-app when scheduling fails', () async {
      gateway.scheduleFails = true;
      expect(await service.enable(18, 0), ReminderDecision.granted);
      expect(service.inAppReminderDue(DateTime(2027, 1, 2, 19)), isTrue);
    });
  });

  group('PrefsJourneyAvatarStore', () {
    test('writes the shared pref and notifies', () async {
      final seen = <UserAvatarConfig>[];
      final store = PrefsJourneyAvatarStore(prefs, onSaved: seen.add);
      const config = UserAvatarConfig(skinTone: 2, outfit: 3);
      expect(await store.save(config), isTrue);
      expect(
        jsonDecode(prefs.getString('user_avatar_config')!),
        config.toJson(),
      );
      expect(seen, [config]);
      expect(store.load().outfit, 3);
    });

    test('keeps the previous avatar when saving fails', () async {
      final store = PrefsJourneyAvatarStore(
        prefs,
        onSaved: (_) => throw StateError('avatar'),
      );
      expect(await store.save(const UserAvatarConfig(skinTone: 4)), isFalse);
      expect(store.load().skinTone, 0);
    });
  });

  group('placement source', () {
    Map<String, Object?> row(Map<String, Object?> extra) => {
      'id': 'q-a',
      'reviewed': true,
      'calibrated': true,
      'a': 1.2,
      'b': -1.0,
      'prompt': 'Pick the greeting',
      'options': ['one', 'two'],
      'correctIndex': 1,
      ...extra,
    };

    test('keeps reviewed calibrated rows and normalizes them', () {
      final items = normalizeJourneyPlacementItems({
        'data': {
          'questions': [
            row({'skill': 'vocab', 'level': 'b1'}),
            row({'id': 'q-b', 'skill': 'speaking'}),
            row({'id': 'q-c', 'calibrated': false}),
            row({'id': 'q-d', 'skill': 'listening'}),
          ],
        },
      }, language: 'yo');
      expect(items, hasLength(2));
      expect(items.first, {
        'id': 'q-a',
        'skill': 'reading',
        'prompt': 'Pick the greeting',
        'options': ['one', 'two'],
        'answer': 1,
        'a': 1.2,
        'b': -1.0,
        'audio': null,
        'level': 'B1',
      });
      expect(items.last['answer'], -1);
      expect(items.last['level'], 'A2');
    });

    test('returns an empty list on failure', () async {
      final source = ApiJourneyPlacementSource(
        (_) async => throw StateError('down'),
      );
      expect(await source.load('yo'), isEmpty);
    });
  });

  test('guest 401 skips the logout handler but still fails', () async {
    var logouts = 0;
    final dio = Dio(BaseOptions(baseUrl: 'https://api.invalid/'))
      ..httpClientAdapter = _UnauthorizedAdapter()
      ..interceptors.add(
        InterceptorsWrapper(
          onError: (error, handler) {
            logouts++;
            handler.next(error);
          },
        ),
      );
    guardJourneyGuestRequests(dio);
    await expectLater(
      dio.post<dynamic>('https://api.invalid/api/onboarding/save/'),
      throwsA(isA<DioException>()),
    );
    expect(logouts, 0);
    await expectLater(
      dio.get<dynamic>(
        '/notifications',
        options: Options(headers: {'Authorization': 'Bearer t'}),
      ),
      throwsA(isA<DioException>()),
    );
    expect(logouts, 1);
  });
}
