import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart';

/// Live Proverb Unlocker fallback rows from
/// `lib/screens/games/cultural/proverb_unlocker_game.dart`.
///
/// Text is copied from that tablet. Nothing here is a new proverb.
/// Live play does not deal this catalog.
class HarvestedProverb {
  final int id;
  final String language;
  final String original;
  final String translation;
  final String meaning;
  final String cefr;

  const HarvestedProverb({
    required this.id,
    required this.language,
    required this.original,
    required this.translation,
    required this.meaning,
    required this.cefr,
  });
}

const List<HarvestedProverb> kHarvestedProverbUnlockerCatalog = [
  HarvestedProverb(
    id: 1,
    language: 'Yoruba',
    original: 'Agbara eniyan ju ti eranko lo',
    translation: 'Human strength surpasses that of animals',
    meaning: 'Unity and intelligence overcome brute force',
    cefr: 'A1',
  ),
  HarvestedProverb(
    id: 2,
    language: 'Swahili',
    original: 'Haraka haraka haina baraka',
    translation: 'Hurry hurry has no blessing',
    meaning: 'Patience leads to better outcomes',
    cefr: 'A1',
  ),
  HarvestedProverb(
    id: 3,
    language: 'Zulu',
    original: 'Umuntu ngumuntu ngabantu',
    translation: 'A person is a person through people',
    meaning: 'Humanity is defined by community',
    cefr: 'A1',
  ),
  HarvestedProverb(
    id: 4,
    language: 'Igbo',
    original: 'Onye aghana nwanne ya',
    translation: "Be your brother's keeper",
    meaning: 'Look after each other always',
    cefr: 'A1',
  ),
  HarvestedProverb(
    id: 5,
    language: 'Xhosa',
    original: 'Umntu ngumntu ngabantu',
    translation: 'I am because we are',
    meaning: 'Individual identity is rooted in collective belonging',
    cefr: 'A1',
  ),
  HarvestedProverb(
    id: 6,
    language: 'Amharic',
    original: 'Sew besew yinoralal',
    translation: 'People live through people',
    meaning: 'Community support sustains life',
    cefr: 'A1',
  ),
];

/// One seeded unlocker round. Proverb, blanks, tokens, and meaning choices
/// all come from [Random] constructed with [seed].
class ProverbUnlockerDeal {
  final HarvestedProverb proverb;
  final List<String> words;
  final List<int> blankIndices;
  final List<String> tokenOptions;
  final List<String> options;
  final String correctAnswer;
  final int seed;
  final int roundIndex;

  const ProverbUnlockerDeal({
    required this.proverb,
    required this.words,
    required this.blankIndices,
    required this.tokenOptions,
    required this.options,
    required this.correctAnswer,
    required this.seed,
    required this.roundIndex,
  });
}

class ProverbUnlockerOutcome {
  final bool correct;
  final String proverb;
  final String correctAnswer;

  const ProverbUnlockerOutcome({
    required this.correct,
    required this.proverb,
    required this.correctAnswer,
  });
}

/// Stable seed for a language and level. Not [String.hashCode], which changes
/// between VM runs.
int proverbUnlockerStableSeed(String language, String? level) {
  final input = '${language.trim().toLowerCase()}|${(level ?? '').trim()}';
  var hash = 0x811c9dc5;
  for (final unit in input.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0x7fffffff;
  }
  return hash;
}

String harvestedProverbMeaning(HarvestedProverb proverb) {
  final meaning = proverb.meaning.trim();
  if (meaning.isNotEmpty) return meaning;
  return proverb.translation;
}

List<HarvestedProverb> proverbsForLanguage(
  List<HarvestedProverb> catalog,
  String? language,
) {
  final want = language?.trim().toLowerCase() ?? '';
  if (want.isEmpty) return List<HarvestedProverb>.of(catalog);
  final filtered = catalog
      .where((proverb) => proverb.language.toLowerCase() == want)
      .toList();
  if (filtered.isEmpty) return List<HarvestedProverb>.of(catalog);
  return filtered;
}

