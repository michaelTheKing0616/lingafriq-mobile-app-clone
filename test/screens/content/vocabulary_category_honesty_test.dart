import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/screens/content/vocabulary_builder_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String _screenPath = 'lib/screens/content/vocabulary_builder_screen.dart';

class _CapturingHttpOverrides extends HttpOverrides {
  final List<Uri> uris = <Uri>[];
  int statusCode = 200;
  String phraseCardsBody = '{"cards":[]}';
  String wordOfDayBody = '{}';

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
    return _CapturingHttpClientResponse(
      _capture.statusCode,
      _bodyFor(_capture, uri),
    );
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

String _bodyFor(_CapturingHttpOverrides capture, Uri uri) {
  final String path = uri.path;
  if (path.contains('/phrase-cards')) {
    return capture.phraseCardsBody;
  }
  if (path.contains('/word-of-day')) {
    return capture.wordOfDayBody;
  }
  return '{"data":[]}';
}

void _expectUnlabeled(String? family) {
  expect(family, anyOf(isNull, isEmpty));
  expect(family, isNot('general'));
  expect(family, isNot('General'));
  expect(family, isNot('pending'));
  expect(family, isNot('0'));
  expect(family, isNot('Classroom'));
  expect(family, isNot('Community classroom'));
  expect(family, isNot('Learner'));
  expect(family, isNot('User'));
  expect(family, isNot('Unknown'));
}

void _expectNoInventedFamilyLabels() {
  expect(find.text('general'), findsNothing);
  expect(find.text('General'), findsNothing);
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

List<String> _requestedLanguages(_CapturingHttpOverrides capture) {
  return capture.uris
      .map((Uri uri) => uri.queryParameters['language'])
      .whereType<String>()
      .toList();
}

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
            .instance
            .defaultBinaryMessenger
            .allMessagesHandler =
        null;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    _previousOverrides = HttpOverrides.current;
    _capture = _CapturingHttpOverrides();
    HttpOverrides.global = _capture;
  });

  tearDown(() {
    HttpOverrides.global = _previousOverrides;
  });

  test('missing, null, or blank category or tags stay unlabeled', () {
    _expectUnlabeled(storedVocabularyFamily(null));
    _expectUnlabeled(storedVocabularyFamily(''));
    _expectUnlabeled(storedVocabularyFamily('   '));
    _expectUnlabeled(storedVocabularyFamilyFromTags(null));
    _expectUnlabeled(storedVocabularyFamilyFromTags(const <String>[]));
    _expectUnlabeled(storedVocabularyFamilyFromTags(const <String>['', '  ']));
    _expectUnlabeled(storedVocabularyFamilyFromTags('colors'));
  });

  test('stored colors, animals, food, or family tags are kept', () {
    expect(storedVocabularyFamily('colors'), 'colors');
    expect(storedVocabularyFamily('  animals  '), 'animals');
    expect(storedVocabularyFamilyFromTags(const <String>['food']), 'food');
    expect(
      storedVocabularyFamilyFromTags(const <String>['', 'family']),
      'family',
    );
  });

  test(
    'vocabulary builder source does not invent general for a missing category',
    () {
      final String source = File(_screenPath).readAsStringSync();
      expect(source, isNot(contains("?? 'general'")));
      expect(source, isNot(contains('?? "general"')));
      expect(source, isNot(contains("?? 'General'")));
      expect(source, isNot(contains(": 'general'")));
      expect(source, isNot(contains("?? 'sw'")));
      expect(source, contains('storedVocabularyFamily'));
      expect(source, contains('storedContentLanguage'));
    },
  );

  testWidgets(
    'missing category words stay in the list and are not grouped as General',
    (WidgetTester tester) async {
      _capture.phraseCardsBody = jsonEncode(<String, Object>{
        'cards': <Map<String, Object?>>[
          <String, Object?>{
            'card_id': 'c1',
            'text': 'pupa',
            'gloss': 'red',
            'tags': <String>['colors'],
          },
          <String, Object?>{'card_id': 'c2', 'text': 'aja', 'gloss': 'dog'},
          <String, Object?>{
            'card_id': 'c3',
            'text': 'omi',
            'gloss': 'water',
            'tags': <String>[],
          },
          <String, Object?>{
            'card_id': 'c4',
            'text': 'ile',
            'gloss': 'house',
            'tags': <String>['  '],
            'category': '   ',
          },
        ],
      });
      _capture.wordOfDayBody = jsonEncode(<String, Object?>{
        'id': 'wod-1',
        'word': 'oja',
        'translation': 'market',
      });

      await _setLargeSurface(tester);
      await tester.pumpWidget(
        _host(const VocabularyBuilderScreen(language: 'hausa')),
      );
      await tester.pump();
      await _pumpUntil(tester, find.text('Colors'));

      expect(find.text('Colors'), findsOneWidget);
      _expectNoInventedFamilyLabels();
      expect(find.text('Animals'), findsNothing);
      expect(_requestedLanguages(_capture), contains('hausa'));
      expect(_requestedLanguages(_capture), isNot(contains('sw')));

      await tester.tap(find.text('Visual Cards'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      _drainExceptions(tester);

      expect(find.text('pupa'), findsOneWidget);
      expect(find.text('aja'), findsOneWidget);
      expect(find.text('omi'), findsOneWidget);
      expect(find.text('ile'), findsOneWidget);
      _expectNoInventedFamilyLabels();

      await _dispose(tester);
    },
  );

  testWidgets(
    'stored animals, food, and family categories still group and display',
    (WidgetTester tester) async {
      _capture.phraseCardsBody = jsonEncode(<String, Object>{
        'cards': <Map<String, Object?>>[
          <String, Object?>{
            'card_id': 'a1',
            'text': 'mus',
            'gloss': 'cat',
            'category': 'animals',
          },
          <String, Object?>{
            'card_id': 'f1',
            'text': 'tuwo',
            'gloss': 'food',
            'tags': <String>['food'],
          },
          <String, Object?>{
            'card_id': 'fam1',
            'text': 'uba',
            'gloss': 'father',
            'tags': <String>['family'],
          },
        ],
      });

      await _setLargeSurface(tester);
      await tester.pumpWidget(
        _host(const VocabularyBuilderScreen(language: 'yoruba')),
      );
      await tester.pump();
      await _pumpUntil(tester, find.text('Animals'));

      expect(find.text('Animals'), findsOneWidget);
      expect(find.text('Food'), findsOneWidget);
      expect(find.text('Family'), findsOneWidget);
      _expectNoInventedFamilyLabels();
      expect(_requestedLanguages(_capture), contains('yoruba'));

      await _dispose(tester);
    },
  );

  testWidgets(
    'missing language still stays Unavailable and is not requested as sw',
    (WidgetTester tester) async {
      await _setLargeSurface(tester);
      await tester.pumpWidget(_host(const VocabularyBuilderScreen()));
      await tester.pump();
      await _pumpUntil(tester, find.text('Unavailable'));

      expect(find.text('Unavailable'), findsOneWidget);
      expect(find.text('Swahili'), findsNothing);
      expect(find.text('swahili'), findsNothing);
      _expectNoInventedFamilyLabels();
      expect(_requestedLanguages(_capture), isEmpty);

      await _dispose(tester);
    },
  );

  testWidgets('missing widget language loads stored learner language', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'learning_language': 'hausa',
    });
    await _setLargeSurface(tester);
    await tester.pumpWidget(_host(const VocabularyBuilderScreen()));
    await tester.pump();
    for (var i = 0; i < 40; i++) {
      await _flushAsync(tester);
      if (_requestedLanguages(_capture).contains('hausa')) {
        break;
      }
    }

    expect(_requestedLanguages(_capture), contains('hausa'));
    expect(_requestedLanguages(_capture), isNot(contains('sw')));
    expect(find.text('Unavailable'), findsNothing);
    expect(find.text('Try again'), findsNothing);

    await _dispose(tester);
  });

  testWidgets('failed vocabulary load shows Retry', (
    WidgetTester tester,
  ) async {
    _capture.statusCode = 400;
    _capture.phraseCardsBody = '{"error":"failed"}';
    await _setLargeSurface(tester);
    await tester.pumpWidget(
      _host(const VocabularyBuilderScreen(language: 'hausa')),
    );
    await tester.pump();
    await _pumpUntil(tester, find.text('Retry'));

    expect(find.text('Retry'), findsWidgets);
    expect(find.text('Try again'), findsNothing);
    _expectNoInventedFamilyLabels();

    await _dispose(tester);
  });
}
