import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/models/language_response.dart';
import 'package:lingafriq/screens/dashboard/dashboard_screen_material3.dart';

Language _lang({
  required int id,
  required String name,
  int completed = 0,
  int total = 10,
  int score = 0,
  bool published = true,
}) {
  return Language(
    id: id,
    total_score: score,
    total_count: total,
    completed: completed,
    name: name,
    background: '',
    Inrtoduction: '',
    is_published: published,
    is_featured: false,
    level_language: 'A1',
  );
}

void main() {
  test('continue learning picks the furthest in-progress published language', () {
    final next = pickContinueLearningLanguage([
      _lang(id: 1, name: 'Yoruba', completed: 2),
      _lang(id: 2, name: 'Swahili', completed: 6),
      _lang(id: 3, name: 'Zulu', completed: 9, published: false),
    ]);
    expect(next?.name, 'Swahili');
  });

  test('continue learning starts a named course when none is in progress', () {
    final next = pickContinueLearningLanguage([
      _lang(id: 1, name: 'Yoruba'),
      _lang(id: 2, name: 'Swahili', completed: 10),
    ]);
    expect(next?.name, 'Yoruba');
  });

  test('continue learning is empty when no published course exists', () {
    expect(pickContinueLearningLanguage(const []), isNull);
    expect(
      pickContinueLearningLanguage([
        _lang(id: 1, name: 'Hidden', published: false),
      ]),
      isNull,
    );
  });

  test('offline continue learning failure uses Retry action label', () {
    final source = File(
      'lib/screens/dashboard/dashboard_screen_material3.dart',
    ).readAsStringSync();
    expect(
      source,
      contains('You are offline. Continue Learning needs a connection.'),
    );
    final failureStart = source.indexOf('Widget _continueLearningFailure');
    expect(failureStart, greaterThan(-1));
    final failureBody = source.substring(
      failureStart,
      failureStart + 900,
    );
    expect(failureBody, contains("const Text('Retry')"));
    expect(failureBody, isNot(contains("const Text('Try again')")));
    expect(failureBody, contains('StreamErrorWidget'));
  });

  test('dashboard source no longer uses the continue placeholder', () {
    final source = File(
      'lib/screens/dashboard/dashboard_screen_material3.dart',
    ).readAsStringSync();
    expect(source, isNot(contains('_placeholderContinueLearning')));
    expect(source, isNot(contains('Start a course to see progress')));
    expect(source, contains('No course in progress'));
  });

  test('modern dashboard stays unrouted', () {
    final tabs = File(
      'lib/screens/tabs_view/tabs_view_material3.dart',
    ).readAsStringSync();
    expect(tabs, contains('DashboardScreenMaterial3'));
    expect(tabs, isNot(contains('ModernDashboardScreen')));
    expect(
      File('lib/screens/dashboard/modern_dashboard_screen.dart').existsSync(),
      isTrue,
    );
  });
}
