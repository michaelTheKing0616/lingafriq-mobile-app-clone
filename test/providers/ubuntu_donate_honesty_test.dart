import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/models/profile_model.dart';
import 'package:lingafriq/models/user_gamification_model.dart';
import 'package:lingafriq/providers/dio_provider.dart';
import 'package:lingafriq/providers/gamification_provider.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/utils/api.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _RecordingAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return ResponseBody.fromString(
      '{"ok":true}',
      200,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

ProfileModel _learner({String? learningLanguage}) {
  return ProfileModel(
    id: 7,
    email: 'ada@example.com',
    username: 'adaobi',
    first_name: 'Adaobi',
    last_name: 'Okafor',
    is_current_user: true,
    rank: 4,
    nationality: 'NG',
    agree_to_privacy_terms: true,
    avatar: null,
    completed_point: 40,
    global_id: 'adaobi',
    level: 'A2',
    learningLanguage: learningLanguage,
    streak: 12,
  );
}

Map<String, dynamic> _requestData(RequestOptions options) {
  final Object? data = options.data;
  if (data is Map<String, dynamic>) {
    return data;
  }
  if (data is Map) {
    return Map<String, dynamic>.from(data);
  }
  if (data is String && data.isNotEmpty) {
    final Object? decoded = jsonDecode(data);
    if (decoded is Map) {
      return Map<String, dynamic>.from(decoded);
    }
  }
  return <String, dynamic>{};
}

bool _isUbuntuDonate(RequestOptions options) {
  final String path = '${options.path} ${options.uri.path}';
  return options.method.toUpperCase() == 'POST' &&
      path.contains(Api.ubuntuDonate);
}

Future<void> _waitForUbuntuStreak(ProviderContainer container) async {
  for (int attempt = 0; attempt < 50; attempt++) {
    if (container.read(gamificationProvider).gamification.ubuntuStreakActive) {
      return;
    }
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
  fail('stored Ubuntu streak did not load');
}

Future<Map<String, dynamic>> _donateAfterBrokenStreak({
  required String? learningLanguage,
}) async {
  final DateTime lastLogin = DateTime.now().subtract(const Duration(days: 3));
  SharedPreferences.setMockInitialValues(<String, Object>{
    'user_gamification': jsonEncode(
      UserGamificationModel(
        dailyStreak: 5,
        freezeLeft: 0,
        lastLogin: lastLogin,
        ubuntuStreakActive: true,
      ).toJson(),
    ),
  });

  final _RecordingAdapter adapter = _RecordingAdapter();
  final Dio dio = Dio(BaseOptions(baseUrl: 'https://example.test/'))
    ..httpClientAdapter = adapter;
  final ProviderContainer container = ProviderContainer(
    overrides: [
      client.overrideWithValue(dio),
    ],
  );
  addTearDown(container.dispose);

  container.read(gamificationProvider);
  await _waitForUbuntuStreak(container);
  container.read(userProvider.notifier).overrideUser(
        _learner(learningLanguage: learningLanguage),
      );

  await container.read(gamificationProvider.notifier).dailyCheckIn();

  final List<RequestOptions> donateRequests =
      adapter.requests.where(_isUbuntuDonate).toList();
  expect(donateRequests, isNotEmpty, reason: 'Ubuntu donation should still post');
  return _requestData(donateRequests.single);
}

void _expectNoInventedLanguage(Map<String, dynamic> payload) {
  expect(payload.containsKey('language'), isFalse);
  expect(payload.values, isNot(contains('yoruba')));
  expect(payload.values, isNot(contains('yo')));
  expect(payload.values, isNot(contains('Yoruba')));
  expect(payload.values, isNot(contains('pending')));
  expect(payload.values, isNot(contains('Classroom')));
  expect(payload.values, isNot(contains('Community classroom')));
  expect(payload.values, isNot(contains('General')));
  expect(payload.values, isNot(contains('Learner')));
  expect(payload.values, isNot(contains('User')));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('missing learningLanguage stays unlabeled and is not yoruba', () {
    final Map<String, dynamic> payload = buildUbuntuDonatePayload(
      streakBefore: 5,
      donatedLessons: 1,
      learningLanguage: null,
    );

    _expectNoInventedLanguage(payload);
    expect(payload['streakBefore'], 5);
    expect(payload['donatedLessons'], 1);
  });

  test('blank learningLanguage stays unlabeled and is not yoruba', () {
    final Map<String, dynamic> payload = buildUbuntuDonatePayload(
      streakBefore: 5,
      donatedLessons: 1,
      learningLanguage: '   ',
    );

    _expectNoInventedLanguage(payload);
  });

  test('stored hausa posts hausa', () {
    final Map<String, dynamic> payload = buildUbuntuDonatePayload(
      streakBefore: 5,
      donatedLessons: 1,
      learningLanguage: 'hausa',
    );

    expect(payload['language'], 'hausa');
  });

  test('stored yoruba still posts yoruba', () {
    final Map<String, dynamic> payload = buildUbuntuDonatePayload(
      streakBefore: 5,
      donatedLessons: 1,
      learningLanguage: 'yoruba',
    );

    expect(payload['language'], 'yoruba');
  });

  test('stored yo still posts yo', () {
    final Map<String, dynamic> payload = buildUbuntuDonatePayload(
      streakBefore: 5,
      donatedLessons: 1,
      learningLanguage: 'yo',
    );

    expect(payload['language'], 'yo');
  });

  test('missing learningLanguage does not post yoruba', () async {
    final Map<String, dynamic> payload = await _donateAfterBrokenStreak(
      learningLanguage: null,
    );

    _expectNoInventedLanguage(payload);
  });

  test('blank learningLanguage does not post yoruba', () async {
    final Map<String, dynamic> payload = await _donateAfterBrokenStreak(
      learningLanguage: '   ',
    );

    _expectNoInventedLanguage(payload);
  });

  test('stored hausa posts hausa on Ubuntu donation', () async {
    final Map<String, dynamic> payload = await _donateAfterBrokenStreak(
      learningLanguage: 'hausa',
    );

    expect(payload['language'], 'hausa');
    expect(payload['language'], isNot('yoruba'));
    expect(payload['language'], isNot('yo'));
  });

  test('stored yoruba still posts yoruba on Ubuntu donation', () async {
    final Map<String, dynamic> payload = await _donateAfterBrokenStreak(
      learningLanguage: 'yoruba',
    );

    expect(payload['language'], 'yoruba');
  });

  test('stored yo still posts yo on Ubuntu donation', () async {
    final Map<String, dynamic> payload = await _donateAfterBrokenStreak(
      learningLanguage: 'yo',
    );

    expect(payload['language'], 'yo');
  });
}
