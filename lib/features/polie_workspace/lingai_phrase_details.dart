import 'package:lingafriq/features/polie_workspace/polie_workspace_models.dart';
import 'package:lingafriq/learning/pronunciation/tone_models.dart';
import 'package:lingafriq/models/verified_lexeme.dart';
import 'package:lingafriq/services/lens/lexicon_label_resolver.dart';
import 'package:lingafriq/services/lens/point_say_dictionary.dart'
    show reviewedLexiconGloss;
import 'package:lingafriq/services/lexicon_lookup_service.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:lingafriq/utils/supported_languages.dart';
import 'package:lingafriq/widgets/tone_contour_line.dart';
import 'package:lingafriq/widgets/tone_lens.dart';

/// Most words offered for a closer look in one reply.
const int kLingAiPhraseWordLimit = 16;

/// One LingAI reply, ready to inspect word by word.
class LingAiPhrase {
  LingAiPhrase({
    required String reply,
    required this.language,
    required List<ConversationTranslation> translations,
    List<ConversationVocab> vocab = const [],
  }) : text = lingAiPlainPhrase(reply),
       translations = [
         for (final t in translations)
           if (t.text.trim().isNotEmpty) t,
       ],
       _vocab = {
         for (final v in vocab)
           if (v.meaning.trim().isNotEmpty)
             _vocabKey(v.word): (
               lingAiPhraseWords(v.word).join(' '),
               v.meaning.trim(),
             ),
       };

  final String text;
  final String language;
  final List<ConversationTranslation> translations;
  final Map<String, (String, String)> _vocab;

  /// Expressions of several words that LingAI explained come first, so
  /// their meaning is never pinned on one of their words.
  late final List<String> words = [
    for (final (expression, _) in _vocab.values)
      if (expression.contains(' ')) expression,
    ...lingAiPhraseWords(text),
  ].take(kLingAiPhraseWordLimit).toList();

  String get languageCode => lingAiLexiconCode(language);

  /// Meaning LingAI gave for [word] in this reply.
  String? replyMeaningOf(String word) => _vocab[_vocabKey(word)]?.$2;

  /// Starts on a word LingAI explained, when there is one.
  String? get firstWord {
    for (final word in words) {
      if (replyMeaningOf(word) != null) return word;
    }
    return words.isEmpty ? null : words.first;
  }
}

String _vocabKey(String word) =>
    lingAiPhraseWords(word).join(' ').toLowerCase();

/// Only replies in the target language have a phrase to study.
bool lingAiPhraseDetailsAvailable({
  required String reply,
  required String language,
  required String replyLanguage,
}) =>
    replyLanguage != 'english' &&
    language.trim().isNotEmpty &&
    lingAiPlainPhrase(reply).isNotEmpty;

/// Drops Markdown marks and keeps the words.
String lingAiPlainPhrase(String reply) => reply
    .replaceAllMapped(RegExp(r'\[([^\]]+)\]\([^)]*\)'), (m) => m[1]!)
    .replaceAll(RegExp(r'[*_`]+'), '')
    .replaceAll(RegExp(r'^\s*#+\s*', multiLine: true), '')
    .trim();

/// Distinct words of [text] in order, in any script and with their marks.
List<String> lingAiPhraseWords(String text) {
  final seen = <String>{};
  final words = <String>[];
  final pattern = RegExp(
    r"[\p{L}\p{M}]+(?:['’\-][\p{L}\p{M}]+)*",
    unicode: true,
  );
  for (final match in pattern.allMatches(text)) {
    final word = match[0]!;
    if (seen.add(word.toLowerCase())) words.add(word);
    if (words.length == kLingAiPhraseWordLimit) break;
  }
  return words;
}

String lingAiLexiconCode(String language) {
  final raw = language.trim();
  final key = SupportedLanguages.getKeyFromDisplayName(raw) ?? raw;
  return lensProfileLanguageToLexiconCode(
    SupportedLanguages.getLanguageCode(key),
  );
}

const Map<String, int> _precomposedMarks = {
  'á': 0x301, 'é': 0x301, 'í': 0x301, 'ó': 0x301, 'ú': 0x301, //
  'ń': 0x301, 'ḿ': 0x301,
  'à': 0x300, 'è': 0x300, 'ì': 0x300, 'ò': 0x300, 'ù': 0x300, 'ǹ': 0x300,
  'â': 0x302, 'ê': 0x302, 'î': 0x302, 'ô': 0x302, 'û': 0x302,
  'ǎ': 0x30C, 'ě': 0x30C, 'ǐ': 0x30C, 'ǒ': 0x30C, 'ǔ': 0x30C,
};

