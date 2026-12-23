import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/providers/shared_preferences_provider.dart';
import 'package:lingafriq/screens/magazine/culture_magazine_enhanced_features.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _HonestyAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (requestStream != null) {
      await requestStream.drain<void>();
    }
    return ResponseBody.fromString(
      '{"data":[]}',
      200,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

late SharedPreferences _prefs;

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

Future<void> _pumpArticle(
  WidgetTester tester,
  Map<String, dynamic> article,
) async {
  await _setLargeSurface(tester);
  await tester.pumpWidget(_host(ArticleDetailEnhanced(article: article)));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
  await tester.pump(const Duration(milliseconds: 400));
  tester.takeException();
}

Future<void> _dispose(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
  tester.takeException();
}

void _expectNoInventedArticleTitle() {
  expect(find.text('Article'), findsNothing);
  expect(find.text('General'), findsNothing);
  expect(find.text('Learner'), findsNothing);
  expect(find.text('User'), findsNothing);
  expect(find.text('pending'), findsNothing);
  expect(find.text('Try again'), findsNothing);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    _prefs = await SharedPreferences.getInstance();
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test/'));
    dio.httpClientAdapter = _HonestyAdapter();
    ApiService.bindSharedDio(dio);
  });

  testWidgets('missing or blank article title is not labeled Article', (
    tester,
  ) async {
    await _pumpArticle(tester, <String, dynamic>{
      '_id': 'missing-title',
      'content': 'A stored body',
    });

    expect(find.text('A stored body'), findsOneWidget);
    _expectNoInventedArticleTitle();
    final missingTitle = tester.widget<Text>(
      find
          .descendant(of: find.byType(AppBar), matching: find.byType(Text))
          .first,
    );
    expect(missingTitle.data, isEmpty);

    await _dispose(tester);

    await _pumpArticle(tester, <String, dynamic>{
      '_id': 'blank-title',
      'title': '   ',
      'content': 'Another stored body',
    });

    expect(find.text('Another stored body'), findsOneWidget);
    expect(find.text('   '), findsNothing);
    _expectNoInventedArticleTitle();
    final blankTitle = tester.widget<Text>(
      find
          .descendant(of: find.byType(AppBar), matching: find.byType(Text))
          .first,
    );
    expect(blankTitle.data, isEmpty);

    await _dispose(tester);
  });

  testWidgets('a stored title still shows', (tester) async {
    await _pumpArticle(tester, <String, dynamic>{
      '_id': 'stored-title',
      'title': 'Harvest festival',
      'content': 'A stored body',
    });

    expect(find.text('Harvest festival'), findsOneWidget);
    expect(find.text('Article'), findsNothing);
    expect(find.text('Try again'), findsNothing);

    await _dispose(tester);
  });

  testWidgets('missing language is not defaulted to yoruba', (tester) async {
    final source = File(
      'lib/screens/magazine/culture_magazine_enhanced_features.dart',
    ).readAsStringSync();
    expect(source, isNot(contains("language = 'yoruba'")));
    expect(source, isNot(contains('language = "yoruba"')));
    expect(source, isNot(contains("?? 'yoruba'")));
    expect(source, isNot(contains("?? 'Article'")));

    late WidgetRef capturedRef;
    await tester.pumpWidget(
      ProviderScope(
        child: Consumer(
          builder: (context, ref, _) {
            capturedRef = ref;
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    await tester.pump();

    final missingContext = await MagazineEnhancedFeatures.getCulturalContext(
      'article-1',
      'folklore',
      ref: capturedRef,
    );
    final blankContext = await MagazineEnhancedFeatures.getCulturalContext(
      'article-1',
      'folklore',
      ref: capturedRef,
      language: '   ',
    );
    final storedContext = await MagazineEnhancedFeatures.getCulturalContext(
      'article-1',
      'folklore',
      ref: capturedRef,
      language: 'yoruba',
    );
    final missingVocab = await MagazineEnhancedFeatures.extractVocabulary(
      'article-1',
      'stored body',
      ref: capturedRef,
    );
    final blankVocab = await MagazineEnhancedFeatures.extractVocabulary(
      'article-1',
      'stored body',
      ref: capturedRef,
      language: '',
    );
    final storedVocab = await MagazineEnhancedFeatures.extractVocabulary(
      'article-1',
      'stored body',
      ref: capturedRef,
      language: 'yoruba',
    );

    expect(missingContext, isNull);
    expect(blankContext, isNull);
    expect(storedContext, isNull);
    expect(missingVocab, isEmpty);
    expect(blankVocab, isEmpty);
    expect(storedVocab, isEmpty);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();

    await _pumpArticle(tester, <String, dynamic>{
      '_id': 'missing-language',
      'title': 'Stored market story',
      'content': 'A stored body',
    });
    expect(find.text('Stored market story'), findsOneWidget);
    expect(find.text('yoruba'), findsNothing);
    expect(find.text('Yoruba'), findsNothing);
    expect(find.text('Try again'), findsNothing);
    await _dispose(tester);
  });
}
