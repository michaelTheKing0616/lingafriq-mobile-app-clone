import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/providers/shared_preferences_provider.dart';
import 'package:lingafriq/screens/vocabulary/living_dictionary_screen.dart';
import 'package:lingafriq/services/learning/living_dictionary_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeDictionary extends LivingDictionaryService {
  final List<String?> listedLanguages = <String?>[];
  final List<String> savedLanguages = <String>[];

  @override
  Future<LivingDictionaryListResult> listEntries({
    String? sourceMediaId,
    String? language,
    String? query,
    String? before,
    int limit = 200,
  }) async {
    listedLanguages.add(language);
    return const LivingDictionaryListResult(entries: []);
  }

  @override
  Future<Map<String, dynamic>> addEntry({
    required String language,
    required String lemma,
    String? translation,
    String? sourceMediaId,
    int? startMs,
    int? endMs,
    String? context,
    bool idiom = false,
    String? entrySource,
    String? reviewStatus,
    String? pronunciation,
    String? example,
    String? toneMarks,
    String? audioUrl,
    bool consentAcknowledged = true,
  }) async {
    savedLanguages.add(language);
    return <String, dynamic>{'language': language, 'lemma': lemma};
  }
}

Future<Widget> _app(
  Widget home, {
  Map<String, Object> prefsValues = const <String, Object>{},
}) async {
  SharedPreferences.setMockInitialValues(prefsValues);
  final prefs = await SharedPreferences.getInstance();
  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(
        SharedPreferencesProvider(prefs),
      ),
    ],
    child: ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (_, __) => MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    ),
  );
}

Future<void> _pumpDictionary(WidgetTester tester) async {
  await tester.pump();
  await tester.pump();
  await tester.pump();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'Living Dictionary with no stored language does not request or save yo',
    (tester) async {
      final _FakeDictionary dictionary = _FakeDictionary();
      await tester.pumpWidget(
        await _app(LivingDictionaryScreen(dictionary: dictionary)),
      );
      await _pumpDictionary(tester);
      expect(
        find.byKey(const Key('living_dictionary_language_missing')),
        findsOneWidget,
      );
      expect(find.text(kLivingDictionaryLanguageMissing), findsOneWidget);
      expect(dictionary.listedLanguages, isEmpty);
      expect(dictionary.savedLanguages, isEmpty);
      expect(find.text('yo'), findsNothing);
      expect(find.textContaining('Yoruba'), findsNothing);
      expect(find.byTooltip('Add entry'), findsNothing);
    },
  );

  testWidgets(
    'Living Dictionary with a stored language still uses that language',
    (tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final _FakeDictionary dictionary = _FakeDictionary();
      await tester.pumpWidget(
        await _app(
          LivingDictionaryScreen(dictionary: dictionary),
          prefsValues: const {'learning_language': 'hausa'},
        ),
      );
      await _pumpDictionary(tester);
      expect(dictionary.listedLanguages, isNotEmpty);
      expect(dictionary.listedLanguages, everyElement('hausa'));
      expect(dictionary.listedLanguages, isNot(contains('yo')));
      expect(
        find.byKey(const Key('living_dictionary_language_missing')),
        findsNothing,
      );
      expect(find.byType(FloatingActionButton), findsOneWidget);

      tester
          .widget<FloatingActionButton>(find.byType(FloatingActionButton))
          .onPressed!();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      final TextField languageField = tester.widget<TextField>(
        find.byWidgetPredicate(
          (Widget widget) =>
              widget is TextField &&
              widget.decoration?.labelText == 'Language code',
        ),
      );
      expect(languageField.controller?.text, 'hausa');
      await tester.enterText(
        find.byWidgetPredicate(
          (Widget widget) =>
              widget is TextField &&
              widget.decoration?.labelText == 'Word or phrase',
        ),
        'sannu',
      );
      await tester.tap(find.text('Save'));
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(dictionary.savedLanguages, <String>['hausa']);
      expect(dictionary.savedLanguages, isNot(contains('yo')));
    },
  );

  testWidgets('failed Living Dictionary language load shows Retry', (
    tester,
  ) async {
    var attempts = 0;
    final _FakeDictionary dictionary = _FakeDictionary();
    await tester.pumpWidget(
      await _app(
        LivingDictionaryScreen(
          dictionary: dictionary,
          loadStoredLanguage: () async {
            attempts += 1;
            if (attempts == 1) {
              throw Exception('prefs unavailable');
            }
            return 'igbo';
          },
        ),
      ),
    );
    await _pumpDictionary(tester);
    expect(
      find.byKey(const Key('living_dictionary_language_error')),
      findsOneWidget,
    );
    expect(find.text(kLivingDictionaryLanguageRetry), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
    expect(find.text('Try Again'), findsNothing);
    expect(dictionary.listedLanguages, isEmpty);
    await tester.tap(find.byKey(const Key('living_dictionary_language_retry')));
    await _pumpDictionary(tester);
    expect(dictionary.listedLanguages, <String?>['igbo']);
    expect(attempts, 2);
  });
}
