import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/providers/shared_preferences_provider.dart';
import 'package:lingafriq/screens/magazine/culture_magazine_screen_enhanced.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _HonestyAdapter implements HttpClientAdapter {
  _HonestyAdapter();

  final List<RequestOptions> requests = <RequestOptions>[];
  int statusCode = 200;
  String body = '{"data":{"docs":[]}}';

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

late SharedPreferences _prefs;
late _HonestyAdapter _adapter;

Widget _host(Widget home) {
  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(
        SharedPreferencesProvider(_prefs),
      ),
    ],
    child: MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MediaQuery(
        data: const MediaQueryData(size: Size(390, 844)),
        child: ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (_, __) => home,
        ),
      ),
    ),
  );
}

Future<void> _setLargeSurface(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1200, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _pumpUntil(
  WidgetTester tester,
  Finder finder, {
  int maxPumps = 80,
}) async {
  for (var i = 0; i < maxPumps; i++) {
    await tester.pump(const Duration(milliseconds: 50));
    tester.takeException();
    if (finder.evaluate().isNotEmpty) return;
  }
}

Future<void> _finishAnimations(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(seconds: 1));
  tester.takeException();
}

Future<void> _dispose(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
  tester.takeException();
}

String _articlesBody(List<Map<String, dynamic>> docs) {
  return jsonEncode(<String, dynamic>{
    'data': <String, dynamic>{
      'docs': docs,
      'hasNextPage': false,
      'page': 1,
      'totalPages': 1,
      'totalDocs': docs.length,
    },
  });
}

void _expectNoInventedMagazineLabels() {
  expect(find.text('General'), findsNothing);
  expect(find.text('Untitled'), findsNothing);
  expect(find.text('Learner'), findsNothing);
  expect(find.text('User'), findsNothing);
  expect(find.text('yo'), findsNothing);
  expect(find.text('Try again'), findsNothing);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    _prefs = await SharedPreferences.getInstance();
    _adapter = _HonestyAdapter();
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test/'));
    dio.httpClientAdapter = _adapter;
    ApiService.bindSharedDio(dio);
  });

  test('stored magazine labels stay blank when missing or empty', () {
    expect(storedMagazineLabel(null), isEmpty);
    expect(storedMagazineLabel(''), isEmpty);
    expect(storedMagazineLabel('   '), isEmpty);
    expect(storedMagazineLabel('Cuisine'), 'Cuisine');
  });

  testWidgets(
    'missing or blank article category is not labeled General',
    (tester) async {
      await _setLargeSurface(tester);
      _adapter.body = _articlesBody(<Map<String, dynamic>>[
        <String, dynamic>{
          '_id': 'missing-category',
          'title': 'Stored harvest story',
          'excerpt': 'A stored excerpt',
        },
        <String, dynamic>{
          '_id': 'blank-category',
          'title': 'Stored drum story',
          'excerpt': 'Another stored excerpt',
          'category': '   ',
        },
      ]);

      await tester.pumpWidget(_host(const CultureMagazineScreenEnhanced()));
      await _pumpUntil(tester, find.text('Stored harvest story'));
      await _finishAnimations(tester);

      expect(find.text('Stored harvest story'), findsOneWidget);
      expect(find.text('Stored drum story'), findsOneWidget);
      _expectNoInventedMagazineLabels();

      await _dispose(tester);
    },
  );

  testWidgets('stored article category still shows', (tester) async {
    await _setLargeSurface(tester);
    _adapter.body = _articlesBody(<Map<String, dynamic>>[
      <String, dynamic>{
        '_id': 'stored-category',
        'title': 'Stored market story',
        'excerpt': 'A stored excerpt',
        'category': 'Folklore',
      },
    ]);

    await tester.pumpWidget(_host(const CultureMagazineScreenEnhanced()));
    await _pumpUntil(tester, find.text('Stored market story'));
    await _finishAnimations(tester);

    expect(find.text('Stored market story'), findsOneWidget);
    expect(find.text('Folklore'), findsOneWidget);
    expect(find.text('General'), findsNothing);
    expect(find.text('Try again'), findsNothing);

    await _dispose(tester);
  });

  testWidgets('failed magazine load shows Retry', (tester) async {
    await _setLargeSurface(tester);
    _adapter.statusCode = 400;
    _adapter.body = '{"ok":false}';

    await tester.pumpWidget(_host(const CultureMagazineScreenEnhanced()));
    await _pumpUntil(tester, find.text('Retry'));
    await tester.pump(const Duration(seconds: 4));

    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
    expect(find.text('General'), findsNothing);
    expect(
      find.text('No reviewed culture articles are available yet.'),
      findsNothing,
    );

    await _dispose(tester);
  });
}