/// Seeded replacement for the live tablet's shuffle, blank picker, and token
/// order. Meaning choices come from the supplied catalog, not invented lines.
///
/// [catalog] is required. Omitting it does not deal
/// [kHarvestedProverbUnlockerCatalog]. Tests may pass that harvested fixture
/// explicitly.
ProverbUnlockerDeal dealProverbUnlocker({
  required int seed,
  required List<HarvestedProverb> catalog,
  String? language,
  int roundIndex = 0,
}) {
  if (catalog.isEmpty) {
    throw ArgumentError('proverb catalog is empty');
  }
  final pool = proverbsForLanguage(catalog, language);
  final rng = Random(seed);
  final ordered = List<HarvestedProverb>.of(pool)..shuffle(rng);
  final session = ordered.length > 6
      ? List<HarvestedProverb>.of(ordered.sublist(0, 6))
      : ordered;
  final index = roundIndex < 0 ? 0 : roundIndex % session.length;
  final proverb = session[index];
  final words = proverb.original.split(' ');
  final blankCount = words.length > 5 ? 2 : 1;
  final blanks = <int>{};
  while (blanks.length < blankCount && blanks.length < words.length) {
    blanks.add(rng.nextInt(words.length));
  }
  final blankIndices = blanks.toList()..sort();
  final correctTokens = blankIndices.map((i) => words[i]).toList();
  final distractors = <String>[];
  final distractorTarget = 5 - correctTokens.length;
  if (distractorTarget > 0) {
    for (final entry in session) {
      for (final word in entry.original.split(' ')) {
        if (!correctTokens.contains(word) && !distractors.contains(word)) {
          distractors.add(word);
        }
        if (distractors.length >= distractorTarget) break;
      }
      if (distractors.length >= distractorTarget) break;
    }
  }
  final tokenOptions = <String>[
    ...correctTokens,
    ...distractors.take(distractorTarget < 0 ? 0 : distractorTarget),
  ]..shuffle(rng);

  final correctAnswer = harvestedProverbMeaning(proverb);
  final otherMeanings = <String>[];
  for (final entry in catalog) {
    final meaning = harvestedProverbMeaning(entry);
    if (meaning == correctAnswer || otherMeanings.contains(meaning)) continue;
    otherMeanings.add(meaning);
    if (otherMeanings.length >= 3) break;
  }
  final options = <String>[correctAnswer, ...otherMeanings]..shuffle(rng);

  return ProverbUnlockerDeal(
    proverb: proverb,
    words: List<String>.unmodifiable(words),
    blankIndices: List<int>.unmodifiable(blankIndices),
    tokenOptions: List<String>.unmodifiable(tokenOptions),
    options: List<String>.unmodifiable(options),
    correctAnswer: correctAnswer,
    seed: seed,
    roundIndex: index,
  );
}

bool proverbFillsAreCorrect(ProverbUnlockerDeal deal, Map<int, String> fills) {
  if (deal.blankIndices.isEmpty) return false;
  for (final index in deal.blankIndices) {
    if (index < 0 || index >= deal.words.length) return false;
    if (fills[index] != deal.words[index]) return false;
  }
  return true;
}

ProverbUnlockerOutcome resolveProverbUnlockerOutcome({
  required String proverb,
  required String correctAnswer,
  required List<int> blankIndices,
  required List<String> words,
  required String selectedAnswer,
  Map<int, String> fills = const {},
}) {
  final bool correct;
  if (fills.isNotEmpty) {
    correct =
        blankIndices.isNotEmpty &&
        blankIndices.every(
          (index) =>
              index >= 0 &&
              index < words.length &&
              fills[index] == words[index],
        );
  } else {
    correct = selectedAnswer == correctAnswer;
  }
  return ProverbUnlockerOutcome(
    correct: correct,
    proverb: proverb,
    correctAnswer: correctAnswer,
  );
}

/// Review markers that count as expert-reviewed learner content.
const Set<String> kProverbUnlockerReviewedMarkers = {
  'reviewed',
  'native_reviewed',
  'expert_reviewed',
  'human_reviewed',
};

/// Item kinds Proverb Unlocker may play. Other reviewed packs are ignored.
const Set<String> kProverbUnlockerItemKinds = {
  'proverb_unlocker',
  'proverb-unlocker',
  'proverbunlocker',
  'proverb_unlocker_item',
  'proverb-unlocker-item',
  'proverb_unlocker_round',
  'proverb-unlocker-round',
};

/// Asset folders that may hold reviewed Proverb Unlocker packs.
const List<String> kProverbUnlockerReviewedAssetFolders = [
  'assets/data/proverb_unlocker',
  'assets/data/proverb-unlocker',
  'assets/data/proverbunlocker',
];

/// One reviewed Proverb Unlocker round. Proverb, translation, meaning, and
/// choices come from stored data.
class ProverbUnlockerReviewedItem {
  const ProverbUnlockerReviewedItem({
    required this.id,
    required this.proverb,
    required this.translation,
    required this.meaning,
    required this.choices,
    required this.correctAnswer,
  });

  final String id;
  final String proverb;
  final String translation;
  final String meaning;
  final List<String> choices;
  final String correctAnswer;
}

