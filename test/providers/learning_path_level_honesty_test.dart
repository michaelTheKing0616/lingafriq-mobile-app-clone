import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/models/onboarding_data_model.dart';
import 'package:lingafriq/providers/learning_path_provider.dart';
import 'package:lingafriq/providers/onboarding_provider.dart';
import 'package:lingafriq/widgets/learning_path/path_section_banner.dart';

class _SeededOnboarding extends OnboardingNotifier {
  _SeededOnboarding(this.proficiencyLevel);

  final String? proficiencyLevel;

  @override
  OnboardingData build() {
    return OnboardingData(proficiencyLevel: proficiencyLevel);
  }
}

void _expectUnlabeledProficiency(String level) {
  expect(level, isEmpty);
  expect(level, isNot('beginner'));
  expect(level, isNot('Beginner'));
}

void _expectUnlabeledCefr(String cefrLevel) {
  expect(cefrLevel, isEmpty);
  expect(cefrLevel, isNot('A1'));
}

ProviderContainer _containerFor(String? proficiencyLevel) {
  return ProviderContainer(
    overrides: [
      onboardingProvider.overrideWith(
        () => _SeededOnboarding(proficiencyLevel),
      ),
    ],
  );
}

Widget _bannerHost({
  required String cefrLevel,
  String canDoStatement = '',
}) {
  return ScreenUtilInit(
    designSize: const Size(390, 844),
    builder: (_, __) => MaterialApp(
      home: Scaffold(
        body: PathSectionBanner(
          unitName: 'Unit 1',
          cefrLevel: cefrLevel,
          canDoStatement: canDoStatement,
        ),
      ),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('missing proficiency stays unlabeled and is not stored as beginner', () {
    final container = _containerFor(null);
    addTearDown(container.dispose);

    final path = container.read(learningPathProvider);
    _expectUnlabeledProficiency(path.currentLevel);
  });

  test('blank proficiency stays unlabeled and is not stored as beginner', () {
    for (final blank in <String>['', '   ']) {
      final container = _containerFor(blank);
      addTearDown(container.dispose);

      final path = container.read(learningPathProvider);
      _expectUnlabeledProficiency(path.currentLevel);
    }
  });

  test('stored beginner still loads as beginner', () {
    final container = _containerFor('beginner');
    addTearDown(container.dispose);

    expect(container.read(learningPathProvider).currentLevel, 'beginner');
  });

  test('stored intermediate and advanced still load', () {
    for (final level in <String>['intermediate', 'advanced']) {
      final container = _containerFor(level);
      addTearDown(container.dispose);

      expect(container.read(learningPathProvider).currentLevel, level);
    }
  });

  test('missing cefr_band stays unlabeled and is not stored as A1', () {
    final units = pathUnitsByKitFromCandoUnits(<String, dynamic>{
      'yoruba-missing-u1': <String, dynamic>{
        'kit_lang': 'yo',
        'can_dos': <Map<String, dynamic>>[
          <String, dynamic>{'statement_en': 'I can greet.'},
        ],
      },
    });

    expect(units['yo'], isNotNull);
    expect(units['yo'], hasLength(1));
    _expectUnlabeledCefr(units['yo']!.single.cefrLevel);
  });

  test('null or blank cefr_band stays unlabeled and is not stored as A1', () {
    for (final band in <Object?>[null, '', '   ']) {
      final units = pathUnitsByKitFromCandoUnits(<String, dynamic>{
        'yoruba-blank-u1': <String, dynamic>{
          'kit_lang': 'yo',
          'cefr_band': band,
          'can_dos': <Map<String, dynamic>>[
            <String, dynamic>{'statement_en': 'I can greet.'},
          ],
        },
      });

      _expectUnlabeledCefr(units['yo']!.single.cefrLevel);
    }
  });

  test('stored A1 still loads as A1', () {
    final units = pathUnitsByKitFromCandoUnits(<String, dynamic>{
      'yoruba-A1-u1': <String, dynamic>{
        'kit_lang': 'yo',
        'cefr_band': 'A1',
        'can_dos': <Map<String, dynamic>>[
          <String, dynamic>{'statement_en': 'I can greet.'},
        ],
      },
    });

    expect(units['yo']!.single.cefrLevel, 'A1');
  });

  test('stored A2 and B1 still load as that CEFR band', () {
    for (final band in <String>['A2', 'B1']) {
      final units = pathUnitsByKitFromCandoUnits(<String, dynamic>{
        'yoruba-$band-u1': <String, dynamic>{
          'kit_lang': 'yo',
          'cefr_band': band,
        },
      });

      expect(units['yo']!.single.cefrLevel, band);
    }
  });

  test('bundled can-do units keep stored A1, A2, and B1 bands', () {
    final raw = File('assets/data/cando_map.json').readAsStringSync();
    final root = jsonDecode(raw) as Map<String, dynamic>;
    final unitsMap = root['units'] as Map<String, dynamic>;
    final units = pathUnitsByKitFromCandoUnits(unitsMap)['yo'] ?? const [];

    expect(units, isNotEmpty);
    expect(
      units.any((unit) => unit.cefrLevel == 'A1'),
      isTrue,
      reason: 'stored A1 units must still load as A1',
    );
    expect(units.any((unit) => unit.cefrLevel == 'A2'), isTrue);
    expect(units.any((unit) => unit.cefrLevel == 'B1'), isTrue);
  });

  testWidgets(
    'unit banner hides a missing CEFR instead of showing A1',
    (tester) async {
      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(_bannerHost(cefrLevel: ''));
      await tester.pump();

      expect(find.text('Unit 1'), findsOneWidget);
      expect(find.text('A1'), findsNothing);
      expect(find.text('Keep going'), findsOneWidget);
    },
  );

  testWidgets('unit banner still shows a stored A1 band', (tester) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _bannerHost(cefrLevel: 'A1', canDoStatement: 'I can greet.'),
    );
    await tester.pump();

    expect(find.text('A1'), findsOneWidget);
    expect(find.text('I can greet.'), findsOneWidget);
  });

  test('learning path source does not invent beginner or A1 defaults', () {
    final source = File(
      'lib/providers/learning_path_provider.dart',
    ).readAsStringSync();
    expect(source, isNot(contains("?? 'beginner'")));
    expect(source, isNot(contains('?? "beginner"')));
    expect(source, isNot(contains("?? 'A1'")));
    expect(source, isNot(contains('?? "A1"')));
  });
}
