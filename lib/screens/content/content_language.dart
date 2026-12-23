import 'package:lingafriq/navigation/stored_learner_language.dart';

/// Trimmed content language, or null when missing or blank.
///
/// Does not invent sw, swahili, english, yoruba, or yo.
String? storedContentLanguage(String? raw) => honestLearnerLanguage(raw);
