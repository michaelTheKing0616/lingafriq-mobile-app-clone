import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/games/animation/rive_game_guide.dart';
import 'package:lingafriq/models/profile_model.dart';
import 'package:lingafriq/providers/api_provider.dart';
import 'package:lingafriq/providers/dio_provider.dart';
import 'package:lingafriq/providers/shared_preferences_provider.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/services/rive_gamification_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Adapter implements HttpClientAdapter {
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return ResponseBody.fromString(
      jsonEncode({'emotion': 'idle', 'confidence': 0.5}),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _Controller extends Fake implements RiveGameGuideController {
  @override
  void setEmotion(GuideEmotion emotion) {}
  @override
  void setConfidence(double confidence) {}
  @override
  void celebrate() {}
}

class _User extends UserProvider {
  @override
  ProfileModel? build() => ProfileModel(
        id: 42,
        email: 'rive@example.com',
        username: 'rive',
        first_name: 'Rive',
        last_name: 'User',
        is_current_user: true,
        rank: null,
        nationality: 'Nigerian',
        agree_to_privacy_terms: true,
        avatar: null,
        completed_point: null,
      );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ProviderContainer container;
  late _Adapter adapter;

  Future<void> setup(Map<String, Object> values) async {
    SharedPreferences.setMockInitialValues(values);
    final prefs = await SharedPreferences.getInstance();
    container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(SharedPreferencesProvider(prefs)),
        userProvider.overrideWith(_User.new),
      ],
    );
    adapter = _Adapter();
    container.read(client).httpClientAdapter = adapter;
  }

  tearDown(() async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    container.dispose();
  });

  test('Rive gamification reads and writes use the main authenticated client', () async {
    await setup({});
    container.read(apiProvider.notifier).token = 'current-token';

    final service = container.read(riveGamificationServiceProvider);
    service.setController(_Controller());
    for (var i = 0; i < 100 && !adapter.requests.any((r) => r.uri.path == '/api/v1/polie/rive-state'); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    service.reactToLevelUp(newLevel: 2);
    for (var i = 0; i < 100 && adapter.requests.where((r) => r.uri.path == '/api/v1/polie/rive-state').length < 2; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }

    final riveRequests = adapter.requests.where((r) => r.uri.path == '/api/v1/polie/rive-state').toList();
    expect(riveRequests.map((r) => r.method), ['GET', 'POST']);
    for (final request in riveRequests) {
      expect(request.uri.path, '/api/v1/polie/rive-state');
      expect(request.headers['Authorization'], 'Bearer current-token');
    }

    container.read(apiProvider.notifier).token = 'refreshed-token';
    await container.read(riveStateServiceProvider).getState(userId: '42');
    expect(adapter.requests.last.headers['Authorization'], 'Bearer refreshed-token');
  });

  test('Rive requests restore the stored token after a restart', () async {
    await setup({'auth_token': 'stored-token', 'refresh_token': 'stored-refresh'});
    final service = container.read(riveStateServiceProvider);

    expect(await service.saveState(userId: '42', emotion: 'idle', confidence: 0.5), isTrue);
    expect(await service.getState(userId: '42'), isNotNull);
    expect(adapter.requests, hasLength(2));
    for (final request in adapter.requests) {
      expect(request.headers['Authorization'], 'Bearer stored-token');
    }
  });

  test('Rive requests do not invent credentials when signed out', () async {
    await setup({});
    await container.read(riveStateServiceProvider).getState(userId: '42');
    expect(adapter.requests.single.headers.containsKey('Authorization'), isFalse);
  });
}
