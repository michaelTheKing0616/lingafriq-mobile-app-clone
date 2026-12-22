import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:lingafriq/utils/media_url_resolver.dart';

/// Review markers that count as expert-reviewed learner content.
const Set<String> kDrumRhythmReviewedMarkers = {
  'reviewed',
  'native_reviewed',
  'expert_reviewed',
  'human_reviewed',
};

/// Item kinds Drum Rhythm may play. Other reviewed packs are ignored.
const Set<String> kDrumRhythmItemKinds = {
  'drum_rhythm',
  'drum-rhythm',
  'drumrhythm',
  'drum_rhythm_shadowing',
  'drum-rhythm-shadowing',
  'drum_rhythm_item',
  'drum-rhythm-item',
  'drum_rhythm_round',
  'drum-rhythm-round',
};

/// Asset folders that may hold reviewed Drum Rhythm packs.
const List<String> kDrumRhythmReviewedAssetFolders = [
  'assets/data/drum_rhythm',
  'assets/data/drum-rhythm',
  'assets/data/drumrhythm',
  'assets/data/drum_rhythm_shadowing',
];

const Set<String> _kSyntheticAudioKinds = {
  'tts',
  'tts_synthetic',
  'synthetic',
  'synthetic_voice',
};

/// One reviewed Drum Rhythm round. Pattern, correct word, and options come
/// from stored data. Distractors, scores, and recordings are not invented.
class DrumRhythmContent {
  const DrumRhythmContent({
    required this.pattern,
    required this.context,
    required this.correctWord,
    required this.options,
    required this.contentId,
    this.audioPath = '',
  });

  final String pattern;
  final String context;
  final String correctWord;
  final List<String> options;
  final String contentId;
  final String audioPath;

  bool get hasStoredPlayFields =>
      pattern.trim().isNotEmpty &&
      correctWord.trim().isNotEmpty &&
      options.length >= 2 &&
      options.contains(correctWord);
}

class DrumRhythmInput {
  const DrumRhythmInput({required this.selectedWord});

  final String selectedWord;
}

/// True when [audioPath] is a real recording path, not TTS or a missing file.
bool drumRhythmHasRealAudio(String? audioPath) {
  final trimmed = audioPath?.trim() ?? '';
  if (trimmed.isEmpty) return false;
  final lower = trimmed.toLowerCase();
  if (lower.contains('tts') || lower.contains('synthetic')) return false;
  final resolved = resolveMediaUrl(trimmed);
  return resolved != null && resolved.isNotEmpty;
}

/// Maps a Play language slug or name to pack file codes.
List<String> drumRhythmAssetCodes(String language) {
  final normalized = language.trim().toLowerCase();
  const aliases = <String, List<String>>{
    'yoruba': ['yo', 'yoruba'],
    'yo': ['yo', 'yoruba'],
    'hausa': ['ha', 'hausa'],
    'ha': ['ha', 'hausa'],
    'igbo': ['ig', 'igbo'],
    'ig': ['ig', 'igbo'],
    'swahili': ['sw', 'swahili'],
    'sw': ['sw', 'swahili'],
    'zulu': ['zu', 'zulu', 'isizulu'],
    'isizulu': ['zu', 'zulu', 'isizulu'],
    'zu': ['zu', 'zulu', 'isizulu'],
    'xhosa': ['xh', 'xhosa', 'isixhosa'],
    'isixhosa': ['xh', 'xhosa', 'isixhosa'],
    'xh': ['xh', 'xhosa', 'isixhosa'],
    'pidgin': ['pcm', 'pidgin'],
    'pcm': ['pcm', 'pidgin'],
    'amharic': ['am', 'amharic'],
    'am': ['am', 'amharic'],
    'twi': ['tw', 'twi', 'akan'],
    'akan': ['tw', 'twi', 'akan'],
    'tw': ['tw', 'twi', 'akan'],
    'wolof': ['wo', 'wolof'],
    'wo': ['wo', 'wolof'],
    'afrikaans': ['af', 'afrikaans'],
    'af': ['af', 'afrikaans'],
  };
  return aliases[normalized] ?? [normalized];
}

/// Parses reviewed Drum Rhythm items. Unreviewed rows are skipped.
///
/// Does not invent patterns, words, distractors, scores, or recordings.
List<DrumRhythmContent> parseDrumRhythmReviewedItemsFromJson(
  String raw, {
  required String language,
}) {
  final decoded = jsonDecode(raw);
  if (decoded is! Map<String, dynamic>) return const [];

  final wanted = language.trim().toLowerCase();
  final codes = drumRhythmAssetCodes(wanted).toSet();
  if (!_packLanguageMatches(decoded, wanted: wanted, codes: codes)) {
    return const [];
  }

  final items = <DrumRhythmContent>[];
  for (final row in _collectRows(decoded)) {
    final item = _itemFromReviewedRow(row, wanted: wanted, codes: codes);
    if (item != null) items.add(item);
  }
  return items;
}

bool _packLanguageMatches(
  Map<String, dynamic> decoded, {
  required String wanted,
  required Set<String> codes,
}) {
  final packLanguage = (decoded['language'] as String?)?.trim().toLowerCase();
  if (packLanguage == null || packLanguage.isEmpty) return true;
  return packLanguage == wanted || codes.contains(packLanguage);
}

List<Map<String, dynamic>> _collectRows(Map<String, dynamic> decoded) {
  final rows = <Map<String, dynamic>>[];
  void collect(Object? value) {
    if (value is List) {
      for (final entry in value) {
        if (entry is Map<String, dynamic>) rows.add(entry);
      }
    }
  }

  collect(decoded['items']);
  collect(decoded['rounds']);
  collect(decoded['patterns']);
  collect(decoded['drum_rhythm']);
  collect(decoded['drumRhythm']);
  collect(decoded['drum_rhythm_rounds']);
  return rows;
}

