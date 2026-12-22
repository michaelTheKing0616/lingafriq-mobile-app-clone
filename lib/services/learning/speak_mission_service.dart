import 'package:lingafriq/config/api_contract.dart';
import 'package:lingafriq/utils/api_service.dart';

/// Thrown when the gateway did not return a rubric-grounded evaluation.
class SpeakMissionEvaluationUnavailable implements Exception {
  const SpeakMissionEvaluationUnavailable([
    this.message = 'Evaluation unavailable',
  ]);

  final String message;

  @override
  String toString() => message;
}

class SpeakMissionEvaluationResult {
  final Map<String, dynamic> scores;
  final Map<String, dynamic> rubric;
  final String model;

  SpeakMissionEvaluationResult({
    required this.scores,
    required this.rubric,
    required this.model,
  });

  /// True only when a rubric scorer returned numeric criterion scores.
  bool get isRubricGrounded {
    if (rubric.isEmpty || model.trim().isEmpty) return false;
    const keys = ['comprehensibility', 'intent', 'register', 'repair'];
    for (final key in keys) {
      final value = scores[key];
      if (value is! num) return false;
    }
    return true;
  }
}

class SpeakMissionService {
  static const rubricScoreKeys = [
    'comprehensibility',
    'intent',
    'register',
    'repair',
  ];

  Future<SpeakMissionEvaluationResult> evaluate({
    required String language,
    String? dialectTag,
    required String scenarioId,
    required String transcript,
    required List<String> referenceKeywords,
    required String registerContext,
  }) async {
    await ApiService.initialize();
    final res = await ApiService.post(
      ApiContract.learningV2.speakMissionEvaluate,
      data: {
        'language': language,
        if (dialectTag != null && dialectTag.trim().isNotEmpty)
          'dialectTag': dialectTag.trim(),
        'scenarioId': scenarioId,
        'transcript': transcript,
        'referenceKeywords': referenceKeywords,
        'registerContext': registerContext,
      },
    );
    if (res.statusCode != 200 || res.data is! Map) {
      throw const SpeakMissionEvaluationUnavailable();
    }
    final data = (res.data as Map).cast<String, dynamic>();
    if (data['success'] != true) {
      throw SpeakMissionEvaluationUnavailable(
        data['error']?.toString() ?? 'Evaluation unavailable',
      );
    }
    final scores = (data['scores'] as Map?)?.cast<String, dynamic>() ?? const {};
    final rubric = (data['rubric'] as Map?)?.cast<String, dynamic>() ?? const {};
    final model = data['model']?.toString() ?? '';
    final result = SpeakMissionEvaluationResult(
      scores: scores,
      rubric: rubric,
      model: model,
    );
    if (!result.isRubricGrounded) {
      throw const SpeakMissionEvaluationUnavailable();
    }
    return result;
  }
}
