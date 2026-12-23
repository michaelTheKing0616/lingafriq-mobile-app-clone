import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/onboarding_data_model.dart';
import 'package:lingafriq/providers/shared_preferences_provider.dart';
import 'package:lingafriq/screens/magazine/culture_magazine_enhanced_features.dart';
import 'package:lingafriq/screens/magazine/culture_magazine_screen_enhanced.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _HonestyAdapter implements HttpClientAdapter {
  List<Map<String, dynamic>> listDocs = <Map<String, dynamic>>[];
  List<Map<String, dynamic>> relatedDocs = <Map<String, dynamic>>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (requestStream != null) {
      await requestStream.drain<void>();
    }
    final path = '${options.path} ${options.uri.path}';
    final String body;
    if (path.contains('culture-magazine/articles')) {
      body = jsonEncode(<String, dynamic>{
        'data': <String, dynamic>{
          'docs': listDocs,
          'hasNextPage': false,
          'page': 1,
          'totalPages': 1,
          'totalDocs': listDocs.length,
        },
      });
    } else if (path.contains('culture-magazine')) {
      body = jsonEncode(<String, dynamic>{'data': relatedDocs});
    } else {
      body = '{"data":[]}';
    }
    return ResponseBody.fromString(
      body,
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

Map<String, dynamic> _article({
  required String id,
  required String title,
  String content = 'A stored body',
  String category = 'Folklore',
}) {
  return <String, dynamic>{
    '_id': id,
    'title': title,
    'excerpt': 'A stored excerpt',
    'content': content,
    'category': category,
  };
}

String? _topArticleLanguage(WidgetTester tester) {
  final widgets = tester
      .widgetList<ArticleDetailEnhanced>(find.byType(ArticleDetailEnhanced))
      .toList();
  if (widgets.isEmpty) return null;
  return widgets.last.userLanguage;
}

void _expectLanguageNotInventedEnglish() {
  expect(find.text('Translate to english'), findsNothing);
  expect(find.text('Translate to English'), findsNothing);
  expect(find.text('english'), findsNothing);
  expect(find.text('English'), findsNothing);
  expect(find.text('Yoruba'), findsNothing);
  expect(find.text('General'), findsNothing);
  expect(find.text('Article'), findsNothing);
  expect(find.text('Learner'), findsNothing);
  expect(find.text('User'), findsNothing);
  expect(find.text('Try again'), findsNothing);
}

Future<void> _pumpArticle(
  WidgetTester tester,
  Map<String, dynamic> article, {
  String? userLanguage,
  bool omitLanguage = false,
}) async {
  await _setLargeSurface(tester);
  await tester.pumpWidget(
    _host(
      omitLanguage
          ? ArticleDetailEnhanced(article: article)
          : ArticleDetailEnhanced(
              article: article,
              userLanguage: userLanguage,
            ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
  await tester.pump(const Duration(milliseconds: 400));
  tester.takeException();
}

Future<void> _openRelatedArticle(
  WidgetTester tester,
  String relatedTitle,
) async {
  await _pumpUntil(tester, find.text(relatedTitle));
  await tester.ensureVisible(find.text(relatedTitle));
  await tester.tap(find.text(relatedTitle));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  tester.takeException();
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

  test('missing, null, or blank magazine userLanguage stays empty', () {
    expect(storedMagazineUserLanguage(null), isEmpty);
    expect(storedMagazineUserLanguage(''), isEmpty);
    expect(storedMagazineUserLanguage('   '), isEmpty);
    expect(storedMagazineUserLanguage('yoruba'), 'yoruba');
    expect(storedMagazineUserLanguage('yo'), 'yo');
    expect(storedMagazineUserLanguage('hausa'), 'hausa');
    expect(storedMagazineUserLanguage('english'), 'english');

    final source = File(
      'lib/screens/magazine/culture_magazine_enhanced_features.dart',
    ).readAsStringSync();
    expect(source, isNot(contains("userLanguage = 'english'")));
    expect(source, isNot(contains('userLanguage = "english"')));
    expect(source, isNot(contains("?? 'english'")));
    expect(source, contains('userLanguage: storedUserLanguage'));
  });

  testWidgets('missing or blank userLanguage is not treated as english', (
    tester,
  ) async {
    await _pumpArticle(
      tester,
      _article(id: 'missing-language', title: 'Stored harvest story'),
      omitLanguage: true,
    );

    expect(find.text('Stored harvest story'), findsOneWidget);
    expect(find.text('Translate'), findsOneWidget);
    expect(storedMagazineUserLanguage(_topArticleLanguage(tester)), isEmpty);
    _expectLanguageNotInventedEnglish();
    await _dispose(tester);

    await _pumpArticle(
      tester,
      _article(id: 'null-language', title: 'Stored drum story'),
      userLanguage: null,
    );
    expect(find.text('Stored drum story'), findsOneWidget);
    expect(find.text('Translate'), findsOneWidget);
    expect(storedMagazineUserLanguage(_topArticleLanguage(tester)), isEmpty);
    _expectLanguageNotInventedEnglish();
    await _dispose(tester);

    await _pumpArticle(
      tester,
      _article(id: 'blank-language', title: 'Stored market story'),
      userLanguage: '   ',
    );
    expect(find.text('Stored market story'), findsOneWidget);
    expect(find.text('Translate'), findsOneWidget);
    expect(find.text('Translate to    '), findsNothing);
    _expectLanguageNotInventedEnglish();
    await _dispose(tester);
  });

  testWidgets('stored yoruba, yo, hausa, or english still loads', (
    tester,
  ) async {
    for (final language in <String>['yoruba', 'yo', 'hausa', 'english']) {
      await _pumpArticle(
        tester,
        _article(id: 'stored-$language', title: 'Stored $language story'),
        userLanguage: language,
      );

      expect(find.text('Stored $language story'), findsOneWidget);
      expect(find.text('Translate to $language'), findsOneWidget);
      expect(_topArticleLanguage(tester), language);
      expect(find.text('Try again'), findsNothing);
      await _dispose(tester);
    }
  });

  testWidgets(
    'related-article navigation keeps a missing language empty',
    (tester) async {
      _adapter.relatedDocs = <Map<String, dynamic>>[
        _article(id: 'related-missing', title: 'Related missing language story'),
      ];

      await _pumpArticle(
        tester,
        _article(id: 'parent-missing', title: 'Parent missing language story'),
        omitLanguage: true,
      );
      await _openRelatedArticle(tester, 'Related missing language story');

      expect(find.text('Related missing language story'), findsWidgets);
      expect(
        storedMagazineUserLanguage(_topArticleLanguage(tester)),
        isEmpty,
      );
      expect(find.text('Translate to english'), findsNothing);
      _expectLanguageNotInventedEnglish();
      await _dispose(tester);
    },
  );

  testWidgets(
    'related-article navigation keeps the stored language',
    (tester) async {
      for (final language in <String>['yoruba', 'yo', 'hausa', 'english']) {
        _adapter.relatedDocs = <Map<String, dynamic>>[
          _article(
            id: 'related-$language',
            title: 'Related $language story',
          ),
        ];

        await _pumpArticle(
          tester,
          _article(
            id: 'parent-$language',
            title: 'Parent $language story',
          ),
          userLanguage: language,
        );
        await _openRelatedArticle(tester, 'Related $language story');

        expect(_topArticleLanguage(tester), language);
        expect(find.text('Translate to $language'), findsWidgets);
        expect(find.text('Try again'), findsNothing);
        await _dispose(tester);
      }
    },
  );

  testWidgets(
    'magazine list opens an article with the stored language or none',
    (tester) async {
      await _setLargeSurface(tester);
      _adapter.listDocs = <Map<String, dynamic>>[
        _article(id: 'list-missing', title: 'List missing language story'),
      ];
      _adapter.relatedDocs = <Map<String, dynamic>>[
        _article(id: 'list-related-missing', title: 'List related missing story'),
      ];

      await tester.pumpWidget(_host(const CultureMagazineScreenEnhanced()));
      await _pumpUntil(tester, find.text('List missing language story'));
      await _finishAnimations(tester);
      await tester.tap(find.text('List missing language story'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      tester.takeException();

      expect(find.byType(ArticleDetailEnhanced), findsOneWidget);
      expect(
        storedMagazineUserLanguage(_topArticleLanguage(tester)),
        isEmpty,
      );
      expect(find.text('Translate to english'), findsNothing);
      _expectLanguageNotInventedEnglish();

      await _openRelatedArticle(tester, 'List related missing story');
      expect(
        storedMagazineUserLanguage(_topArticleLanguage(tester)),
        isEmpty,
      );
      expect(find.text('Translate to english'), findsNothing);
      await _dispose(tester);

      SharedPreferences.setMockInitialValues(<String, Object>{
        'onboarding_data': OnboardingData(selectedLanguage: 'yoruba').toJson(),
      });
      _prefs = await SharedPreferences.getInstance();
      _adapter.listDocs = <Map<String, dynamic>>[
        _article(id: 'list-yoruba', title: 'List yoruba language story'),
      ];
      _adapter.relatedDocs = <Map<String, dynamic>>[
        _article(id: 'list-related-yoruba', title: 'List related yoruba story'),
      ];

      await tester.pumpWidget(_host(const CultureMagazineScreenEnhanced()));
      await _pumpUntil(tester, find.text('List yoruba language story'));
      await _pumpUntil(tester, find.byTooltip('Translate to yoruba'));
      await _finishAnimations(tester);
      await tester.tap(find.text('List yoruba language story'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      tester.takeException();

      expect(_topArticleLanguage(tester), 'yoruba');
      expect(find.text('Translate to yoruba'), findsOneWidget);

      await _openRelatedArticle(tester, 'List related yoruba story');
      expect(_topArticleLanguage(tester), 'yoruba');
      expect(find.text('Translate to yoruba'), findsWidgets);
      expect(find.text('Try again'), findsNothing);
      await _dispose(tester);
    },
  );
}
