import 'dart:convert';

import 'package:flutter/material.dart';

/// Shown on tutor modes because this client has no approved lesson pack.
const String kTutorCurriculumMissing =
    'Approved curriculum content is not available for this mode. Replies are not grounded in a reviewed lesson.';

/// Parses a tutor JSON reply. A raw string is not treated as a successful lesson.
Map<String, dynamic> parseTutorJsonOrThrow(String content) {
  final String trimmed = content.trim();
  if (trimmed.isEmpty) {
    throw Exception('AI returned an empty response. Please try again.');
  }
  final Map<String, dynamic>? direct = _asStringKeyedMap(_tryDecode(trimmed));
  if (direct != null && direct.isNotEmpty) return direct;
  final int start = trimmed.indexOf('{');
  final int end = trimmed.lastIndexOf('}');
  if (start >= 0 && end > start) {
    final Map<String, dynamic>? sliced = _asStringKeyedMap(
      _tryDecode(trimmed.substring(start, end + 1)),
    );
    if (sliced != null && sliced.isNotEmpty) return sliced;
  }
  throw Exception('The tutor reply could not be read. Please try again.');
}

Object? _tryDecode(String raw) {
  try {
    return jsonDecode(raw);
  } catch (_) {
    return null;
  }
}

Map<String, dynamic>? _asStringKeyedMap(Object? decoded) {
  if (decoded is Map<String, dynamic>) return decoded;
  if (decoded is Map) return Map<String, dynamic>.from(decoded);
  return null;
}

/// Weakest stored skill maps to a tutor mode id. Empty skills mean no pick.
String? recommendedTutorModeId(Map<String, double> skillLevels) {
  if (skillLevels.isEmpty) return null;
  String? weakest;
  double? lowest;
  skillLevels.forEach((String skill, double score) {
    if (!score.isFinite) return;
    if (lowest == null || score < lowest!) {
      lowest = score;
      weakest = skill;
    }
  });
  if (weakest == null) return null;
  switch (weakest) {
    case 'grammar':
      return 'explain';
    case 'pronunciation':
      return 'pronunciation';
    case 'vocabulary':
      return 'translate';
    case 'comprehension':
      return 'dialogue';
    default:
      return 'assess';
  }
}

/// Honest note that this mode is not tied to approved curriculum.
class TutorCurriculumNotice extends StatelessWidget {
  const TutorCurriculumNotice({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.fromLTRB(12, 8, 12, 8),
      child: Text(
        kTutorCurriculumMissing,
        key: ValueKey<String>('tutor-curriculum-missing'),
      ),
    );
  }
}
