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

void _expectUnlabeledCount(int? count) {
  expect(count, isNull);
  expect(count, isNot(0));
}

Finder _statText(String key, String text) {
  return find.descendant(
    of: find.byKey(Key(key)),
    matching: find.text(text),
  );
}

void _expectUnlabeledStat(String key, String label) {
  expect(find.byKey(Key(key)), findsOneWidget);
  expect(_statText(key, '0'), findsNothing);
  expect(_statText(key, label), findsOneWidget);
  expect(find.bySemanticsLabel('$label: 0'), findsNothing);
}

void _expectStoredStat(String key, String label, String value) {
  expect(find.byKey(Key(key)), findsOneWidget);
  expect(_statText(key, value), findsOneWidget);
  expect(find.bySemanticsLabel('$label: $value'), findsOneWidget);
}

void _expectNoInventedStatZeros() {
  _expectUnlabeledStat('vocab-stat-mastered', 'Mastered');
  _expectUnlabeledStat('vocab-stat-in-review', 'In Review');
  expect(find.text('Try again'), findsNothing);
  expect(find.text('general'), findsNothing);
  expect(find.text('General'), findsNothing);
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

  test('missing mastered or in-review count stays unlabeled', () {
    _expectUnlabeledCount(storedVocabularyStatCount(null));
    _expectUnlabeledCount(VocabularyStats().mastered);
    _expectUnlabeledCount(VocabularyStats().inReview);
  });

  test('stored 0 and positive mastered or in-review counts are kept', () {
    expect(storedVocabularyStatCount(0), 0);
    expect(storedVocabularyStatCount(4), 4);
    expect(VocabularyStats(mastered: 0, inReview: 0).mastered, 0);
    expect(VocabularyStats(mastered: 0, inReview: 0).inReview, 0);
    expect(VocabularyStats(mastered: 7, inReview: 3).mastered, 7);
    expect(VocabularyStats(mastered: 7, inReview: 3).inReview, 3);
  });

  test(
    'vocabulary builder source does not invent 0 for missing mastered or in-review',
    () {
      final String source = File(_screenPath).readAsStringSync();
      expect(source, isNot(contains("vocab_mastered') ?? 0")));
      expect(source, isNot(contains("vocab_in_review') ?? 0")));
      expect(source, isNot(contains('this.mastered = 0')));
      expect(source, isNot(contains('this.inReview = 0')));
      expect(source, contains('storedVocabularyStatCount'));
      expect(source, contains('storedVocabularyFamily'));
    },
  );

  testWidgets(
    'missing stored mastered and in-review counts stay unlabeled and are not shown as 0',
    (WidgetTester tester) async {
      _capture.phraseCardsBody = jsonEncode(<String, Object>{
        'cards': <Map<String, Object?>>[
          <String, Object?>{
            'card_id': 'c1',
            'text': 'pupa',
            'gloss': 'red',
            'tags': <String>['colors'],
          },
        ],
      });

      await _setLargeSurface(tester);
      await tester.pumpWidget(
        _host(const VocabularyBuilderScreen(language: 'hausa')),
      );
      await tester.pump();
      await _pumpUntil(tester, find.text('Colors'));
      await _flushAsync(tester);
      await _flushAsync(tester);

      expect(find.text('Mastered'), findsOneWidget);
      expect(find.text('In Review'), findsOneWidget);
      _expectNoInventedStatZeros();

      await _dispose(tester);
    },
  );

  testWidgets('stored 0 mastered and in-review counts still show 0', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'vocab_mastered': 0,
      'vocab_in_review': 0,
    });
    _capture.phraseCardsBody = jsonEncode(<String, Object>{
      'cards': <Map<String, Object?>>[
        <String, Object?>{
          'card_id': 'c1',
          'text': 'pupa',
          'gloss': 'red',
          'category': 'colors',
        },
      ],
    });

    await _setLargeSurface(tester);
    await tester.pumpWidget(
      _host(const VocabularyBuilderScreen(language: 'hausa')),
    );
    await tester.pump();
    await _pumpUntil(tester, find.text('Colors'));
    await _pumpUntil(tester, _statText('vocab-stat-mastered', '0'));

    _expectStoredStat('vocab-stat-mastered', 'Mastered', '0');
    _expectStoredStat('vocab-stat-in-review', 'In Review', '0');
    expect(find.text('Try again'), findsNothing);

    await _dispose(tester);
  });

  testWidgets('stored positive mastered and in-review counts still show', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'vocab_mastered': 7,
      'vocab_in_review': 3,
    });
    _capture.phraseCardsBody = jsonEncode(<String, Object>{
      'cards': <Map<String, Object?>>[
        <String, Object?>{
          'card_id': 'c1',
          'text': 'pupa',
          'gloss': 'red',
          'category': 'colors',
        },
      ],
    });

    await _setLargeSurface(tester);
    await tester.pumpWidget(
      _host(const VocabularyBuilderScreen(language: 'yoruba')),
    );
    await tester.pump();
    await _pumpUntil(tester, find.text('Colors'));
    await _pumpUntil(tester, _statText('vocab-stat-mastered', '7'));

    _expectStoredStat('vocab-stat-mastered', 'Mastered', '7');
    _expectStoredStat('vocab-stat-in-review', 'In Review', '3');
    expect(find.text('Try again'), findsNothing);
    expect(find.text('general'), findsNothing);
    expect(find.text('General'), findsNothing);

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
    _expectNoInventedStatZeros();

    await _dispose(tester);
  });

  testWidgets(
    'missing category is not grouped as General when stats counts are missing',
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
        ],
      });

      await _setLargeSurface(tester);
      await tester.pumpWidget(
        _host(const VocabularyBuilderScreen(language: 'hausa')),
      );
      await tester.pump();
      await _pumpUntil(tester, find.text('Colors'));

      expect(find.text('Colors'), findsOneWidget);
      expect(find.text('General'), findsNothing);
      expect(find.text('general'), findsNothing);
      _expectNoInventedStatZeros();

      await _dispose(tester);
    },
  );
}
