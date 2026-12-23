import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/providers/tts_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _TtsLanguageCapture extends HttpOverrides {
  final List<String> languages = <String>[];
  int calls = 0;

  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return _CapturingHttpClient(this);
  }
}

class _CapturingHttpClient implements HttpClient {
  _CapturingHttpClient(this._capture);

  final _TtsLanguageCapture _capture;

  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) async {
    return _CapturingHttpClientRequest(_capture, method, url);
  }

  @override
  Future<HttpClientRequest> getUrl(Uri url) => openUrl('GET', url);

  @override
  Future<HttpClientRequest> postUrl(Uri url) => openUrl('POST', url);

  @override
  void close({bool force = false}) {}

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _CapturingHttpClientRequest implements HttpClientRequest {
  _CapturingHttpClientRequest(this._capture, this.method, this.uri);

  final _TtsLanguageCapture _capture;

  @override
  final String method;

  @override
  final Uri uri;

  @override
  bool followRedirects = true;

  @override
  int maxRedirects = 5;

  @override
  int contentLength = -1;

  @override
  bool persistentConnection = true;

  final BytesBuilder _body = BytesBuilder();
  final _CapturingHttpHeaders _headers = _CapturingHttpHeaders();

  @override
  HttpHeaders get headers => _headers;

  @override
  void add(List<int> data) {
    _body.add(data);
  }

  @override
  Future<void> addStream(Stream<List<int>> stream) async {
    await for (final List<int> chunk in stream) {
      _body.add(chunk);
    }
  }

  @override
  Future<HttpClientResponse> close() async {
    _capture.calls++;
    final String? queryLanguage = uri.queryParameters['language'];
    if (queryLanguage != null) {
      _capture.languages.add(queryLanguage);
    }
    final String body = utf8.decode(_body.takeBytes(), allowMalformed: true);
    if (body.isNotEmpty) {
      try {
        final Object? decoded = jsonDecode(body);
        if (decoded is Map && decoded['language'] is String) {
          _capture.languages.add(decoded['language'] as String);
        }
      } catch (_) {
        final Map<String, String> form = Uri.splitQueryString(body);
        final String? formLanguage = form['language'];
        if (formLanguage != null) {
          _capture.languages.add(formLanguage);
        }
      }
    }
    return _CapturingHttpClientResponse();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _CapturingHttpHeaders implements HttpHeaders {
  final Map<String, List<String>> _values = <String, List<String>>{};

  @override
  void set(String name, Object value, {bool preserveHeaderCase = false}) {
    _values[name.toLowerCase()] = <String>[value.toString()];
  }

  @override
  void forEach(void Function(String name, List<String> values) action) {
    _values.forEach(action);
  }

  @override
  List<String>? operator [](String name) => _values[name.toLowerCase()];

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _CapturingHttpClientResponse extends Stream<List<int>>
    implements HttpClientResponse {
  @override
  int get statusCode => 503;

  @override
  int get contentLength => 0;

  @override
  bool get isRedirect => false;

  @override
  List<RedirectInfo> get redirects => const <RedirectInfo>[];

  @override
  bool get persistentConnection => false;

  @override
  String get reasonPhrase => 'Service Unavailable';

  @override
  HttpHeaders get headers => _CapturingHttpHeaders();

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int> event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) {
    return const Stream<List<int>>.empty().listen(
      onData,
      onError: onError,
      onDone: onDone,
      cancelOnError: cancelOnError,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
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

TTSProvider _ttsNotifier() {
  final ProviderContainer container = ProviderContainer();
  addTearDown(container.dispose);
  container.read(ttsProvider);
  return container.read(ttsProvider.notifier);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory cacheDir;
  late _TtsLanguageCapture capture;
  HttpOverrides? previousOverrides;

  setUpAll(() async {
    cacheDir = await Directory.systemTemp.createTemp('tts_provider_honesty_');
    const MethodChannel pathChannel = MethodChannel(
      'plugins.flutter.io/path_provider',
    );
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(pathChannel, (
      MethodCall methodCall,
    ) async {
      if (methodCall.method == 'getApplicationDocumentsDirectory') {
        return cacheDir.path;
      }
      return null;
    });
    messenger.allMessagesHandler = (channel, handler, message) async {
      if (channel.startsWith('xyz.luan/audioplayers') ||
          channel.startsWith('com.ryanheise.just_audio') ||
          channel.startsWith('com.ryanheise.audio_session')) {
        return const StandardMethodCodec().encodeSuccessEnvelope(null);
      }
      return handler?.call(message);
    };
  });

  tearDownAll(() async {
    TestDefaultBinaryMessengerBinding
            .instance
            .defaultBinaryMessenger
            .allMessagesHandler =
        null;
    if (cacheDir.existsSync()) {
      await cacheDir.delete(recursive: true);
    }
  });

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    previousOverrides = HttpOverrides.current;
    capture = _TtsLanguageCapture();
    HttpOverrides.global = capture;
  });

  tearDown(() {
    HttpOverrides.global = previousOverrides;
  });

  test(
    'tts provider source does not default a missing language to english',
    () {
      final String source = File(
        'lib/providers/tts_provider.dart',
      ).readAsStringSync();

      expect(source, isNot(contains("languageName = 'english'")));
      expect(source, isNot(contains('languageName = "english"')));
      expect(source, isNot(contains("= 'english'")));
      expect(source, contains('storedTtsProviderLanguage'));
    },
  );

  test('missing, null, or blank TTS language stays unlabeled', () {
    _expectUnlabeledLanguage(storedTtsProviderLanguage(null));
    _expectUnlabeledLanguage(storedTtsProviderLanguage(''));
    _expectUnlabeledLanguage(storedTtsProviderLanguage('   '));
  });

  test('stored yoruba, yo, hausa, or english TTS language is kept', () {
    expect(storedTtsProviderLanguage('yoruba'), 'yoruba');
    expect(storedTtsProviderLanguage('yo'), 'yo');
    expect(storedTtsProviderLanguage('hausa'), 'hausa');
    expect(storedTtsProviderLanguage('english'), 'english');
  });

  test('omitted TTS language is not spoken as english', () async {
    final TTSProvider tts = _ttsNotifier();

    final bool spoken = await tts.speak('honesty omitted language clip');

    expect(spoken, isFalse);
    expect(capture.calls, 0);
    expect(capture.languages, isEmpty);
  });

  test('null TTS language is not spoken as english', () async {
    final TTSProvider tts = _ttsNotifier();

    final bool spoken = await tts.speak(
      'honesty null language clip',
      languageName: null,
    );

    expect(spoken, isFalse);
    expect(capture.calls, 0);
    expect(capture.languages, isEmpty);
  });

  test('blank TTS language is not spoken as english', () async {
    final TTSProvider tts = _ttsNotifier();

    final bool spoken = await tts.speak(
      'honesty blank language clip',
      languageName: '   ',
    );

    expect(spoken, isFalse);
    expect(capture.calls, 0);
    expect(capture.languages, isEmpty);
  });

  test('stored yoruba TTS language still speaks as yoruba', () async {
    final TTSProvider tts = _ttsNotifier();

    await tts.speak('honesty stored yoruba clip 8823', languageName: 'yoruba');

    expect(capture.languages, isNotEmpty);
    expect(capture.languages, everyElement('yoruba'));
    expect(capture.languages, isNot(contains('english')));
    expect(capture.languages, isNot(contains('yo')));
  });

  test('stored yo TTS language still speaks as yo', () async {
    final TTSProvider tts = _ttsNotifier();

    await tts.speak('honesty stored yo clip 8823', languageName: 'yo');

    expect(capture.languages, isNotEmpty);
    expect(capture.languages, everyElement('yo'));
    expect(capture.languages, isNot(contains('yoruba')));
    expect(capture.languages, isNot(contains('english')));
  });

  test('stored hausa TTS language still speaks as hausa', () async {
    final TTSProvider tts = _ttsNotifier();

    await tts.speak('honesty stored hausa clip 8823', languageName: 'hausa');

    expect(capture.languages, isNotEmpty);
    expect(capture.languages, everyElement('hausa'));
    expect(capture.languages, isNot(contains('english')));
  });

  test('stored english TTS language still speaks as english', () async {
    final TTSProvider tts = _ttsNotifier();

    await tts.speak(
      'honesty stored english clip 8823',
      languageName: 'english',
    );

    expect(capture.languages, isNotEmpty);
    expect(capture.languages, everyElement('english'));
  });
}
