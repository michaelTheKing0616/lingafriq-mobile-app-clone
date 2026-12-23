import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/screens/content/content_language.dart';
import 'package:lingafriq/screens/content/conversation_scenarios_screen.dart';
import 'package:lingafriq/screens/content/cultural_hub_screen.dart';
import 'package:lingafriq/screens/content/listening_practice_screen.dart';
import 'package:lingafriq/screens/content/vocabulary_builder_screen.dart';
import 'package:lingafriq/screens/content/writing_practice_screen.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

const List<String> _storedLanguages = <String>[
  'sw',
  'swahili',
  'yoruba',
  'yo',
  'hausa',
  'english',
];

const List<String> _contentScreens = <String>[
  'lib/screens/content/conversation_scenarios_screen.dart',
  'lib/screens/content/cultural_hub_screen.dart',
  'lib/screens/content/listening_practice_screen.dart',
  'lib/screens/content/vocabulary_builder_screen.dart',
  'lib/screens/content/writing_practice_screen.dart',
];

class _RecordingAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = <RequestOptions>[];
  int statusCode = 200;
  String body = '{"scenarios":[],"data":[]}';

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    if (requestStream != null) {
      await requestStream.drain<void>();
    }
    return ResponseBody.fromString(
      body,
      statusCode,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _CapturingHttpOverrides extends HttpOverrides {
  final List<Uri> uris = <Uri>[];
  int statusCode = 200;

  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return _CapturingHttpClient(this);
  }
}

class _CapturingHttpClient implements HttpClient {
  _CapturingHttpClient(this._capture);

  final _CapturingHttpOverrides _capture;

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

  final _CapturingHttpOverrides _capture;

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

  @override
  bool bufferOutput = true;

  final _CapturingHttpHeaders _headers = _CapturingHttpHeaders();

  @override
  HttpHeaders get headers => _headers;

  @override
  void add(List<int> data) {}

  @override
  Future<void> addStream(Stream<List<int>> stream) async {
    await stream.drain<void>();
  }

  @override
  Future<HttpClientResponse> close() async {
    _capture.uris.add(uri);
    return _CapturingHttpClientResponse(_capture.statusCode, _bodyFor(uri));
  }

  @override
  Future<HttpClientResponse> get done => close();

