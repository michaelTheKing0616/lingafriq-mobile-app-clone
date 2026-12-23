import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/providers/dio_provider.dart';
import 'package:lingafriq/providers/persona_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String _providersPath = 'lib/providers/persona_providers.dart';

class _RecordingAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = <RequestOptions>[];
  final List<Map<String, dynamic>> bodies = <Map<String, dynamic>>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    Map<String, dynamic> body = <String, dynamic>{};
    if (requestStream != null) {
      final List<int> bytes = await requestStream.fold<List<int>>(
        <int>[],
        (List<int> previous, List<int> chunk) => previous..addAll(chunk),
      );
      if (bytes.isNotEmpty) {
        final Object? decoded = jsonDecode(utf8.decode(bytes));
        if (decoded is Map<String, dynamic>) {
          body = decoded;
        } else if (decoded is Map) {
          body = decoded.map(
            (Object? key, Object? value) => MapEntry(key.toString(), value),
          );
        }
      }
    }
    bodies.add(body);

    final String path = '${options.path} ${options.uri.path}';
    if (path.contains('/api/ai/persona/availability/')) {
      return _json('{"ok":true,"available":true,"scope":null}');
    }
    if (path.contains('/api/ai/persona/knowledge-horizon')) {
      return _json(
        '{"ok":true,"references_post_death_events":false,'
        '"in_character_reply_ok":true,"epistemic_status":"documented",'
        '"reasoning":"fixture","confidence":0.9,'
        '"requires_curiosity_reply":false}',
      );
    }
    if (path.contains('/api/ai/persona/cognition/turn')) {
      return _json(
        '{"ok":true,"persona_reply":"Fixture persona reply.",'
        '"epistemic_status":"documented","confidence":0.9,'
        '"language_feedback":[],"historical_citations":[],'
        '"emotion_tone":"calm","critique_passed":true,"critique_issues":[]}',
      );
    }
    return ResponseBody.fromString('{}', 404);
  }

  ResponseBody _json(String payload) {
    return ResponseBody.fromString(
      payload,
      200,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}

  List<Map<String, dynamic>> cognitionTurnBodies() {
    final List<Map<String, dynamic>> turns = <Map<String, dynamic>>[];
    for (var i = 0; i < requests.length; i++) {
      final String path = '${requests[i].path} ${requests[i].uri.path}';
      if (path.contains('/api/ai/persona/cognition/turn')) {
        turns.add(bodies[i]);
      }
    }
    return turns;
  }
}

Future<({ProviderContainer container, _RecordingAdapter adapter})>
    _readyPersonaChat() async {
  final Dio dio = Dio(BaseOptions(baseUrl: 'https://fixture.test'));
  final _RecordingAdapter adapter = _RecordingAdapter();
  dio.httpClientAdapter = adapter;

  final ProviderContainer container = ProviderContainer(
    overrides: [
      client.overrideWithValue(dio),
    ],
  );

  final PersonaChatNotifier notifier =
      container.read(personaChatProvider.notifier);
  await notifier.setPersona('mandela_nelson');
  return (container: container, adapter: adapter);
}

Future<void> _waitForSpeech(ProviderContainer container) async {
  for (var i = 0; i < 20; i++) {
    if (!container.read(personaChatProvider).isSpeaking) {
      return;
    }
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('persona sendMessage source does not invent en or anonymous', () {
    final String source = File(_providersPath).readAsStringSync();
    expect(source, isNot(contains("languageCode ?? 'en'")));
    expect(source, isNot(contains('languageCode ?? "en"')));
    expect(source, isNot(contains("learnerId ?? 'anonymous'")));
    expect(source, isNot(contains('learnerId ?? "anonymous"')));
  });

  test('missing language does not call the persona engine as en', () async {
    final ready = await _readyPersonaChat();
    final PersonaChatNotifier notifier =
        ready.container.read(personaChatProvider.notifier);

    final result = await notifier.sendMessage(
      'Sawubona',
      learnerId: 'learner-42',
    );

    expect(result, isNull);
    expect(ready.adapter.cognitionTurnBodies(), isEmpty);
    expect(
      ready.adapter.bodies.any((Map<String, dynamic> body) {
        return body['language_code'] == 'en';
      }),
      isFalse,
    );
    expect(ready.container.read(personaChatProvider).messages, isEmpty);

    ready.container.dispose();
  });

  test('blank language does not call the persona engine as en', () async {
    final ready = await _readyPersonaChat();
    final PersonaChatNotifier notifier =
        ready.container.read(personaChatProvider.notifier);

    final result = await notifier.sendMessage(
      'Sawubona',
      learnerId: 'learner-42',
      languageCode: '   ',
    );

    expect(result, isNull);
    expect(ready.adapter.cognitionTurnBodies(), isEmpty);

    ready.container.dispose();
  });

  test('stored en still sends as en', () async {
    final ready = await _readyPersonaChat();
    final PersonaChatNotifier notifier =
        ready.container.read(personaChatProvider.notifier);

    final result = await notifier.sendMessage(
      'Hello',
      learnerId: 'learner-en',
      languageCode: 'en',
    );

    expect(result, isNotNull);
    final List<Map<String, dynamic>> turns = ready.adapter.cognitionTurnBodies();
    expect(turns, isNotEmpty);
    expect(turns.single['language_code'], 'en');
    await _waitForSpeech(ready.container);

    ready.container.dispose();
  });

  test('stored yo still sends as yo', () async {
    final ready = await _readyPersonaChat();
    final PersonaChatNotifier notifier =
        ready.container.read(personaChatProvider.notifier);

    final result = await notifier.sendMessage(
      'Bawo ni',
      learnerId: 'learner-yo',
      languageCode: 'yo',
    );

    expect(result, isNotNull);
    final List<Map<String, dynamic>> turns = ready.adapter.cognitionTurnBodies();
    expect(turns, isNotEmpty);
    expect(turns.single['language_code'], 'yo');
    await _waitForSpeech(ready.container);

    ready.container.dispose();
  });

  test('missing learner id is not stored as anonymous', () async {
    final ready = await _readyPersonaChat();
    final PersonaChatNotifier notifier =
        ready.container.read(personaChatProvider.notifier);

    final result = await notifier.sendMessage(
      'Hello',
      languageCode: 'yo',
    );

    expect(result, isNull);
    expect(ready.adapter.cognitionTurnBodies(), isEmpty);

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    expect(
      prefs.getKeys().any((String key) => key.contains('anonymous')),
      isFalse,
    );

    ready.container.dispose();
  });
}
