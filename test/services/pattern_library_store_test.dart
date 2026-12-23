import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/screens/grammar/pattern_library_section.dart';
import 'package:lingafriq/services/learning/pattern_library_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('a solved case unlocks its stored pattern once', () async {
    expect(
      await PatternLibraryStore.unlock(
        pattern: ' Subject–verb concord ',
        language: 'Yoruba',
        caseId: 'c1',
      ),
      isTrue,
    );
    expect(
      await PatternLibraryStore.unlock(
        pattern: 'Subject–verb concord',
        language: 'yoruba',
        caseId: 'c2',
      ),
      isFalse,
    );
    final stored = await PatternLibraryStore.load();
    expect(stored.map((p) => p.pattern), ['Subject–verb concord']);
    expect(stored.single.caseId, 'c1');
  });

  test('a missing or blank pattern unlocks nothing', () async {
    expect(
      await PatternLibraryStore.unlock(
        pattern: null,
        language: 'Igbo',
        caseId: 'c3',
      ),
      isFalse,
    );
    expect(
      await PatternLibraryStore.unlock(
        pattern: '   ',
        language: 'Igbo',
        caseId: 'c4',
      ),
      isFalse,
    );
    expect(await PatternLibraryStore.load(), isEmpty);
  });

  testWidgets('Pattern Library section is hidden until a pattern is unlocked',
      (tester) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, __) =>
            const MaterialApp(home: Scaffold(body: PatternLibrarySection())),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(PatternLibrarySection.sectionKey), findsNothing);

    await tester.runAsync(() => PatternLibraryStore.unlock(
          pattern: 'Past tense marker',
          language: 'Swahili',
          caseId: 'c5',
        ));
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, __) => const MaterialApp(
          home: Scaffold(body: PatternLibrarySection(key: ValueKey('again'))),
        ),
      ),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(PatternLibrarySection.sectionKey), findsOneWidget);
    expect(find.text('Past tense marker'), findsOneWidget);
    expect(find.text('Pattern Library'), findsOneWidget);
  });
}
