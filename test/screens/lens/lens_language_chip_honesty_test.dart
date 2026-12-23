import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/profile_model.dart';
import 'package:lingafriq/screens/lens/lens_language_chip.dart';
import 'package:lingafriq/screens/lens/lens_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _host(Widget child) {
  return ProviderScope(
    child: MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    ),
  );
}

ProfileModel _profile(String? learningLanguage) {
  return ProfileModel(
    id: 1,
    email: 'a@b.c',
    username: 'u',
    first_name: 'f',
    last_name: 'l',
    is_current_user: true,
    rank: 1,
    nationality: 'ng',
    agree_to_privacy_terms: true,
    avatar: null,
    completed_point: 0,
    learningLanguage: learningLanguage,
  );
}

Future<void> _pumpLens(
  WidgetTester tester, {
  required String fallbackLanguage,
  Map<String, Object> prefs = const <String, Object>{},
  Future<List<String>> Function()? loadLanguageCodes,
}) async {
  SharedPreferences.setMockInitialValues(prefs);
  await tester.pumpWidget(
    _host(
      LensScreen(
        fallbackLanguage: fallbackLanguage,
        skipCameraInit: true,
        debugPreview: const ColoredBox(color: Color(0xff222222)),
        loadLanguageCodes: loadLanguageCodes,
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
}

void _expectNotInventedYoruba() {
  expect(find.text('Yoruba'), findsNothing);
  expect(find.text('YO'), findsNothing);
  expect(find.text('yo'), findsNothing);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('lensProfileLanguageCodes honesty', () {
    test('missing profile language stays empty', () {
      expect(lensProfileLanguageCodes(), isEmpty);
      expect(lensProfileLanguageCodes(profile: _profile(null)), isEmpty);
    });

    test('blank stored language stays empty', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'learning_language': '  ',
        'profile_learning_languages': <String>['', '   '],
      });
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      expect(
        lensProfileLanguageCodes(profile: _profile(''), prefs: prefs),
        isEmpty,
      );
    });

    test('stored igbo, hausa, yoruba, and yo stay themselves', () async {
      expect(
        lensProfileLanguageCodes(profile: _profile('igbo')),
        <String>['igbo'],
      );
      expect(
        lensProfileLanguageCodes(profile: _profile('hausa')),
        <String>['hausa'],
      );
      expect(
        lensProfileLanguageCodes(profile: _profile('yoruba')),
        <String>['yoruba'],
      );

      SharedPreferences.setMockInitialValues(<String, Object>{
        'learning_language': 'yo',
      });
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      expect(lensProfileLanguageCodes(prefs: prefs), <String>['yoruba']);
    });

    test('unknown stored code is not rewritten to yoruba', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'learning_language': 'not-a-language',
      });
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      expect(
        lensProfileLanguageCodes(
          profile: _profile('klingon'),
          prefs: prefs,
        ),
        isEmpty,
      );
    });
  });

  group('resolveLensLanguageCode honesty', () {
    test('missing stored, session, and route language stays missing', () {
      expect(
        resolveLensLanguageCode(profileCodes: const <String>[]),
        isNull,
      );
      expect(
        resolveLensLanguageCode(
          profileCodes: const <String>[],
          sessionLanguage: '  ',
          routeLanguage: '',
        ),
        isNull,
      );
    });

    test('explicit route hausa still works when nothing is stored', () {
      expect(
        resolveLensLanguageCode(
          profileCodes: const <String>[],
          routeLanguage: 'hausa',
        ),
        'hausa',
      );
    });

    test('stored learner language still wins', () {
      expect(
        resolveLensLanguageCode(
          profileCodes: const <String>['igbo'],
          routeLanguage: 'hausa',
        ),
        'igbo',
      );
    });
  });

  testWidgets('language chip does not invent Yoruba when unlabeled', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: LensLanguageChip(
            selectedCode: '',
            profileCodes: <String>[],
            onSelected: _noopSelect,
          ),
        ),
      ),
    );
    _expectNotInventedYoruba();
    expect(find.text('Yoruba'), findsNothing);
  });

  testWidgets(
    'Lens with no stored or route language does not open as Yoruba',
    (tester) async {
      await _pumpLens(tester, fallbackLanguage: '');
      _expectNotInventedYoruba();
      expect(find.byType(LensLanguageChip), findsNothing);
      expect(find.text('Unavailable'), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
    },
  );

  testWidgets('Lens stored hausa still shows Hausa', (tester) async {
    await _pumpLens(
      tester,
      fallbackLanguage: '',
      prefs: const <String, Object>{'learning_language': 'hausa'},
    );
    expect(find.text('Hausa'), findsOneWidget);
    _expectNotInventedYoruba();
  });

  testWidgets('Lens stored yoruba still shows Yoruba', (tester) async {
    await _pumpLens(
      tester,
      fallbackLanguage: '',
      prefs: const <String, Object>{'learning_language': 'yoruba'},
    );
    expect(find.text('Yoruba'), findsOneWidget);
  });

  testWidgets('Lens stored yo still shows Yoruba', (tester) async {
    await _pumpLens(
      tester,
      fallbackLanguage: '',
      prefs: const <String, Object>{'learning_language': 'yo'},
    );
    expect(find.text('Yoruba'), findsOneWidget);
  });

  testWidgets('Lens route hausa still works when nothing is stored', (
    tester,
  ) async {
    await _pumpLens(tester, fallbackLanguage: 'hausa');
    expect(find.text('Hausa'), findsOneWidget);
    _expectNotInventedYoruba();
  });

  testWidgets('failed Lens language load shows Retry', (tester) async {
    var loads = 0;
    await _pumpLens(
      tester,
      fallbackLanguage: '',
      loadLanguageCodes: () async {
        loads += 1;
        if (loads == 1) {
          throw StateError('language load failed');
        }
        return <String>['hausa'];
      },
    );
    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
    _expectNotInventedYoruba();
    expect(find.byType(LensLanguageChip), findsNothing);

    await tester.tap(find.text('Retry'));
    await tester.pump();
    await tester.pump();
    expect(loads, 2);
    expect(find.text('Hausa'), findsOneWidget);
    expect(find.text('Retry'), findsNothing);
  });
}

void _noopSelect(String _) {}
