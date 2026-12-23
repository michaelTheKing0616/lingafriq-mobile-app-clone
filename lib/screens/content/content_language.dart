import 'package:lingafriq/navigation/stored_learner_language.dart';

/// Trimmed content language, or null when missing or blank.
///
/// Does not invent sw, swahili, english, yoruba, or yo.
String? storedContentLanguage(String? raw) => honestLearnerLanguage(raw);

/// Explicit [language], or [languageName] when language is missing.
///
/// Does not invent a language from a missing languageName.
String? storedContentScreenLanguage({
  String? language,
  String? languageName,
}) {
  return storedContentLanguage(language) ?? storedContentLanguage(languageName);
}