DrumRhythmContent? _itemFromReviewedRow(
  Map<String, dynamic> row, {
  required String wanted,
  required Set<String> codes,
}) {
  if (!_hasReviewedMarker(row)) return null;
  final kind = (row['kind'] as String? ??
          row['type'] as String? ??
          row['game'] as String? ??
          '')
      .trim()
      .toLowerCase()
      .replaceAll(' ', '_');
  if (kind.isNotEmpty && !kDrumRhythmItemKinds.contains(kind)) {
    return null;
  }

  final rowLanguage = (row['language'] as String?)?.trim().toLowerCase();
  if (rowLanguage != null &&
      rowLanguage.isNotEmpty &&
      rowLanguage != wanted &&
      !codes.contains(rowLanguage)) {
    return null;
  }

  return _itemFromFields(
    row,
    fallbackId: '${row['id'] ?? 'drum_rhythm'}',
  );
}

DrumRhythmContent? _itemFromFields(
  Map<String, dynamic> row, {
  required String fallbackId,
}) {
  final pattern = _firstNonEmpty([
    row['pattern'],
    row['rhythm_pattern'],
    row['rhythmPattern'],
    row['rhythm'],
  ]);
  if (pattern == null) return null;

  final correctWord = _firstNonEmpty([
    row['correct_word'],
    row['correctWord'],
    row['correct'],
    row['word'],
    row['target_word'],
    row['targetWord'],
    row['answer'],
  ]);
  if (correctWord == null) return null;

  final options = _stringList(
    row['options'] ??
        row['choices'] ??
        row['word_options'] ??
        row['wordOptions'],
  );
  if (options.length < 2 || !options.contains(correctWord)) {
    return null;
  }

  final context = _firstNonEmpty([
        row['context'],
        row['cultural_context'],
        row['culturalContext'],
        row['gloss'],
      ]) ??
      '';

  final rawId = row['id'];
  final id = rawId is String && rawId.trim().isNotEmpty
      ? rawId.trim()
      : (rawId != null ? '$rawId' : fallbackId);

  return DrumRhythmContent(
    pattern: pattern,
    context: context,
    correctWord: correctWord,
    options: List<String>.unmodifiable(options),
    contentId: id,
    audioPath: _recordingPathFromRow(row) ?? '',
  );
}

bool _hasReviewedMarker(Map<String, dynamic> row) {
  final candidates = [
    row['label'],
    row['review'],
    row['review_status'],
    row['verification_status'],
    row['status'],
  ];
  for (final candidate in candidates) {
    if (candidate is String &&
        kDrumRhythmReviewedMarkers.contains(candidate.trim().toLowerCase())) {
      return true;
    }
    if (candidate is Map<String, dynamic>) {
      final nested = candidate['label'] ?? candidate['status'];
      if (nested is String &&
          kDrumRhythmReviewedMarkers.contains(nested.trim().toLowerCase())) {
        return true;
      }
    }
  }
  return row['native_reviewed'] == true ||
      row['expert_reviewed'] == true ||
      row['human_reviewed'] == true;
}

String? _recordingPathFromRow(Map<String, dynamic> row) {
  final audio = row['audio'];
  if (audio is Map<String, dynamic>) {
    final kind = (audio['kind'] as String? ?? audio['type'] as String? ?? '')
        .trim()
        .toLowerCase();
    if (_kSyntheticAudioKinds.contains(kind) || kind.contains('tts')) {
      return null;
    }
    return _firstNonEmpty([
      audio['uri'],
      audio['path'],
      audio['url'],
      audio['audio_path'],
    ]);
  }
  final path = _firstNonEmpty([
    row['audio_path'],
    row['audioPath'],
    row['audio'],
    row['recording'],
    row['recording_path'],
  ]);
  if (path == null) return null;
  if (!drumRhythmHasRealAudio(path)) return null;
  return path;
}

List<String> _stringList(Object? value) {
  if (value is! List) return const [];
  final out = <String>[];
  for (final entry in value) {
    if (entry is String && entry.trim().isNotEmpty) {
      out.add(entry.trim());
    } else if (entry is Map<String, dynamic>) {
      final text = _firstNonEmpty([
        entry['text'],
        entry['label'],
        entry['word'],
        entry['option'],
      ]);
      if (text != null) out.add(text);
    }
  }
  return out;
}

String? _firstNonEmpty(List<Object?> values) {
  for (final value in values) {
    if (value is String && value.trim().isNotEmpty) return value.trim();
  }
  return null;
}

/// Loads reviewed Drum Rhythm packs already in the asset bundle.
///
/// Missing packs return an empty list. Unreviewed game_content.json rows,
/// Polie-generated content, fallback patterns, fallback words, and invented
/// distractors are not read.
Future<List<DrumRhythmContent>> loadDrumRhythmReviewedItems(
  String language,
) async {
  final items = <DrumRhythmContent>[];
  final codes = drumRhythmAssetCodes(language);
  for (final folder in kDrumRhythmReviewedAssetFolders) {
    for (final code in codes) {
      final path = '$folder/$code.json';
      try {
        final raw = await rootBundle.loadString(path);
        items.addAll(
          parseDrumRhythmReviewedItemsFromJson(
            raw,
            language: language,
          ),
        );
      } catch (_) {
        // A missing or unreadable pack is not learner content.
      }
    }
  }
  return items;
}