/// Maps a Play language slug or name to pack file codes.
List<String> proverbUnlockerAssetCodes(String language) {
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

/// Parses reviewed Proverb Unlocker items. Unreviewed rows are skipped.
///
/// Does not invent proverbs, translations, meanings, choices, scores, or
/// accuracy percents.
List<ProverbUnlockerReviewedItem> parseProverbUnlockerReviewedItemsFromJson(
  String raw, {
  required String language,
}) {
  final decoded = jsonDecode(raw);
  if (decoded is! Map<String, dynamic>) return const [];

  final wanted = language.trim().toLowerCase();
  final codes = proverbUnlockerAssetCodes(wanted).toSet();
  if (!_packLanguageMatches(decoded, wanted: wanted, codes: codes)) {
    return const [];
  }

  final items = <ProverbUnlockerReviewedItem>[];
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
  collect(decoded['proverbs']);
  collect(decoded['proverb_unlocker_rounds']);
  return rows;
}

ProverbUnlockerReviewedItem? _itemFromReviewedRow(
  Map<String, dynamic> row, {
  required String wanted,
  required Set<String> codes,
}) {
  if (!_hasReviewedMarker(row)) return null;
  final kind =
      (row['kind'] as String? ??
              row['type'] as String? ??
              row['game'] as String? ??
              '')
          .trim()
          .toLowerCase()
          .replaceAll(' ', '_');
  if (kind.isNotEmpty && !kProverbUnlockerItemKinds.contains(kind)) {
    return null;
  }

  final rowLanguage = (row['language'] as String?)?.trim().toLowerCase();
  if (rowLanguage != null &&
      rowLanguage.isNotEmpty &&
      rowLanguage != wanted &&
      !codes.contains(rowLanguage)) {
    return null;
  }

  return _itemFromFields(row, fallbackId: '${row['id'] ?? 'proverb_unlocker'}');
}

ProverbUnlockerReviewedItem? _itemFromFields(
  Map<String, dynamic> row, {
  required String fallbackId,
}) {
  final proverb = _firstNonEmpty([
    row['proverb'],
    row['original'],
    row['text'],
    row['prompt'],
  ]);
  if (proverb == null) return null;

  final translation = _firstNonEmpty([row['translation'], row['gloss']]);
  if (translation == null) return null;

  final meaning = _firstNonEmpty([
    row['meaning'],
    row['correct_meaning'],
    row['correctMeaning'],
  ]);
  if (meaning == null) return null;

  final choices = _storedChoices(row);
  if (choices == null) return null;

  final storedCorrect = _firstNonEmpty([
    row['correct_answer'],
    row['correctAnswer'],
    row['correct'],
    meaning,
  ]);
  if (storedCorrect == null) return null;
  if (!choices.contains(storedCorrect)) return null;
  if (!choices.contains(meaning)) return null;

  final rawId = row['id'];
  final id = rawId is String && rawId.trim().isNotEmpty
      ? rawId.trim()
      : (rawId != null ? '$rawId' : fallbackId);

  return ProverbUnlockerReviewedItem(
    id: id,
    proverb: proverb,
    translation: translation,
    meaning: meaning,
    choices: List<String>.unmodifiable(choices),
    correctAnswer: storedCorrect,
  );
}

/// Returns stored meaning choices. Missing, empty, or padded lists are
/// rejected.
List<String>? _storedChoices(Map<String, dynamic> row) {
  final candidates = [
    row['choices'],
    row['options'],
    row['meaning_choices'],
    row['meaningChoices'],
    row['meaning_options'],
    row['meaningOptions'],
  ];
  for (final candidate in candidates) {
    if (candidate is! List) continue;
    final options = <String>[];
    for (final entry in candidate) {
      if (entry is String && entry.trim().isNotEmpty) {
        options.add(entry.trim());
      }
    }
    if (options.isNotEmpty) return options;
  }
  return null;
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
        kProverbUnlockerReviewedMarkers.contains(
          candidate.trim().toLowerCase(),
        )) {
      return true;
    }
    if (candidate is Map<String, dynamic>) {
      final nested = candidate['label'] ?? candidate['status'];
      if (nested is String &&
          kProverbUnlockerReviewedMarkers.contains(
            nested.trim().toLowerCase(),
          )) {
        return true;
      }
    }
  }
  return row['native_reviewed'] == true ||
      row['expert_reviewed'] == true ||
      row['human_reviewed'] == true;
}

String? _firstNonEmpty(List<Object?> values) {
  for (final value in values) {
    if (value is String && value.trim().isNotEmpty) return value.trim();
  }
  return null;
}

/// Loads reviewed Proverb Unlocker packs already in the asset bundle.
///
/// Missing packs return an empty list. The harvested catalog, unreviewed
/// bundled rows, and invented choices are not read.
Future<List<ProverbUnlockerReviewedItem>> loadProverbUnlockerReviewedItems(
  String language,
) async {
  final items = <ProverbUnlockerReviewedItem>[];
  final codes = proverbUnlockerAssetCodes(language);
  for (final folder in kProverbUnlockerReviewedAssetFolders) {
    for (final code in codes) {
      final path = '$folder/$code.json';
      try {
        final raw = await rootBundle.loadString(path);
        items.addAll(
          parseProverbUnlockerReviewedItemsFromJson(raw, language: language),
        );
      } catch (_) {
        // A missing or unreadable pack is not learner content.
      }
    }
  }
  return items;
}

/// True when a reviewed item has every stored field live play needs.
bool proverbUnlockerReviewedItemIsPlayable(ProverbUnlockerReviewedItem item) {
  return item.proverb.trim().isNotEmpty &&
      item.translation.trim().isNotEmpty &&
      item.meaning.trim().isNotEmpty &&
      item.correctAnswer.trim().isNotEmpty &&
      item.choices.any((choice) => choice.trim().isNotEmpty) &&
      item.choices.contains(item.correctAnswer) &&
      item.choices.contains(item.meaning);
}
