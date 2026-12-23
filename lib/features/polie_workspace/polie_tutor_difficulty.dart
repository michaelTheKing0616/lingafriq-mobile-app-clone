/// SharedPreferences key for the learner's Polie tutor difficulty.
const String polieTutorDifficultyPrefsKey = 'polie_tutor_difficulty';

const List<String> polieTutorDifficultyChoices = <String>[
  'beginner',
  'intermediate',
  'advanced',
];

/// Stored Polie tutor difficulty. Missing, null, or blank stays unlabeled.
/// Does not invent beginner.
String storedPolieTutorDifficulty(Object? value) {
  final String stored = value?.toString().trim() ?? '';
  if (stored.isEmpty) return '';
  final String normalized = stored.toLowerCase();
  if (polieTutorDifficultyChoices.contains(normalized)) {
    return normalized;
  }
  return stored;
}

/// Dropdown selection for a stored tutor difficulty.
/// Missing, blank, or unknown values stay unlabeled.
String? polieTutorDifficultyDropdownValue(Object? value) {
  final String stored = storedPolieTutorDifficulty(value);
  if (polieTutorDifficultyChoices.contains(stored)) {
    return stored;
  }
  return null;
}

/// Prompt fragment for a stored tutor difficulty.
/// Missing difficulty is omitted and is not sent as beginner.
String polieTutorDifficultyLevelPhrase(Object? value) {
  final String stored = storedPolieTutorDifficulty(value);
  if (stored.isEmpty) return '';
  return ' at $stored level';
}