const Map<int, String> _markTones = {
  0x301: 'H',
  0x300: 'L',
  0x302: 'F',
  0x30C: 'R',
};

/// Tones written on [word], as (letter, tone code) pairs.
///
/// Unmarked letters are left out, and so are tones the language's
/// [allowed] set does not have.
List<(String, String)> lingAiWrittenTones(String word, Set<String> allowed) {
  final out = <(String, String)>[];
  final letters = RegExp(r'\P{M}\p{M}*', unicode: true).allMatches(word);
  for (final match in letters) {
    final letter = match[0]!;
    final base = String.fromCharCode(letter.runes.first).toLowerCase();
    final marks = [?_precomposedMarks[base], ...letter.runes.skip(1)];
    for (final mark in marks) {
      final tone = _markTones[mark];
      if (tone != null && allowed.contains(tone)) {
        out.add((letter, tone));
        break;
      }
    }
  }
  return out;
}

/// What is known about one word of a reply.
class LingAiWordDetails {
  const LingAiWordDetails({
    this.meaning,
    this.isMeaningReviewed = false,
    this.tones = const [],
    this.areTonesReviewed = false,
    this.showsTones = true,
    this.lookupFailed = false,
  });

  final String? meaning;
  final bool isMeaningReviewed;
  final List<(String, ToneContourKind)> tones;
  final bool areTonesReviewed;

  /// False when the language has no tone and the lexicon lists none.
  final bool showsTones;
  final bool lookupFailed;
}

/// Combines the lexicon entry for [word] with what the reply itself says.
/// A null [allowedTones] means the language's tones are not known here.
LingAiWordDetails lingAiWordDetails({
  required String word,
  required VerifiedLexeme? lexeme,
  required String? replyMeaning,
  required Set<String>? allowedTones,
  bool lookupFailed = false,
}) {
  final reviewed = lexeme == null
      ? null
      : reviewedLexiconGloss(lexeme: lexeme, displayWord: word);
  final listed =
      lexeme != null &&
          lensVerificationCountsAsVerified(lexeme.verificationStatus)
      ? lensLemmaToneFromEntry(lexeme.raw)
      : const LensLemmaToneData();
  final hasSyllables = listed.syllables.length == listed.tonePattern.length;
  final written = lingAiWrittenTones(word, allowedTones ?? const {});
  return LingAiWordDetails(
    meaning: reviewed ?? replyMeaning,
    isMeaningReviewed: reviewed != null,
    tones: listed.hasContour
        ? [
            for (var i = 0; i < listed.tonePattern.length; i++)
              (
                hasSyllables ? listed.syllables[i] : '',
                ToneContourKind.parse(listed.tonePattern[i]),
              ),
          ]
        : [
            for (final (letter, tone) in written)
              (letter, ToneContourKind.parse(tone)),
          ],
    areTonesReviewed: listed.hasContour,
    showsTones: listed.hasContour || (allowedTones?.isNotEmpty ?? true),
    lookupFailed: lookupFailed,
  );
}

typedef LingAiWordLookup = Future<VerifiedLexeme?> Function(String word);

/// Finds [word] in the verified lexicon. Throws when the lookup fails, so a
/// lost connection is not shown as a missing word.
Future<VerifiedLexeme?> lingAiLookUpWord(String code, String word) async {
  final service = LexiconLookupService(
    languageCode: code,
    searchLexemes: _searchLexicon,
  );
  final result = await service
      .lookupSurface(word)
      .timeout(const Duration(seconds: 8));
  return result.lexeme;
}

Future<List<VerifiedLexeme>> _searchLexicon(String code, String query) async {
  await ApiService.initialize();
  final response = await ApiService.get(
    verifiedLexiconSearchPath,
    queryParameters: {'language': code, 'q': query.trim(), 'limit': '12'},
  );
  final body = response.data;
  if (response.statusCode != 200 || body is! Map) {
    throw StateError('Lexicon lookup failed (${response.statusCode})');
  }
  final entries = body['entries'];
  if (entries is! List) return const [];
  return [
    for (final row in entries)
      if (row is Map) VerifiedLexeme.fromApiJson(row.cast<String, dynamic>()),
  ];
}

/// Tones the bundled tone register lists for [code]. Empty when the register
/// marks the language as having none, null when it does not cover it.
Future<Set<String>?> lingAiAllowedTones(String code) async {
  final catalog = await loadToneModelsCatalogFromAsset();
  if (!catalog.entries.containsKey(code)) return null;
  if (!isToneTrainerAvailable(catalog, code)) return const {};
  final model = resolveToneModel(catalog, code);
  return {...model.levels, ...model.contourKinds};
}
