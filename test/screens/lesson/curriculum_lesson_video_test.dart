import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/models/curriculum_model.dart';
import 'package:lingafriq/screens/lesson/authentic_lesson_flow_screen.dart';
import 'package:lingafriq/screens/lesson/authentic_lesson_stages.dart';
import 'package:lingafriq/utils/media_url_resolver.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _assets = [
  'assets/data/lingafriq_authentic_curriculum_a1_c2.json',
  'assets/data/lingafriq_authentic_curriculum_a1.json',
];
const _expected =
    'https://admin.lingafriq.com/media/lesson/Session_01_Lesson_01.mp4';

Map<String, dynamic> _load(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

Widget _wrap(CurriculumLesson lesson) => ScreenUtilInit(
      designSize: const Size(390, 844),
      builder: (_, __) => ProviderScope(
        child: MaterialApp(
          home: AuthenticLessonFlowScreen(
            lesson: lesson,
            language: 'nigerian_pidgin',
            level: 'A1',
          ),
        ),
      ),
    );

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  for (final path in _assets) {
    test('$path maps verified session videos to matching lessons', () {
      final data = _load(path);
      final pattern = RegExp(
        r'^https://admin\.lingafriq\.com/media/lesson/Session_(\d{2})_Lesson_(\d{2})\.mp4$',
      );
      final mapped = <String>[];
      final languages = data['languages'] as Map<String, dynamic>;
      for (final language in languages.entries) {
        final levels = language.value as Map<String, dynamic>;
        for (final level in levels.entries) {
          for (final rawUnit in level.value as List<dynamic>) {
            final unit = rawUnit as Map<String, dynamic>;
            for (final rawLesson in unit['lessons'] as List<dynamic>) {
              final lessonMap = rawLesson as Map<String, dynamic>;
              if (lessonMap['video_url'] == null) continue;
              final lesson = CurriculumLesson.fromMap(lessonMap);
              final url = lesson.videoUrl!;
              final match = pattern.firstMatch(url);
              expect(match, isNotNull, reason: lesson.id);
              expect(resolveMediaUrl(url), url);
              expect(level.key, 'A1');
              expect(int.parse(match!.group(1)!), unit['unit']);
              expect(
                lesson.id,
                endsWith('-u${unit['unit']}-l${int.parse(match.group(2)!)}'),
              );
              mapped.add('${language.key}/${lesson.id}/$url');
            }
          }
        }
      }
      expect(
        mapped,
        unorderedEquals([
          'nigerian_pidgin/Nigerian Pidgin-A1-u1-l1/$_expected',
          'pidgin/Nigerian Pidgin-A1-u1-l1/$_expected',
        ]),
      );
    });
  }

  for (final scenario in [
    (withVideo: true, withDialogue: false),
    (withVideo: true, withDialogue: true),
    (withVideo: false, withDialogue: false),
  ]) {
    final withVideo = scenario.withVideo;

    testWidgets(
      !withVideo
          ? 'Context scene is skipped without dialogue or video'
          : scenario.withDialogue
              ? 'Bundled lesson with dialogue shows its context video'
              : 'Context scene opens and can skip the bundled video',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final data = _load(_assets.first);
        final source = Map<String, dynamic>.from(
          data['languages']['nigerian_pidgin']['A1'][0]['lessons'][0] as Map,
        );
        if (scenario.withDialogue) {
          expect(source['dialogue'], isNotNull);
        } else {
          source.remove('dialogue');
        }
        if (!withVideo) source.remove('video_url');
        final lesson = CurriculumLesson.fromMap(source);

        await tester.pumpWidget(_wrap(lesson));
        await tester.pump(const Duration(milliseconds: 500));
        await tester.tap(find.text('Start lesson'));
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));

        if (withVideo) {
          expect(find.byType(AuthenticDialogueStage), findsOneWidget);
          final video = tester.widget<ContextSceneVideo>(
            find.byType(ContextSceneVideo),
          );
          expect(video.videoUrl, _expected);
          await tester.tap(find.byKey(const Key('context-scene-video-skip')));
          await tester.pump();
          expect(find.byType(ContextSceneVideo), findsNothing);
          expect(find.byType(AuthenticDialogueStage), findsOneWidget);
        } else {
          expect(find.byType(ContextSceneVideo), findsNothing);
          expect(find.byType(AuthenticDialogueStage), findsNothing);
          expect(find.text('Vocabulary'), findsWidgets);
        }

        await tester.pumpWidget(const SizedBox.shrink());
        // Drain the bounded, queued TTS prefetch timeouts in batches.
        for (var i = 0; i < 10; i++) {
          await tester.pump(const Duration(seconds: 13));
        }
      },
    );
  }
}
