import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/offline/local_vocabulary.dart';
import 'package:lingafriq/services/offline/vocabulary_store.dart';
import 'package:riverpod/misc.dart' show Override;

/// Hosts a content screen the way the app does.
Widget contentTestHost(
  Widget child, {
  Brightness brightness = Brightness.light,
  double textScale = 1,
  List<Override> overrides = const <Override>[],
}) {
  return ProviderScope(
    overrides: overrides,
    child: ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      builder: (BuildContext context, Widget? _) => MaterialApp(
        locale: const Locale('en'),
        theme: ThemeData(brightness: brightness),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (BuildContext context, Widget? page) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: page!,
        ),
        home: child,
      ),
    ),
  );
}

/// Keeps rows in memory and runs the real duplicate check on them.
class MemoryVocabularyStore implements VocabularyStore {
  final Map<String, LocalVocabulary> rows = <String, LocalVocabulary>{};
  bool fails = false;

  @override
  List<LocalVocabulary> getVocabularyByLanguage(String language) => rows.values
      .where((w) => VocabularyStore.sameLearnerLanguage(w.language, language))
      .toList();

  @override
  List<LocalVocabulary> getWordsDueForReview(String language, {int? limit}) =>
      getVocabularyByLanguage(language);

  @override
  LocalVocabulary? getVocabulary(String id) => rows[id];

  @override
  LocalVocabulary? findWord(String language, String word) =>
      VocabularyStore.findIn(getVocabularyByLanguage(language), word);

  @override
  Future<int> addNewWords(Iterable<LocalVocabulary> words) async {
    if (fails) throw StateError('store closed');
    final List<LocalVocabulary> fresh = VocabularyStore.newRows(this, words);
    for (final LocalVocabulary w in fresh) {
      rows[w.id] = w;
    }
    return fresh.length;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void silenceContentAudio() {
  TestDefaultBinaryMessengerBinding
      .instance
      .defaultBinaryMessenger
      .allMessagesHandler = (channel, handler, message) async {
    if (channel.startsWith('com.ryanheise.just_audio') ||
        channel.startsWith('com.ryanheise.audio_session') ||
        channel.startsWith('xyz.luan/audioplayers')) {
      return const StandardMethodCodec().encodeSuccessEnvelope(null);
    }
    return handler?.call(message);
  };
}

void setContentTestSurface(
  WidgetTester tester, [
  Size size = const Size(800, 1600),
]) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// Alternates real I/O with frames.
Future<void> flushContent(WidgetTester tester, {int rounds = 1}) async {
  for (var i = 0; i < rounds; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }
}

Future<void> waitForContent(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 40 && finder.evaluate().isEmpty; i++) {
    await flushContent(tester);
  }
  expect(finder, findsWidgets);
}

Future<void> closeContent(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 1));
}
