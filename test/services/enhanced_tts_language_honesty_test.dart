import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lingafriq/models/profile_model.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/services/enhanced_tts_service.dart';

class _SeededUserProvider extends UserProvider {
  _SeededUserProvider(this._user);

  final ProfileModel? _user;

  @override
  ProfileModel? build() => _user;
}

ProfileModel _learner({String? learningLanguage}) {
  return ProfileModel(
    id: 1,
    email: 'ada@example.com',
    username: 'ada',
    first_name: 'Ada',
    last_name: 'Okeke',
    is_current_user: true,
    rank: 1,
    nationality: 'NG',
    agree_to_privacy_terms: true,
    avatar: null,
    completed_point: 0,
    learningLanguage: learningLanguage,
  );
}

class _GatewayCapture {
  final List<String> languages = <String>[];
  int calls = 0;

  MockClient get client => MockClient((request) async {
        if (request.url.path.contains('/api/ai/tts/')) {
          calls++;
          final decoded = jsonDecode(request.body);
          if (decoded is Map && decoded['language'] is String) {
            languages.add(decoded['language'] as String);
          }
        }
        return http.Response(
          jsonEncode({'code': 'voice_not_gated'}),
          503,
        );
      });
}

void _expectUnlabeledLanguage(String? language) {
  expect(language, anyOf(isNull, isEmpty));
  expect(language, isNot('English'));
  expect(language, isNot('english'));
  expect(language, isNot('Yoruba'));
  expect(language, isNot('yoruba'));
  expect(language, isNot('yo'));
  expect(language, isNot('swahili'));
  expect(language, isNot('General'));
  expect(language, isNot('Learner'));
  expect(language, isNot('User'));
  expect(language, isNot('pending'));
  expect(language, isNot('0'));
}

