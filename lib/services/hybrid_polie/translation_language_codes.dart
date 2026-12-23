import 'package:lingafriq/data/polie_translate_language_options.dart';

/// FLORES / NLLB wire ids such as `eng_Latn` or `yor_Latn`.
final RegExp translationFloresCodePattern = RegExp(r'^[a-z]{3}_[A-Za-z0-9]+$');

const Map<String, String> _nameToNllb = {
  'yoruba': 'yor_Latn',
  'hausa': 'hau_Latn',
  'igbo': 'ibo_Latn',
  'swahili': 'swh_Latn',
  'zulu': 'zul_Latn',
  'xhosa': 'xho_Latn',
  'amharic': 'amh_Ethi',
  'twi': 'twi_Latn',
  'afrikaans': 'afr_Latn',
  'pidgin': 'pcm_Latn',
  'nigerian pidgin': 'pcm_Latn',
  'wolof': 'wol_Latn',
  'somali': 'som_Latn',
  'english': 'eng_Latn',
  'french': 'fra_Latn',
  'spanish': 'spa_Latn',
  'portuguese': 'por_Latn',
  'arabic': 'arb_Arab',
  'german': 'deu_Latn',
  'chinese': 'zho_Hans',
};

/// ISO 639-1 codes already mapped by the offline and MyMemory paths.
const Map<String, String> _iso2ToNllb = {
  'en': 'eng_Latn',
  'yo': 'yor_Latn',
  'ha': 'hau_Latn',
  'ig': 'ibo_Latn',
  'sw': 'swh_Latn',
  'zu': 'zul_Latn',
  'xh': 'xho_Latn',
  'am': 'amh_Ethi',
  'tw': 'twi_Latn',
  'af': 'afr_Latn',
};

const Map<String, String> _floresToOfflineName = {
  'eng_latn': 'english',
  'yor_latn': 'yoruba',
  'hau_latn': 'hausa',
  'ibo_latn': 'igbo',
  'swh_latn': 'swahili',
  'zul_latn': 'zulu',
  'xho_latn': 'xhosa',
  'amh_ethi': 'amharic',
  'twi_latn': 'twi',
  'afr_latn': 'afrikaans',
  'pcm_latn': 'pidgin',
  'wol_latn': 'wolof',
  'som_latn': 'somali',
  'fra_latn': 'french',
  'spa_latn': 'spanish',
  'por_latn': 'portuguese',
  'arb_arab': 'arabic',
  'deu_latn': 'german',
  'zho_hans': 'chinese',
};

const Map<String, String> _iso2ToOfflineName = {
  'en': 'english',
  'yo': 'yoruba',
  'ha': 'hausa',
  'ig': 'igbo',
  'sw': 'swahili',
  'zu': 'zulu',
  'xh': 'xhosa',
  'am': 'amharic',
  'tw': 'twi',
  'af': 'afrikaans',
};

/// Resolves a stored translation language to an NLLB/FLORES wire id.
///
/// Returns null when [language] is missing, blank, or unmapped. Does not
/// invent `eng_Latn`.
String? resolveTranslationToNllbCode(String language) {
  final String trimmed = language.trim();
  if (trimmed.isEmpty) return null;
  if (translationFloresCodePattern.hasMatch(trimmed)) return trimmed;

  final PolieTranslateLanguageOption? byDisplay = polieOptionForDisplayName(
    trimmed,
  );
  if (byDisplay != null) return byDisplay.backendKey;

  final PolieTranslateLanguageOption? byKey = polieOptionForBackendKey(trimmed);
  if (byKey != null) return byKey.backendKey;

  final String lower = trimmed.toLowerCase();
  return _nameToNllb[lower] ?? _iso2ToNllb[lower];
}

/// Normalizes a stored language for the offline translation stack.
///
/// Returns null when [language] is missing or blank. Unrecognized FLORES-like
/// codes stay as the stored code. Does not invent `english`.
String? normalizeTranslationLanguageForOffline(String language) {
  final String trimmed = language.trim();
  if (trimmed.isEmpty) return null;
  final String lower = trimmed.toLowerCase();

  final String? floresName = _floresToOfflineName[lower];
  if (floresName != null) return floresName;

  final String? iso2Name = _iso2ToOfflineName[lower];
  if (iso2Name != null) return iso2Name;

  if (translationFloresCodePattern.hasMatch(lower)) return trimmed;

  return lower;
}
