import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:lingafriq/models/offline/local_lesson.dart';
import 'package:lingafriq/screens/games/fill_in_the_blank_game.dart';
import 'package:lingafriq/services/offline/local_database_service.dart';
import 'package:lingafriq/utils/media_url_resolver.dart';

/// F-059: loads reviewed cloze items for Fill in the Blank.
///
/// Sources, both reviewed only:
/// - stored lessons/exercises with an explicit review marker and a stored
///   cloze sentence (with [kFillInTheBlankMarker]) plus expected answer;
/// - expert-reviewed grammar pattern examples
///   (assets/data/patterns/<code>.json) whose exact sentence has a stored
///   recording in assets/data/audio_manifest.json. The blank is the pattern's
///   own marker word (the word shared by all its examples and named in its
///   form), so the expected answer is stored text, never invented.
/// Nothing is generated when no reviewed item with audio exists.
class FillInTheBlankContentLoader {
  const FillInTheBlankContentLoader({this.bundle});

  final AssetBundle? bundle;

  static const Map<String, String> _patternCodes = {
    'yoruba': 'yo',
    'hausa': 'ha',
    'igbo': 'ig',
    'swahili': 'sw',
    'zulu': 'zu',
    'xhosa': 'xh',
    'pidgin': 'pcm',
    'nigerian pidgin': 'pcm',
    'nigerian_pidgin': 'pcm',
    'pcm': 'pcm',
  };

  static const Map<String, String> _manifestLanguages = {
    'pcm': 'pidgin',
    'nigerian pidgin': 'pidgin',
    'nigerian_pidgin': 'pidgin',
  };

  static const Set<String> _reviewedMarkers = {
    'reviewed',
    'native_reviewed',
    'expert_reviewed',
    'human_reviewed',
  };

  Future<List<FillInTheBlankItem>> load(String language) async {
    final items = <FillInTheBlankItem>[];
    items.addAll(_lessonItems(language));
    items.addAll(await _patternItems(language));
    final seen = <String>{};
    return [
      for (final item in items)
        if (seen.add(item.sentenceWithBlank.toLowerCase())) item,
    ];
  }

  List<FillInTheBlankItem> _lessonItems(String language) {
    List<LocalLesson> lessons;
    try {
      lessons = LocalDatabaseService().getAllLessons();
    } catch (_) {
      return const [];
    }
    final wanted = language.trim().toLowerCase();
    final out = <FillInTheBlankItem>[];
    for (final lesson in lessons) {
      if (lesson.language.trim().toLowerCase() != wanted) continue;
      final lessonReviewed = _isReviewed(lesson.metadata);
      if (lessonReviewed) {
        final item = _clozeFromMap(
          {...lesson.metadata, 'sentence': lesson.metadata['sentence']},
          sourceFallback: lesson.id,
          audioFallback:
              lesson.audioPaths.isNotEmpty ? lesson.audioPaths.first : null,
        );
        if (item != null) out.add(item);
      }
      for (final exercise in lesson.exercises) {
        if (!_isReviewed(exercise) && !lessonReviewed) continue;
        final item = _clozeFromMap(exercise, sourceFallback: lesson.id);
        if (item != null) out.add(item);
      }
    }
    return out;
  }

  FillInTheBlankItem? _clozeFromMap(
    Map<String, dynamic> map, {
    required String sourceFallback,
    String? audioFallback,
  }) {
    final sentence = _str(map, const [
      'sentenceWithBlank',
      'sentence_with_blank',
      'cloze',
      'sentence',
    ]);
    final expected = _str(map, const [
      'expectedAnswer',
      'expected_answer',
      'answer',
      'blank',
    ]);
    if (sentence == null || expected == null) return null;
    if (!sentence.contains(kFillInTheBlankMarker)) return null;
    final audio = _str(map, const [
          'audioPath',
          'audio_path',
          'audioUrl',
          'audio_url',
        ]) ??
        audioFallback;
    final resolved = resolveMediaUrl(audio);
    return FillInTheBlankItem(
      sentenceWithBlank: sentence,
      expectedAnswer: expected,
      translation: _str(map, const ['translation', 'gloss']),
      audioPath: resolved,
      dialogueSource: _str(map, const [
            'dialogueSource',
            'dialogue_source',
            'dialogueId',
            'dialogue_id',
            'sourceTag',
            'source_tag',
          ]) ??
          sourceFallback,
      grammarSkillId: _str(map, const [
        'grammarSkillId',
        'grammar_skill_id',
        'grammarPattern',
        'grammar_pattern',
        'patternId',
        'pattern_id',
      ]),
    );
  }

