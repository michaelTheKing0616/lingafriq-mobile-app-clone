import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/screens/learning/dialect_preference_screen.dart';
import 'package:lingafriq/services/learning/dialect_preference_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _RecordingDialectPreferenceService extends DialectPreferenceService {
  _RecordingDialectPreferenceService({this.failGet = false});

  bool failGet;
  final List<String?> getUmbrellas = <String?>[];
  final List<String> putUmbrellas = <String>[];
  int getCalls = 0;

  @override
  Future<Map<String, dynamic>?> get({String? umbrellaLanguage}) async {
    getCalls += 1;
    getUmbrellas.add(umbrellaLanguage);
    if (failGet) {
      throw Exception('dialect preference unavailable');
    }
    final language = umbrellaLanguage?.trim();
    if (language == null || language.isEmpty) return null;
    final tag = await readCachedPreferredTag(language);
    if (tag == null) return null;
    return <String, dynamic>{
      'umbrellaLanguage': language.toLowerCase(),
      'preferredDialectTag': tag,
      'source': 'cache',
    };
  }

  @override
  Future<void> put({
    required String umbrellaLanguage,
    required String preferredDialectTag,
    double confidence = 0.6,
    double exposureScore = 0,
  }) async {
    putUmbrellas.add(umbrellaLanguage);
  }
}

Widget _app({required Widget home, Object? routeArguments}) {
  return ScreenUtilInit(
    designSize: const Size(390, 844),
    builder: (_, __) => MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: routeArguments == null
          ? home
          : Navigator(
              onGenerateRoute: (_) => MaterialPageRoute<void>(
                settings: RouteSettings(arguments: routeArguments),
                builder: (_) => home,
              ),
            ),
    ),
  );
}