  @override
  void abort([Object? exception, StackTrace? stackTrace]) {}

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _CapturingHttpClientResponse extends Stream<List<int>>
    implements HttpClientResponse {
  _CapturingHttpClientResponse(this.statusCode, String body)
      : _bytes = utf8.encode(body);

  @override
  final int statusCode;

  final List<int> _bytes;

  @override
  int get contentLength => _bytes.length;

  @override
  HttpHeaders get headers => _CapturingHttpHeaders(
        values: <String, List<String>>{
          HttpHeaders.contentTypeHeader: <String>['application/json'],
        },
      );

  @override
  bool get isRedirect => false;

  @override
  bool get persistentConnection => false;

  @override
  String get reasonPhrase => 'OK';

  @override
  List<RedirectInfo> get redirects => const <RedirectInfo>[];

  @override
  HttpClientResponseCompressionState get compressionState =>
      HttpClientResponseCompressionState.notCompressed;

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int> event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) {
    return Stream<List<int>>.fromIterable(<List<int>>[_bytes]).listen(
      onData,
      onError: onError,
      onDone: onDone,
      cancelOnError: cancelOnError,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _CapturingHttpHeaders implements HttpHeaders {
  _CapturingHttpHeaders({Map<String, List<String>>? values})
      : _values = values ?? <String, List<String>>{};

  final Map<String, List<String>> _values;

  @override
  List<String>? operator [](String name) => _values[name.toLowerCase()];

  @override
  void add(String name, Object value, {bool preserveHeaderCase = false}) {
    _values.putIfAbsent(name.toLowerCase(), () => <String>[]).add('$value');
  }

  @override
  void set(String name, Object value, {bool preserveHeaderCase = false}) {
    _values[name.toLowerCase()] = <String>['$value'];
  }

  @override
  void forEach(void Function(String name, List<String> values) action) {
    _values.forEach(action);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

String _bodyFor(Uri uri) {
  final String path = uri.path;
  if (path.contains('/listening')) {
    return '{"exercises":[]}';
  }
  if (path.contains('/phrase-cards')) {
    return '{"cards":[]}';
  }
  if (path.contains('/word-of-day')) {
    return '{}';
  }
  if (path.contains('/scenarios')) {
    return '{"scenarios":[]}';
  }
  return '{"data":[]}';
}

void _expectUnlabeled(String? language) {
  expect(language, anyOf(isNull, isEmpty));
  expect(language, isNot('sw'));
  expect(language, isNot('swahili'));
  expect(language, isNot('Swahili'));
  expect(language, isNot('english'));
  expect(language, isNot('English'));
  expect(language, isNot('yoruba'));
  expect(language, isNot('Yoruba'));
  expect(language, isNot('yo'));
  expect(language, isNot('General'));
  expect(language, isNot('Learner'));
  expect(language, isNot('User'));
  expect(language, isNot('pending'));
  expect(language, isNot('0'));
}

void _expectNoInventedLanguageLabels() {
  expect(find.text('Swahili'), findsNothing);
  expect(find.text('swahili'), findsNothing);
  expect(find.text('English'), findsNothing);
  expect(find.text('Yoruba'), findsNothing);
  expect(find.text('Try again'), findsNothing);
}

Widget _host(Widget child) {
  return ProviderScope(
    child: ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      builder: (BuildContext context, Widget? _) {
        return MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: child,
        );
      },
    ),
  );
}

Future<void> _setLargeSurface(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1200, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void _drainExceptions(WidgetTester tester) {
  Object? exception = tester.takeException();
  while (exception != null) {
    exception = tester.takeException();
  }
}

Future<void> _flushAsync(WidgetTester tester) async {
  await tester.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
  });
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  _drainExceptions(tester);
}

Future<void> _pumpUntil(
  WidgetTester tester,
  Finder finder, {
  int maxPumps = 40,
}) async {
  for (var i = 0; i < maxPumps; i++) {
    await _flushAsync(tester);
    if (finder.evaluate().isNotEmpty) return;
  }
}

Future<void> _dispose(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
  _drainExceptions(tester);
}

List<String> _requestedLanguages({
  required _RecordingAdapter adapter,
  required _CapturingHttpOverrides capture,
}) {
  final List<String> languages = <String>[];
  for (final RequestOptions request in adapter.requests) {
    final Object? language = request.queryParameters['language'];
    if (language != null) {
      languages.add(language.toString());
    }
    final String? fromUri = request.uri.queryParameters['language'];
    if (fromUri != null) {
      languages.add(fromUri);
    }
  }
  for (final Uri uri in capture.uris) {
    final String? language = uri.queryParameters['language'];
    if (language != null) {
      languages.add(language);
    }
  }
  return languages;
}

bool _requestedInventedDefault({
  required _RecordingAdapter adapter,
  required _CapturingHttpOverrides capture,
}) {
  return _requestedLanguages(adapter: adapter, capture: capture).any(
    (String language) =>
        language == 'sw' ||
        language == 'swahili' ||
        language == 'english' ||
        language == 'yoruba' ||
        language == 'yo',
  );
}

late _RecordingAdapter _adapter;
late _CapturingHttpOverrides _capture;
HttpOverrides? _previousOverrides;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.allMessagesHandler = (channel, handler, message) async {
      if (channel.startsWith('com.ryanheise.just_audio') ||
          channel.startsWith('com.ryanheise.audio_session') ||
          channel.startsWith('xyz.luan/audioplayers')) {
        return const StandardMethodCodec().encodeSuccessEnvelope(null);
      }
      return handler?.call(message);
    };
  });

  tearDownAll(() {
    TestDefaultBinaryMessengerBinding
        .instance.defaultBinaryMessenger.allMessagesHandler = null;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    _adapter = _RecordingAdapter();
    final Dio dio = Dio(BaseOptions(baseUrl: 'https://example.test/'));
    dio.httpClientAdapter = _adapter;
    ApiService.bindSharedDio(dio);
    _previousOverrides = HttpOverrides.current;
    _capture = _CapturingHttpOverrides();
    HttpOverrides.global = _capture;
  });

  tearDown(() {
    HttpOverrides.global = _previousOverrides;
  });

  test('missing, null, or blank content language stays unlabeled', () {
    _expectUnlabeled(storedContentLanguage(null));
    _expectUnlabeled(storedContentLanguage(''));
    _expectUnlabeled(storedContentLanguage('   '));
  });

  test('stored sw, swahili, yoruba, yo, hausa, or english is kept', () {
    for (final String language in _storedLanguages) {
      expect(storedContentLanguage(language), language);
      expect(storedContentLanguage('  $language  '), language);
    }
  });

  test('missing languageName stays unlabeled and is not invented', () {
    expect(
      storedContentScreenLanguage(language: null, languageName: null),
      isNull,
    );
    expect(
      storedContentScreenLanguage(language: '', languageName: '   '),
      isNull,
    );
    expect(
      storedContentScreenLanguage(language: null, languageName: 'hausa'),
      'hausa',
    );
    expect(
      storedContentScreenLanguage(language: 'yo', languageName: 'hausa'),
      'yo',
    );
  });

  test('content screens do not default a missing language to sw', () {
    for (final String path in _contentScreens) {
      final String source = File(path).readAsStringSync();
      expect(source, isNot(contains("?? 'sw'")), reason: path);
      expect(source, isNot(contains('?? "sw"')), reason: path);
      expect(source, isNot(contains("?? 'swahili'")), reason: path);
      expect(source, isNot(contains("?? 'Swahili'")), reason: path);
      expect(source, isNot(contains("?? 'english'")), reason: path);
      expect(source, isNot(contains("?? 'English'")), reason: path);
      expect(source, contains('storedContentLanguage'), reason: path);
      expect(source, contains('NamedRouteStoredLanguageGate'), reason: path);
    }
  });

  final List<(String, Widget Function({String? language}))> screens =
      <(String, Widget Function({String? language}))>[
    (
      'conversation scenarios',
      ({String? language}) => ConversationScenariosScreen(language: language),
    ),
    (
      'cultural hub',
      ({String? language}) => CulturalHubScreen(language: language),
    ),
    (
      'listening practice',
      ({String? language}) => ListeningPracticeScreen(language: language),
    ),
    (
      'vocabulary builder',
      ({String? language}) => VocabularyBuilderScreen(language: language),
    ),
    (
      'writing practice',
      ({String? language}) => WritingPracticeScreen(language: language),
    ),
  ];

  for (final (String name, Widget Function({String? language}) build)
      in screens) {
    for (final String? missing in <String?>[null, '', '   ']) {
      testWidgets(
        '$name missing language ${missing == null ? 'null' : '"$missing"'} and no stored prefs stays unlabeled and is not requested as sw',
        (WidgetTester tester) async {
          await _setLargeSurface(tester);
          await tester.pumpWidget(_host(build(language: missing)));
          await tester.pump();
          await _pumpUntil(tester, find.text('Unavailable'));

          expect(find.text('Unavailable'), findsOneWidget);
          _expectNoInventedLanguageLabels();
          expect(
            _requestedInventedDefault(adapter: _adapter, capture: _capture),
            isFalse,
          );
          expect(
            _requestedLanguages(adapter: _adapter, capture: _capture),
            isEmpty,
          );

          await _dispose(tester);
        },
      );
    }

    for (final String language in _storedLanguages) {
      testWidgets(
        '$name missing widget language with stored prefs $language requests that stored language',
        (WidgetTester tester) async {
          SharedPreferences.setMockInitialValues(<String, Object>{
            'learning_language': language,
          });
          await _setLargeSurface(tester);
          await tester.pumpWidget(_host(build(language: null)));
          await tester.pump();
          for (var i = 0; i < 40; i++) {
            await _flushAsync(tester);
            if (_requestedLanguages(adapter: _adapter, capture: _capture)
                .contains(language)) {
              break;
            }
          }

          expect(
            _requestedLanguages(adapter: _adapter, capture: _capture),
            contains(language),
          );
          expect(
            _requestedLanguages(adapter: _adapter, capture: _capture)
                .where((String requested) => requested != language),
            isEmpty,
          );
          expect(find.text('Unavailable'), findsNothing);
          expect(find.text('Try again'), findsNothing);

          await _dispose(tester);
        },
      );
    }

    testWidgets(
      '$name missing widget language with onboarding learning_language requests that stored language',
      (WidgetTester tester) async {
        SharedPreferences.setMockInitialValues(<String, Object>{
          'onboarding_data': jsonEncode(<String, String>{
            'learning_language': 'hausa',
          }),
        });
        await _setLargeSurface(tester);
        await tester.pumpWidget(_host(build(language: null)));
        await tester.pump();
        for (var i = 0; i < 40; i++) {
          await _flushAsync(tester);
          if (_requestedLanguages(adapter: _adapter, capture: _capture)
              .contains('hausa')) {
            break;
          }
        }

        expect(
          _requestedLanguages(adapter: _adapter, capture: _capture),
          contains('hausa'),
        );
        expect(
          _requestedInventedDefault(adapter: _adapter, capture: _capture),
          isFalse,
        );
        expect(find.text('Unavailable'), findsNothing);

        await _dispose(tester);
      },
    );

    for (final String language in _storedLanguages) {
      testWidgets(
        '$name stored $language is requested as stored',
        (WidgetTester tester) async {
          await _setLargeSurface(tester);
          await tester.pumpWidget(_host(build(language: language)));
          await tester.pump();
          for (var i = 0; i < 40; i++) {
            await _flushAsync(tester);
            if (_requestedLanguages(adapter: _adapter, capture: _capture)
                .contains(language)) {
              break;
            }
          }

          expect(
            _requestedLanguages(adapter: _adapter, capture: _capture),
            contains(language),
          );
          expect(
            _requestedLanguages(adapter: _adapter, capture: _capture)
                .where((String requested) => requested != language),
            isEmpty,
          );
          expect(find.text('Try again'), findsNothing);

          await _dispose(tester);
        },
      );
    }

    testWidgets(
      '$name explicit widget language wins over stored prefs',
      (WidgetTester tester) async {
        SharedPreferences.setMockInitialValues(<String, Object>{
          'learning_language': 'sw',
        });
        await _setLargeSurface(tester);
        await tester.pumpWidget(_host(build(language: 'hausa')));
        await tester.pump();
        for (var i = 0; i < 40; i++) {
          await _flushAsync(tester);
          if (_requestedLanguages(adapter: _adapter, capture: _capture)
              .contains('hausa')) {
            break;
          }
        }

        expect(
          _requestedLanguages(adapter: _adapter, capture: _capture),
          contains('hausa'),
        );
        expect(
          _requestedLanguages(adapter: _adapter, capture: _capture),
          isNot(contains('sw')),
        );

        await _dispose(tester);
      },
    );

    testWidgets('$name failed load shows Retry', (WidgetTester tester) async {
      await _setLargeSurface(tester);
      _adapter.statusCode = 400;
      _adapter.body = '{"error":"failed"}';
      _capture.statusCode = 400;
      await tester.pumpWidget(_host(build(language: 'hausa')));
      await tester.pump();
      await _pumpUntil(tester, find.text('Retry'));

      expect(find.text('Retry'), findsWidgets);
      expect(find.text('Try again'), findsNothing);

      await _dispose(tester);
    });
  }

  testWidgets(
    'conversation scenarios missing language uses stored languageName',
    (WidgetTester tester) async {
      await _setLargeSurface(tester);
      await tester.pumpWidget(
        _host(const ConversationScenariosScreen(languageName: 'hausa')),
      );
      await tester.pump();
      for (var i = 0; i < 40; i++) {
        await _flushAsync(tester);
        if (_requestedLanguages(adapter: _adapter, capture: _capture)
            .contains('hausa')) {
          break;
        }
      }

      expect(
        _requestedLanguages(adapter: _adapter, capture: _capture),
        contains('hausa'),
      );
      expect(
        _requestedInventedDefault(adapter: _adapter, capture: _capture),
        isFalse,
      );

      await _dispose(tester);
    },
  );

  testWidgets(
    'conversation scenarios missing language and languageName stays unlabeled',
    (WidgetTester tester) async {
      await _setLargeSurface(tester);
      await tester.pumpWidget(
        _host(const ConversationScenariosScreen(languageName: '   ')),
      );
      await tester.pump();
      await _pumpUntil(tester, find.text('Unavailable'));

      expect(find.text('Unavailable'), findsOneWidget);
      expect(
        _requestedLanguages(adapter: _adapter, capture: _capture),
        isEmpty,
      );

      await _dispose(tester);
    },
  );

  final List<(String, Widget Function({Future<String?> Function()? loadStoredLanguage}))>
      gatedScreens =
      <(String, Widget Function({Future<String?> Function()? loadStoredLanguage}))>[
    (
      'conversation scenarios',
      ({Future<String?> Function()? loadStoredLanguage}) =>
          ConversationScenariosScreen(loadStoredLanguage: loadStoredLanguage),
    ),
    (
      'cultural hub',
      ({Future<String?> Function()? loadStoredLanguage}) =>
          CulturalHubScreen(loadStoredLanguage: loadStoredLanguage),
    ),
    (
      'listening practice',
      ({Future<String?> Function()? loadStoredLanguage}) =>
          ListeningPracticeScreen(loadStoredLanguage: loadStoredLanguage),
    ),
    (
      'vocabulary builder',
      ({Future<String?> Function()? loadStoredLanguage}) =>
          VocabularyBuilderScreen(loadStoredLanguage: loadStoredLanguage),
    ),
    (
      'writing practice',
      ({Future<String?> Function()? loadStoredLanguage}) =>
          WritingPracticeScreen(loadStoredLanguage: loadStoredLanguage),
    ),
  ];

  for (final (
        String name,
        Widget Function({Future<String?> Function()? loadStoredLanguage}) build
      ) in gatedScreens) {
    testWidgets(
      '$name failed stored language load shows Retry',
      (WidgetTester tester) async {
        var loads = 0;
        await _setLargeSurface(tester);
        await tester.pumpWidget(
          _host(
            build(
              loadStoredLanguage: () async {
                loads += 1;
                if (loads == 1) {
                  throw StateError('language load failed');
                }
                return 'hausa';
              },
            ),
          ),
        );
        await tester.pump();
        await _pumpUntil(tester, find.text('Retry'));

        expect(find.text('Retry'), findsOneWidget);
        expect(find.text('Try again'), findsNothing);
        _expectNoInventedLanguageLabels();
        expect(
          _requestedLanguages(adapter: _adapter, capture: _capture),
          isEmpty,
        );

        await tester.tap(find.text('Retry'));
        await tester.pump();
        for (var i = 0; i < 40; i++) {
          await _flushAsync(tester);
          if (_requestedLanguages(adapter: _adapter, capture: _capture)
              .contains('hausa')) {
            break;
          }
        }
        expect(loads, 2);
        expect(
          _requestedLanguages(adapter: _adapter, capture: _capture),
          contains('hausa'),
        );

        await _dispose(tester);
      },
    );
  }
}
