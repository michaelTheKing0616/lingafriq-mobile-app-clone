import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/curriculum_model.dart';
import 'package:lingafriq/providers/base_provider.dart';
import 'package:lingafriq/providers/curriculum_provider.dart';
import 'package:lingafriq/screens/curriculum/authentic_curriculum_entry_screen.dart';
import 'package:lingafriq/screens/curriculum/curriculum_screen_material3.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _LoadedBundleCurriculumProvider extends CurriculumProvider {
  final Curriculum _bundle = Curriculum(
    meta: CurriculumMeta(
      title: 'test',
      generatedAt: DateTime(2026),
      languages: const ['yoruba', 'hausa'],
      levels: const ['A1'],
    ),
    languages: {
      'yoruba': {
        'A1': [
          CurriculumUnit(
            unit: 1,
            title: 'Greetings',
            lessons: const [],
            unitQuiz: const [],
          ),
        ],
      },
      'hausa': {
        'A1': [
          CurriculumUnit(
            unit: 1,
            title: 'Gaisuwa',
            lessons: const [],
            unitQuiz: const [],
          ),
        ],
      },
    },
  );

  @override
  Curriculum? get curriculum => _bundle;

  @override
  BaseProviderState build() => BaseProviderState();

  @override
  Future<void> loadCurriculumFromBundle({bool useExpanded = false}) async {}
}

Widget _host(Widget child) {
  return ProviderScope(
    overrides: [
      curriculumProvider.overrideWith(_LoadedBundleCurriculumProvider.new),
    ],
    child: ScreenUtilInit(
      designSize: const Size(1600, 2400),
      builder: (_, __) => MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: child,
      ),
    ),
  );
}

void _expectNotInventedYoruba() {
  expect(find.text('Yoruba'), findsNothing);
  expect(find.text('yoruba'), findsNothing);
  expect(find.text('yo'), findsNothing);
}

String? _selectedCurriculumLanguage(WidgetTester tester) {
  final Finder dropdowns = find.byType(DropdownButtonFormField<String>);
  if (dropdowns.evaluate().isEmpty) return null;
  return tester
      .widget<DropdownButtonFormField<String>>(dropdowns.first)
      .initialValue;
}

Future<void> _pumpCurriculum(WidgetTester tester, Widget screen) async {
  tester.view.physicalSize = const Size(1600, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(_host(screen));
  await tester.pump();
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 4));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('curriculum screen does not invent a yoruba language default', () {
    final String source = File(
      'lib/screens/curriculum/curriculum_screen_material3.dart',
    ).readAsStringSync();
    expect(source, isNot(contains("?? 'yoruba'")));
    expect(source, isNot(contains('?? "yoruba"')));
    expect(source, isNot(contains("?? 'yo'")));
  });

  testWidgets(
    'CurriculumScreenMaterial3 missing language stays unlabeled',
    (WidgetTester tester) async {
      await _pumpCurriculum(tester, const CurriculumScreenMaterial3());
      _expectNotInventedYoruba();
      expect(_selectedCurriculumLanguage(tester), isNull);
      expect(find.text('Unavailable'), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
      expect(find.text('Try Again'), findsNothing);
      await _unmount(tester);
    },
  );

  testWidgets(
    'CurriculumScreenMaterial3 blank language stays unlabeled',
    (WidgetTester tester) async {
      await _pumpCurriculum(
        tester,
        const CurriculumScreenMaterial3(initialLanguage: '  '),
      );
      _expectNotInventedYoruba();
      expect(_selectedCurriculumLanguage(tester), isNull);
      expect(find.text('Unavailable'), findsOneWidget);
      await _unmount(tester);
    },
  );

  testWidgets(
    'CurriculumScreenMaterial3 stored hausa still opens hausa',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'learning_language': 'hausa',
      });
      await _pumpCurriculum(tester, const CurriculumScreenMaterial3());
      expect(_selectedCurriculumLanguage(tester), 'hausa');
      expect(find.text('Unavailable'), findsNothing);
      await _unmount(tester);
    },
  );

  testWidgets(
    'CurriculumScreenMaterial3 stored yoruba still opens yoruba',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'learning_language': 'yoruba',
      });
      await _pumpCurriculum(tester, const CurriculumScreenMaterial3());
      expect(_selectedCurriculumLanguage(tester), 'yoruba');
      await _unmount(tester);
    },
  );

  testWidgets(
    'CurriculumScreenMaterial3 stored yo still opens yoruba',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'learning_language': 'yo',
      });
      await _pumpCurriculum(tester, const CurriculumScreenMaterial3());
      expect(_selectedCurriculumLanguage(tester), 'yoruba');
      await _unmount(tester);
    },
  );

  testWidgets(
    'CurriculumScreenMaterial3 explicit initialLanguage still wins',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'learning_language': 'hausa',
      });
      await _pumpCurriculum(
        tester,
        const CurriculumScreenMaterial3(initialLanguage: 'yoruba'),
      );
      expect(_selectedCurriculumLanguage(tester), 'yoruba');
      await _unmount(tester);
    },
  );

  testWidgets(
    'CurriculumScreenMaterial3 failed language load shows Retry',
    (WidgetTester tester) async {
      var loads = 0;
      await _pumpCurriculum(
        tester,
        CurriculumScreenMaterial3(
          loadStoredLanguage: () async {
            loads += 1;
            if (loads == 1) {
              throw StateError('language load failed');
            }
            return 'hausa';
          },
        ),
      );
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
      expect(find.text('Try Again'), findsNothing);
      _expectNotInventedYoruba();
      expect(_selectedCurriculumLanguage(tester), isNull);

      await tester.tap(find.text('Retry'));
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(loads, 2);
      expect(_selectedCurriculumLanguage(tester), 'hausa');
      await _unmount(tester);
    },
  );

  testWidgets(
    'AuthenticCurriculumEntryScreen missing language does not open as yoruba',
    (WidgetTester tester) async {
      await _pumpCurriculum(tester, const AuthenticCurriculumEntryScreen());
      expect(find.text('Open bundled track'), findsOneWidget);
      _expectNotInventedYoruba();

      await tester.tap(find.text('Open bundled track'));
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      _expectNotInventedYoruba();
      expect(_selectedCurriculumLanguage(tester), isNull);
      expect(find.text('Unavailable'), findsOneWidget);
      await _unmount(tester);
    },
  );

  testWidgets(
    'AuthenticCurriculumEntryScreen stored hausa still opens hausa',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'learning_language': 'hausa',
      });
      await _pumpCurriculum(tester, const AuthenticCurriculumEntryScreen());
      await tester.tap(find.text('Open bundled track'));
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(_selectedCurriculumLanguage(tester), 'hausa');
      await _unmount(tester);
    },
  );
}
