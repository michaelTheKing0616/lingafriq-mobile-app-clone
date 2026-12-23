import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/roleplay_progress_model.dart';
import 'package:lingafriq/screens/ai_chat/roleplay_progress_dashboard_screen.dart';
import 'package:lingafriq/services/roleplay_progress_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String _modelPath = 'lib/models/roleplay_progress_model.dart';
const String _servicePath = 'lib/services/roleplay_progress_service.dart';
const String _dashboardPath =
    'lib/screens/ai_chat/roleplay_progress_dashboard_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('missing, null, or blank category and difficulty stay unlabeled', () {
    expect(storedRoleplayLabel(null), isEmpty);
    expect(storedRoleplayLabel(''), isEmpty);
    expect(storedRoleplayLabel('   '), isEmpty);

    final ScenarioProgress missing = ScenarioProgress.fromJson(
      <String, dynamic>{
        'scenario_id': 'market',
        'scenario_name': 'Market',
        'language': 'yoruba',
      },
    );
    expect(missing.category, isEmpty);
    expect(missing.difficulty, isEmpty);

    final ScenarioProgress blank = ScenarioProgress.fromJson(<String, dynamic>{
      'scenario_id': 'market',
      'scenario_name': 'Market',
      'language': 'yoruba',
      'category': '   ',
      'difficulty': '',
    });
    expect(blank.category, isEmpty);
    expect(blank.difficulty, isEmpty);

    final RoleplayProgress progress = RoleplayProgress.fromJson(
      <String, dynamic>{
        'scenarios': <String, dynamic>{
          'market': <String, dynamic>{
            'scenario_id': 'market',
            'scenario_name': 'Market',
            'language': 'yoruba',
          },
        },
      },
    );
    expect(progress.currentDifficulty, isEmpty);
    expect(progress.scenarios['market']!.category, isEmpty);
    expect(progress.scenarios['market']!.difficulty, isEmpty);
    expect(RoleplayProgress().currentDifficulty, isEmpty);
  });

  test('stored category and stored A1 still load as those values', () {
    expect(storedRoleplayLabel('shopping'), 'shopping');
    expect(storedRoleplayLabel('  A1  '), 'A1');
    expect(storedRoleplayLabel('general'), 'general');

    final ScenarioProgress stored = ScenarioProgress.fromJson(<String, dynamic>{
      'scenario_id': 'market',
      'scenario_name': 'Market',
      'language': 'yoruba',
      'category': 'shopping',
      'difficulty': 'A1',
    });
    expect(stored.category, 'shopping');
    expect(stored.difficulty, 'A1');

    final RoleplayProgress progress = RoleplayProgress.fromJson(
      <String, dynamic>{
        'current_difficulty': 'A1',
        'scenarios': <String, dynamic>{'market': stored.toJson()},
      },
    );
    expect(progress.currentDifficulty, 'A1');
    expect(progress.scenarios['market']!.difficulty, 'A1');
    expect(progress.scenarios['market']!.category, 'shopping');
  });

  test('roleplay sources do not invent general or A1', () {
    for (final String path in <String>[
      _modelPath,
      _servicePath,
      _dashboardPath,
    ]) {
      final String source = File(path).readAsStringSync();
      expect(source, isNot(contains("?? 'general'")));
      expect(source, isNot(contains('?? "general"')));
      expect(source, isNot(contains("?? 'General'")));
      expect(source, isNot(contains("?? 'A1'")));
      expect(source, isNot(contains('?? "A1"')));
      expect(source, isNot(contains("= 'A1'")));
    }
  });

  test(
    'recording a session without category or difficulty stores neither',
    () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final ProviderContainer container = ProviderContainer();
      addTearDown(container.dispose);
      final RoleplayProgressService service = container.read(
        roleplayProgressServiceProvider,
      );

      await service.recordSession(
        RoleplaySessionResult(
          scenarioId: 'market',
          language: 'yoruba',
          turnCount: 2,
          accuracy: 0.8,
          fluency: 0.7,
          score: 80,
          timeSpent: 30,
          completedAt: DateTime.utc(2026, 1, 1),
          metadata: const <String, dynamic>{'scenario_name': 'Market'},
        ),
      );

      final RoleplayProgress? stored = await service.readStored();
      expect(stored, isNotNull);
      expect(stored!.scenarios['market']!.category, isEmpty);
      expect(stored.scenarios['market']!.difficulty, isEmpty);
      expect(stored.currentDifficulty, isEmpty);
      expect(stored.categoryProgress.containsKey('general'), isFalse);
      expect(stored.categoryProgress.containsKey('General'), isFalse);
      expect(stored.difficultyProgress.containsKey('A1'), isFalse);

      final String raw = (await SharedPreferences.getInstance()).getString(
        'roleplay_progress',
      )!;
      expect(raw, isNot(contains('"general"')));
      expect(raw, isNot(contains('"General"')));
      expect(raw, isNot(contains('"A1"')));
    },
  );

  test('recording a session keeps stored shopping and A1', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);
    final RoleplayProgressService service = container.read(
      roleplayProgressServiceProvider,
    );

    await service.recordSession(
      RoleplaySessionResult(
        scenarioId: 'market',
        language: 'yoruba',
        turnCount: 2,
        accuracy: 0.8,
        fluency: 0.7,
        score: 80,
        timeSpent: 30,
        completedAt: DateTime.utc(2026, 1, 1),
        metadata: const <String, dynamic>{
          'scenario_name': 'Market',
          'category': 'shopping',
          'difficulty': 'A1',
        },
      ),
    );

    final RoleplayProgress? stored = await service.readStored();
    expect(stored, isNotNull);
    expect(stored!.scenarios['market']!.category, 'shopping');
    expect(stored.scenarios['market']!.difficulty, 'A1');
    expect(stored.categoryProgress['shopping'], 1);
    expect(stored.difficultyProgress['A1'], 1);
  });

  testWidgets(
    'missing category and difficulty stay hidden on the progress list',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'roleplay_progress': jsonEncode(<String, dynamic>{
          'scenarios': <String, dynamic>{
            'market': <String, dynamic>{
              'scenario_id': 'market',
              'scenario_name': 'Market',
              'language': 'yoruba',
              'times_completed': 1,
            },
          },
        }),
      });

      await tester.pumpWidget(
        _host(const RoleplayProgressDashboardScreen(language: 'yoruba')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Market'), findsOneWidget);
      expect(find.text('General'), findsNothing);
      expect(find.text('general'), findsNothing);
      expect(find.text('A1'), findsNothing);
      expect(
        find.byKey(RoleplayProgressDashboardScreen.listKey),
        findsOneWidget,
      );
    },
  );

  testWidgets('stored category and stored A1 still show on the progress list', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'roleplay_progress': jsonEncode(<String, dynamic>{
        'current_difficulty': 'A1',
        'scenarios': <String, dynamic>{
          'market': <String, dynamic>{
            'scenario_id': 'market',
            'scenario_name': 'Market',
            'language': 'yoruba',
            'category': 'shopping',
            'difficulty': 'A1',
            'times_completed': 1,
          },
        },
      }),
    });

    await tester.pumpWidget(
      _host(const RoleplayProgressDashboardScreen(language: 'yoruba')),
    );
    await tester.pumpAndSettle();

    expect(find.text('Market'), findsOneWidget);
    expect(find.text('shopping'), findsOneWidget);
    expect(find.text('A1'), findsOneWidget);
  });
}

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