  Future<List<FillInTheBlankItem>> _patternItems(String language) async {
    final key = language.trim().toLowerCase();
    final code = _patternCodes[key];
    if (code == null) return const [];
    final assets = bundle ?? rootBundle;
    Map<String, dynamic> patterns;
    Map<String, String> audio;
    try {
      patterns = jsonDecode(
        await assets.loadString('assets/data/patterns/$code.json'),
      ) as Map<String, dynamic>;
      final manifest = jsonDecode(
        await assets.loadString('assets/data/audio_manifest.json'),
      ) as Map<String, dynamic>;
      final manifestLang = _manifestLanguages[key] ?? key;
      audio = {};
      for (final e in (manifest['entries'] as List? ?? const [])) {
        if (e is! Map) continue;
        if (e['language']?.toString().toLowerCase() != manifestLang) continue;
        final text = e['text']?.toString();
        final cdn = (e['native'] as Map?)?['cdn_url']?.toString();
        if (text == null || cdn == null || cdn.isEmpty) continue;
        audio[_norm(text)] = cdn;
      }
    } catch (_) {
      return const [];
    }
    final out = <FillInTheBlankItem>[];
    for (final raw in (patterns['patterns'] as List? ?? const [])) {
      if (raw is! Map) continue;
      if (raw['label']?.toString() != 'expert_reviewed') continue;
      final id = raw['id']?.toString();
      final examples = (raw['examples'] as List? ?? const [])
          .map((e) => e.toString())
          .where((e) => e.trim().isNotEmpty)
          .toList();
      if (id == null || examples.length < 2) continue;
      final marker = _markerWord(raw['form']?.toString() ?? '', examples);
      if (marker == null) continue;
      for (final example in examples) {
        final recording = audio[_norm(example)];
        if (recording == null) continue;
        final blanked = _blankMarker(example, marker);
        if (blanked == null) continue;
        out.add(
          FillInTheBlankItem(
            sentenceWithBlank: blanked.sentence,
            expectedAnswer: blanked.answer,
            audioPath: recording,
            dialogueSource: 'assets/data/patterns/$code.json#$id',
            grammarSkillId: id,
          ),
        );
      }
    }
    return out;
  }

  /// The single word that every example shares and that the pattern form names.
  static String? _markerWord(String form, List<String> examples) {
    Set<String>? common;
    for (final ex in examples) {
      final words = _tokens(ex).map(_norm).toSet();
      common = common == null ? words : common.intersection(words);
    }
    if (common == null || common.isEmpty) return null;
    final formWords = _tokens(form.replaceAll(RegExp(r'[+/]'), ' '))
        .map(_norm)
        .toSet();
    final markers = common.intersection(formWords);
    return markers.length == 1 ? markers.first : null;
  }

  static ({String sentence, String answer})? _blankMarker(
    String sentence,
    String marker,
  ) {
    final parts = sentence.split(' ');
    final hits = <int>[];
    for (var i = 0; i < parts.length; i++) {
      if (_norm(_strip(parts[i])) == marker) hits.add(i);
    }
    if (hits.length != 1) return null;
    final i = hits.first;
    final token = parts[i];
    final core = _strip(token);
    if (core.isEmpty) return null;
    final start = token.indexOf(core);
    final answer = core;
    parts[i] = token.substring(0, start) +
        kFillInTheBlankMarker +
        token.substring(start + core.length);
    return (sentence: parts.join(' '), answer: answer);
  }

  static List<String> _tokens(String s) =>
      s.split(RegExp(r'\s+')).map(_strip).where((t) => t.isNotEmpty).toList();

  static String _strip(String t) =>
      t.replaceAll(RegExp(r'^[\.,\?!;:"“”\(\)]+|[\.,\?!;:"“”\(\)]+$'), '');

  static String _norm(String s) => s.trim().toLowerCase();

  static bool _isReviewed(Map<String, dynamic> map) {
    if (map['reviewed'] == true ||
        map['native_reviewed'] == true ||
        map['nativeReviewed'] == true) {
      return true;
    }
    final status = _str(map, const [
          'verificationStatus',
          'review_status',
          'reviewStatus',
          'label',
        ])?.toLowerCase() ??
        '';
    return _reviewedMarkers.contains(status);
  }

  static String? _str(Map<String, dynamic> map, List<String> keys) {
    for (final k in keys) {
      final v = map[k];
      if (v is String && v.trim().isNotEmpty) return v.trim();
    }
    return null;
  }
}