Future<void> _pumpScreen(
  WidgetTester tester, {
  required DialectPreferenceScreen screen,
  Object? routeArguments,
}) async {
  await tester.binding.setSurfaceSize(const Size(390, 844));
  await ScreenUtil.ensureScreenSize();
  await tester.pumpWidget(_app(home: screen, routeArguments: routeArguments));
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('DialectPreferenceScreen.umbrellaLanguageFromArgs', () {
    test('null or blank arguments do not return yo', () {
      expect(DialectPreferenceScreen.umbrellaLanguageFromArgs(null), isNull);
      expect(
        DialectPreferenceScreen.umbrellaLanguageFromArgs({
          'umbrellaLanguage': '  ',
        }),
        isNull,
      );
      expect(
        DialectPreferenceScreen.umbrellaLanguageFromArgs(<String, Object>{}),
        isNull,
      );
    });

    test('explicit HA still becomes ha', () {
      expect(
        DialectPreferenceScreen.umbrellaLanguageFromArgs({
          'umbrellaLanguage': 'HA',
        }),
        'ha',
      );
    });

    test('explicit yo still loads as yo', () {
      expect(
        DialectPreferenceScreen.umbrellaLanguageFromArgs({
          'umbrellaLanguage': 'yo',
        }),
        'yo',
      );
    });
  });

  group('DialectPreferenceScreen.dialectUmbrellaLanguage', () {
    test('missing or blank language does not become yo', () {
      expect(DialectPreferenceScreen.dialectUmbrellaLanguage(null), isNull);
      expect(DialectPreferenceScreen.dialectUmbrellaLanguage(''), isNull);
      expect(DialectPreferenceScreen.dialectUmbrellaLanguage('  '), isNull);
    });

    test('stored yo and Yoruba slugs map to yo', () {
      expect(DialectPreferenceScreen.dialectUmbrellaLanguage('yo'), 'yo');
      expect(DialectPreferenceScreen.dialectUmbrellaLanguage('yoruba'), 'yo');
      expect(DialectPreferenceScreen.dialectUmbrellaLanguage('Yoruba'), 'yo');
    });

    test('other stored slugs map only to known ISO codes', () {
      expect(DialectPreferenceScreen.dialectUmbrellaLanguage('hausa'), 'ha');
      expect(DialectPreferenceScreen.dialectUmbrellaLanguage('igbo'), 'ig');
      expect(DialectPreferenceScreen.dialectUmbrellaLanguage('swahili'), 'sw');
      expect(DialectPreferenceScreen.dialectUmbrellaLanguage('zulu'), 'zu');
      expect(DialectPreferenceScreen.dialectUmbrellaLanguage('amharic'), 'am');
    });

    test('unknown stored slug is not rewritten to yo', () {
      expect(DialectPreferenceScreen.dialectUmbrellaLanguage('xhosa'), 'xhosa');
      expect(
        DialectPreferenceScreen.dialectUmbrellaLanguage('klingon'),
        'klingon',
      );
    });
  });

  testWidgets('missing language does not call get or put with yo', (
    tester,
  ) async {
    final service = _RecordingDialectPreferenceService();
    await _pumpScreen(
      tester,
      screen: DialectPreferenceScreen(service: service),
    );

    expect(service.getUmbrellas, isEmpty);
    expect(service.putUmbrellas, isEmpty);
    expect(find.text('Yoruba'), findsNothing);
    expect(find.text('yo'), findsNothing);
    expect(find.text('Retry'), findsNothing);

    await tester.tap(find.text('Submit'));
    await tester.pumpAndSettle();

    expect(service.getUmbrellas.where((u) => u == 'yo'), isEmpty);
    expect(service.putUmbrellas.where((u) => u == 'yo'), isEmpty);
    expect(service.putUmbrellas, isEmpty);
  });

  testWidgets('stored learning_language is used when args are missing', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'learning_language': 'ha',
      'learning_dialect_preferred_tag_v1_ha': 'ha-kano',
    });
    final service = _RecordingDialectPreferenceService();
    await _pumpScreen(
      tester,
      screen: DialectPreferenceScreen(service: service),
    );

    expect(service.getUmbrellas, ['ha']);
    expect(service.getUmbrellas, isNot(contains('yo')));
    expect(find.text('ha-kano'), findsWidgets);
    expect(find.text('Yoruba'), findsNothing);
  });

  testWidgets('stored yo still loads Yoruba dialect preference', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'learning_language': 'yo',
      'learning_dialect_preferred_tag_v1_yo': 'yo-lagos',
    });
    final service = _RecordingDialectPreferenceService();
    await _pumpScreen(
      tester,
      screen: DialectPreferenceScreen(service: service),
    );

    expect(service.getUmbrellas, ['yo']);
    expect(find.text('yo-lagos'), findsWidgets);
  });

  testWidgets(
    'stored yoruba loads the yo dialect cache and does not call get or put with a missing language',
    (tester) async {
      SharedPreferences.setMockInitialValues({
        'learning_language': 'yoruba',
        'learning_dialect_preferred_tag_v1_yo': 'yo-lagos',
      });
      final service = _RecordingDialectPreferenceService();
      await _pumpScreen(
        tester,
        screen: DialectPreferenceScreen(service: service),
      );

      expect(service.getUmbrellas, ['yo']);
      expect(service.getUmbrellas, isNot(contains(null)));
      expect(service.getUmbrellas, isNot(contains('')));
      expect(service.getUmbrellas, isNot(contains('yoruba')));
      expect(find.text('yo-lagos'), findsWidgets);
      expect(find.text('Yoruba'), findsNothing);

      await tester.tap(find.text('Submit'));
      await tester.pumpAndSettle();

      expect(service.putUmbrellas, ['yo']);
      expect(service.putUmbrellas, isNot(contains('yoruba')));
    },
  );

  testWidgets('stored Yoruba also loads and saves as yo', (tester) async {
    SharedPreferences.setMockInitialValues({
      'learning_language': 'Yoruba',
      'learning_dialect_preferred_tag_v1_yo': 'yo-ibadan',
    });
    final service = _RecordingDialectPreferenceService();
    await _pumpScreen(
      tester,
      screen: DialectPreferenceScreen(service: service),
    );

    expect(service.getUmbrellas, ['yo']);
    expect(find.text('yo-ibadan'), findsWidgets);

    await tester.tap(find.text('Submit'));
    await tester.pumpAndSettle();

    expect(service.putUmbrellas, ['yo']);
  });

  testWidgets('stored hausa loads ha', (tester) async {
    SharedPreferences.setMockInitialValues({
      'learning_language': 'hausa',
      'learning_dialect_preferred_tag_v1_ha': 'ha-kano',
    });
    final service = _RecordingDialectPreferenceService();
    await _pumpScreen(
      tester,
      screen: DialectPreferenceScreen(service: service),
    );

    expect(service.getUmbrellas, ['ha']);
    expect(service.getUmbrellas, isNot(contains('yo')));
    expect(find.text('ha-kano'), findsWidgets);
    expect(find.text('Yoruba'), findsNothing);
  });

  testWidgets('missing language still does not become yo', (tester) async {
    final service = _RecordingDialectPreferenceService();
    await _pumpScreen(
      tester,
      screen: DialectPreferenceScreen(
        service: service,
        loadStoredLanguage: () async => null,
      ),
    );

    expect(service.getUmbrellas, isEmpty);
    expect(service.putUmbrellas, isEmpty);
    expect(find.text('yo'), findsNothing);
    expect(find.text('Yoruba'), findsNothing);

    await tester.tap(find.text('Submit'));
    await tester.pumpAndSettle();

    expect(service.getUmbrellas.where((u) => u == 'yo'), isEmpty);
    expect(service.putUmbrellas, isEmpty);
  });

  testWidgets('unknown stored slug is not rewritten to yo', (tester) async {
    SharedPreferences.setMockInitialValues({
      'learning_language': 'xhosa',
      'learning_dialect_preferred_tag_v1_yo': 'yo-lagos',
      'learning_dialect_preferred_tag_v1_xhosa': 'xh-eastern',
    });
    final service = _RecordingDialectPreferenceService();
    await _pumpScreen(
      tester,
      screen: DialectPreferenceScreen(service: service),
    );

    expect(service.getUmbrellas, ['xhosa']);
    expect(service.getUmbrellas, isNot(contains('yo')));
    expect(find.text('xh-eastern'), findsWidgets);
    expect(find.text('yo-lagos'), findsNothing);
    expect(find.text('Yoruba'), findsNothing);
  });

  testWidgets('explicit HA route arg still loads ha', (tester) async {
    SharedPreferences.setMockInitialValues({
      'learning_dialect_preferred_tag_v1_ha': 'ha-kano',
    });
    final service = _RecordingDialectPreferenceService();
    await _pumpScreen(
      tester,
      screen: DialectPreferenceScreen(service: service),
      routeArguments: const {'umbrellaLanguage': 'HA'},
    );

    expect(service.getUmbrellas, ['ha']);
    expect(find.text('ha-kano'), findsWidgets);
  });

  testWidgets('failed load shows Retry and Retry reruns the load', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'learning_language': 'yo'});
    final service = _RecordingDialectPreferenceService(failGet: true);
    await _pumpScreen(
      tester,
      screen: DialectPreferenceScreen(service: service),
    );

    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
    expect(find.text('Try Again'), findsNothing);
    final loadsBeforeRetry = service.getCalls;
    expect(loadsBeforeRetry, greaterThan(0));

    service.failGet = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(service.getCalls, greaterThan(loadsBeforeRetry));
    expect(find.text('Retry'), findsNothing);
  });
}
