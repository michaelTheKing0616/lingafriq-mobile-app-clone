import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/vocabulary_progress_model.dart';
import 'package:lingafriq/screens/ai_chat/vocabulary_dashboard_screen.dart';
import 'package:lingafriq/services/vocabulary_progress_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void _expectUnlabeled(String? category) {
  expect(category, anyOf(isNull, isEmpty));
  expect(category, isNot('general'));
  expect(category, isNot('General'));
  expect(category, isNot('pending'));
  expect(category, isNot('0'));
  expect(category, isNot('Classroom'));
  expect(category, isNot('Learner'));
  expect(category, isNot('User'));
  expect(category, isNot('Unknown'));
}

Map<String, dynamic> _masteryJson({Object? category, bool includeCategory = true}) {
  return <String, dynamic>{
    'word': 'pupa',
    'language': 'yo',
    'times_seen': 1,
    'times_correct': 1,
    'mastery_level': 0.5,
    'interval_days': 1,
    'ease_factor': 2.5,
    if (includeCategory) 'category': category,
  };
}

Widget _host(Widget child) {
  return ProviderScope(
    child: ScreenUtilInit(
      designSize: const Size(390, 1600),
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  test('missing, null, or blank category stays unlabeled', () {
    _expectUnlabeled(WordMastery(word: 'pupa', language: 'yo').category);
    _expectUnlabeled(
      WordMastery(word: 'pupa', language: 'yo', category: null).category,
    );
    _expectUnlabeled(
      WordMastery(word: 'pupa', language: 'yo', category: '').category,
    );
    _expectUnlabeled(
      WordMastery(word: 'pupa', language: 'yo', category: '   ').category,
    );

    _expectUnlabeled(
      WordMastery.fromJson(_masteryJson(includeCategory: false)).category,
    );
    _expectUnlabeled(WordMastery.fromJson(_masteryJson(category: null)).category);
    _expectUnlabeled(WordMastery.fromJson(_masteryJson(category: '')).category);
    _expectUnlabeled(
      WordMastery.fromJson(_masteryJson(category: '   ')).category,
    );
    _expectUnlabeled(storedVocabularyProgressCategory(null));
    _expectUnlabeled(storedVocabularyProgressCategory(''));
    _expectUnlabeled(storedVocabularyProgressCategory('   '));
  });

  test('stored colors, animals, food, or family still load', () {
    expect(
      WordMastery.fromJson(_masteryJson(category: 'colors')).category,
      'colors',
    );
    expect(
      WordMastery.fromJson(_masteryJson(category: 'animals')).category,
      'animals',
    );
    expect(WordMastery.fromJson(_masteryJson(category: 'food')).category, 'food');
    expect(
      WordMastery.fromJson(_masteryJson(category: 'family')).category,
      'family',
    );
    expect(
      WordMastery(word: 'aja', language: 'yo', category: 'animals').category,
      'animals',
    );
  });

  test('unlabeled mastery is not stored or counted as general', () {
    final WordMastery unlabeled = WordMastery.fromJson(
      _masteryJson(includeCategory: false),
    );
    expect(unlabeled.toJson().containsKey('category'), isFalse);
    expect(unlabeled.toJson()['category'], isNot('general'));
    expect(unlabeled.toJson()['category'], isNot('General'));

    final VocabularyProgress progress = VocabularyProgress.fromJson(
      <String, dynamic>{
        'language': 'yo',
        'words': <String, dynamic>{
          'pupa': _masteryJson(includeCategory: false),
          'aja': _masteryJson(category: 'animals')..['word'] = 'aja',
        },
      },
    );
    _expectUnlabeled(progress.words['pupa']!.category);
    expect(progress.words['aja']!.category, 'animals');
    expect(progress.categoryCounts.containsKey('general'), isFalse);
    expect(progress.categoryCounts.containsKey('General'), isFalse);
    expect(progress.categoryCounts['animals'], 1);
    expect(progress.getWordsByCategory('general'), isEmpty);
  });

  test('source files do not invent general for a missing category', () {
    const List<String> paths = <String>[
      'lib/models/vocabulary_progress_model.dart',
      'lib/services/vocabulary_progress_service.dart',
      'lib/screens/vocabulary/vocabulary_flashcard_screen.dart',
      'lib/screens/ai_chat/vocabulary_dashboard_screen.dart',
    ];
    for (final String path in paths) {
      final String source = File(path).readAsStringSync();
      expect(source, isNot(contains("= 'general'")), reason: path);
      expect(source, isNot(contains('= "general"')), reason: path);
      expect(source, isNot(contains("?? 'general'")), reason: path);
      expect(source, isNot(contains('?? "general"')), reason: path);
      expect(source, isNot(contains("?? 'General'")), reason: path);
    }
  });

  test('addWord without a category stays unlabeled and stored categories save',
      () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);
    final VocabularyProgressService service = container.read(
      vocabularyProgressServiceProvider,
    );

    await service.addWord(
      VocabularyWord(word: 'pupa', meaning: 'red', language: 'yo'),
    );
    VocabularyProgress progress = await service.loadProgress('yo');
    _expectUnlabeled(progress.words['pupa']!.category);
    expect(progress.categoryCounts.containsKey('general'), isFalse);

    service.clearCache();
    await service.addWord(
      VocabularyWord(word: 'aja', meaning: 'dog', language: 'yo'),
      category: 'animals',
    );
    await service.addWord(
      VocabularyWord(word: 'iyan', meaning: 'food', language: 'yo'),
      category: 'food',
    );
    await service.addWord(
      VocabularyWord(word: 'baba', meaning: 'father', language: 'yo'),
      category: 'family',
    );
    await service.addWord(
      VocabularyWord(word: 'pupa2', meaning: 'red', language: 'yo'),
      category: 'colors',
    );
    await service.addWord(
      VocabularyWord(word: 'omi', meaning: 'water', language: 'yo'),
      category: '   ',
    );

    service.clearCache();
    progress = await service.loadProgress('yo');
    expect(progress.words['aja']!.category, 'animals');
    expect(progress.words['iyan']!.category, 'food');
    expect(progress.words['baba']!.category, 'family');
    expect(progress.words['pupa2']!.category, 'colors');
    _expectUnlabeled(progress.words['omi']!.category);
    _expectUnlabeled(progress.words['pupa']!.category);
  });

  testWidgets(
    'dashboard hides a missing category and still shows a stored one',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final VocabularyProgress progress = VocabularyProgress(
        language: 'yo',
        words: <String, WordMastery>{
          'pupa': WordMastery(word: 'pupa', language: 'yo'),
          'aja': WordMastery(word: 'aja', language: 'yo', category: 'animals'),
        },
        categoryCounts: const <String, int>{'animals': 1},
        totalWordsLearned: 2,
      );

      await tester.pumpWidget(
        _host(
          VocabularyDashboardScreen(
            load: () async => VocabularyDashboardView.ready(progress),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(VocabularyDashboardScreen.contentKey), findsOneWidget);
      expect(find.text('pupa'), findsOneWidget);
      expect(find.text('aja'), findsOneWidget);
      expect(find.text('animals'), findsWidgets);
      expect(find.text('general'), findsNothing);
      expect(find.text('General'), findsNothing);
    },
  );
}