EnhancedTTSService _serviceWithStoredLanguage({
  required http.Client client,
  String? learningLanguage,
  bool signedIn = true,
}) {
  final container = ProviderContainer(
    overrides: [
      userProvider.overrideWith(
        () => _SeededUserProvider(
          signedIn ? _learner(learningLanguage: learningLanguage) : null,
        ),
      ),
    ],
  );
  addTearDown(container.dispose);
  final serviceProvider = Provider<EnhancedTTSService>((ref) {
    return EnhancedTTSService(ref: ref, httpClient: client);
  });
  return container.read(serviceProvider);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('EnhancedTTSService language honesty', () {
    test('missing request language does not become English', () async {
      final gateway = _GatewayCapture();
      final svc = EnhancedTTSService(httpClient: gateway.client);

      final plan = await svc.resolvePlayback(
        const EnhancedTtsSpeakRequest(
          text: 'hello',
          language: '',
          turnKind: EnhancedTtsTurnKind.dynamicAi,
        ),
      );

      expect(plan.kind, EnhancedTtsPlaybackKind.noVoice);
      expect(plan.unavailableCode, 'language_unavailable');
      expect(plan.gatewayTtsRequested, isFalse);
      expect(gateway.calls, 0);
      expect(gateway.languages, isEmpty);
    });

    test('blank request language does not become English', () async {
      final gateway = _GatewayCapture();
      final svc = EnhancedTTSService(httpClient: gateway.client);

      final plan = await svc.resolvePlayback(
        const EnhancedTtsSpeakRequest(
          text: 'hello',
          language: '   ',
          turnKind: EnhancedTtsTurnKind.dynamicAi,
        ),
      );

      expect(plan.kind, EnhancedTtsPlaybackKind.noVoice);
      expect(plan.unavailableCode, 'language_unavailable');
      expect(gateway.calls, 0);
      for (final language in gateway.languages) {
        _expectUnlabeledLanguage(language);
      }
    });

    test('missing stored user language does not become English', () async {
      final gateway = _GatewayCapture();
      final svc = _serviceWithStoredLanguage(
        client: gateway.client,
        learningLanguage: null,
      );

      final plan = await svc.resolvePlayback(
        const EnhancedTtsSpeakRequest(
          text: 'hello',
          language: '',
          turnKind: EnhancedTtsTurnKind.dynamicAi,
        ),
      );

      expect(plan.kind, EnhancedTtsPlaybackKind.noVoice);
      expect(plan.unavailableCode, 'language_unavailable');
      expect(gateway.calls, 0);
    });

    test('blank stored user language does not become English or yo', () async {
      final gateway = _GatewayCapture();
      final svc = _serviceWithStoredLanguage(
        client: gateway.client,
        learningLanguage: '   ',
      );

      final plan = await svc.resolvePlayback(
        const EnhancedTtsSpeakRequest(
          text: 'hello',
          language: '',
          turnKind: EnhancedTtsTurnKind.dynamicAi,
        ),
      );

      expect(plan.kind, EnhancedTtsPlaybackKind.noVoice);
      expect(plan.unavailableCode, 'language_unavailable');
      expect(gateway.calls, 0);
    });

    test('stored yoruba is used when request language is missing', () async {
      final gateway = _GatewayCapture();
      final svc = _serviceWithStoredLanguage(
        client: gateway.client,
        learningLanguage: 'yoruba',
      );

      await svc.resolvePlayback(
        const EnhancedTtsSpeakRequest(
          text: 'ẹ kú',
          language: '',
          turnKind: EnhancedTtsTurnKind.dynamicAi,
        ),
      );

      expect(gateway.languages, ['yoruba']);
    });

    test('stored yo is used when request language is missing', () async {
      final gateway = _GatewayCapture();
      final svc = _serviceWithStoredLanguage(
        client: gateway.client,
        learningLanguage: 'yo',
      );

      await svc.resolvePlayback(
        const EnhancedTtsSpeakRequest(
          text: 'ẹ kú',
          language: '',
          turnKind: EnhancedTtsTurnKind.dynamicAi,
        ),
      );

      expect(gateway.languages, ['yo']);
    });

    test('stored hausa is used when request language is missing', () async {
      final gateway = _GatewayCapture();
      final svc = _serviceWithStoredLanguage(
        client: gateway.client,
        learningLanguage: 'hausa',
      );

      await svc.resolvePlayback(
        const EnhancedTtsSpeakRequest(
          text: 'sannu',
          language: '',
          turnKind: EnhancedTtsTurnKind.dynamicAi,
        ),
      );

      expect(gateway.languages, ['hausa']);
    });

    test('stored English is used when request language is missing', () async {
      final gateway = _GatewayCapture();
      final svc = _serviceWithStoredLanguage(
        client: gateway.client,
        learningLanguage: 'English',
      );

      await svc.resolvePlayback(
        const EnhancedTtsSpeakRequest(
          text: 'hello',
          language: '',
          turnKind: EnhancedTtsTurnKind.dynamicAi,
        ),
      );

      expect(gateway.languages, ['English']);
    });

    test('explicit request language wins over stored language', () async {
      final gateway = _GatewayCapture();
      final svc = _serviceWithStoredLanguage(
        client: gateway.client,
        learningLanguage: 'yoruba',
      );

      await svc.resolvePlayback(
        const EnhancedTtsSpeakRequest(
          text: 'sannu',
          language: 'hausa',
          turnKind: EnhancedTtsTurnKind.dynamicAi,
        ),
      );

      expect(gateway.languages, ['hausa']);
    });

    test('speak skips invented English when language is missing', () async {
      final gateway = _GatewayCapture();
      final svc = EnhancedTTSService(httpClient: gateway.client);

      await svc.speak('hello');

      expect(gateway.calls, 0);
      expect(gateway.languages, isEmpty);
    });

    test('speak skips invented English when config language is blank', () async {
      final gateway = _GatewayCapture();
      final svc = EnhancedTTSService(httpClient: gateway.client);

      await svc.speak('hello', const TTSConfig(language: '  '));

      expect(gateway.calls, 0);
      expect(gateway.languages, isEmpty);
    });

    test('speak uses stored hausa when config language is missing', () async {
      final gateway = _GatewayCapture();
      final svc = _serviceWithStoredLanguage(
        client: gateway.client,
        learningLanguage: 'hausa',
      );

      await svc.speak('sannu');

      expect(gateway.languages, ['hausa']);
    });

    test('speak uses explicit config language over stored language', () async {
      final gateway = _GatewayCapture();
      final svc = _serviceWithStoredLanguage(
        client: gateway.client,
        learningLanguage: 'yoruba',
      );

      await svc.speak('hello', const TTSConfig(language: 'English'));

      expect(gateway.languages, ['English']);
    });

    test('human recording still plays when language is missing', () async {
      final gateway = _GatewayCapture();
      final svc = EnhancedTTSService(httpClient: gateway.client);

      final plan = await svc.resolvePlayback(
        const EnhancedTtsSpeakRequest(
          text: 'ọkọ',
          language: '',
          turnKind: EnhancedTtsTurnKind.curriculumRecorded,
          humanAudioUrl: 'https://cdn.example/native.mp3',
        ),
      );

      expect(plan.kind, EnhancedTtsPlaybackKind.playingHuman);
      expect(plan.humanAudioUrl, 'https://cdn.example/native.mp3');
      expect(plan.gatewayTtsRequested, isFalse);
      expect(gateway.calls, 0);
    });

    test('yo dynamic failure still surfaces no-voice state', () async {
      final gateway = _GatewayCapture();
      final svc = EnhancedTTSService(httpClient: gateway.client);

      final plan = await svc.resolvePlayback(
        const EnhancedTtsSpeakRequest(
          text: 'ẹ kú',
          language: 'yo',
          turnKind: EnhancedTtsTurnKind.dynamicAi,
        ),
      );

      expect(plan.kind, EnhancedTtsPlaybackKind.noVoice);
      expect(plan.showNoVoiceState, isTrue);
      expect(plan.gatewayTtsRequested, isTrue);
      expect(gateway.languages, ['yo']);
    });
  });
}
