// Pronunciation Scoring Service
// Provides pronunciation assessment with MFA service integration
// Falls back gracefully to basic scoring when MFA unavailable
// 
// Features:
// - MFA (Montreal Forced Aligner) integration when deployed
// - Phoneme-level error detection
// - Word-level scoring
// - Pronunciation feedback generation
// - Graceful fallback to basic scoring

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../config/api_contract.dart';
import 'env_config.dart';
import 'error/typed_errors.dart';

/// Stored pronunciation scoring language. Missing or blank stays null.
/// Does not invent english.
String? storedPronunciationScoringLanguage(String? language) {
  final String trimmed = language?.trim() ?? '';
  if (trimmed.isEmpty) return null;
  return trimmed;
}

/// Phoneme error detail
class PhonemeError {
  final String expectedPhoneme;
  final String actualPhoneme;
  final int position;
  final double confidence;
  final String? suggestion;

  PhonemeError({
    required this.expectedPhoneme,
    required this.actualPhoneme,
    required this.position,
    this.confidence = 0.5,
    this.suggestion,
  });

  Map<String, dynamic> toJson() => {
    'expectedPhoneme': expectedPhoneme,
    'actualPhoneme': actualPhoneme,
    'position': position,
    'confidence': confidence,
    'suggestion': suggestion,
  };

  factory PhonemeError.fromJson(Map<String, dynamic> json) {
    return PhonemeError(
      expectedPhoneme: json['expectedPhoneme'] ?? json['expected_phoneme'] ?? '',
      actualPhoneme: json['actualPhoneme'] ?? json['actual_phoneme'] ?? '',
      position: json['position'] ?? 0,
      confidence: (json['confidence'] ?? 0.5).toDouble(),
      suggestion: json['suggestion'],
    );
  }
}

/// Word-level error
class WordError {
  final String word;
  final int startIndex;
  final int endIndex;
  final double score;
  final List<PhonemeError> phonemeErrors;
  final String? feedback;

  WordError({
    required this.word,
    required this.startIndex,
    required this.endIndex,
    required this.score,
    this.phonemeErrors = const [],
    this.feedback,
  });

  Map<String, dynamic> toJson() => {
    'word': word,
    'startIndex': startIndex,
    'endIndex': endIndex,
    'score': score,
    'phonemeErrors': phonemeErrors.map((e) => e.toJson()).toList(),
    'feedback': feedback,
  };

  factory WordError.fromJson(Map<String, dynamic> json) {
    return WordError(
      word: json['word'] ?? '',
      startIndex: json['startIndex'] ?? json['start_index'] ?? 0,
      endIndex: json['endIndex'] ?? json['end_index'] ?? 0,
      score: (json['score'] ?? 0.5).toDouble(),
      phonemeErrors: (json['phonemeErrors'] ?? json['phoneme_errors'] ?? [])
          .map<PhonemeError>((e) => PhonemeError.fromJson(e))
          .toList(),
      feedback: json['feedback'],
    );
  }
}

/// Pronunciation alignment data
class PronunciationAlignment {
  final String referenceText;
  final List<Map<String, dynamic>> wordAlignments;
  final double duration;

  PronunciationAlignment({
    required this.referenceText,
    this.wordAlignments = const [],
    this.duration = 0.0,
  });

  Map<String, dynamic> toJson() => {
    'referenceText': referenceText,
    'wordAlignments': wordAlignments,
    'duration': duration,
  };

  factory PronunciationAlignment.fromJson(Map<String, dynamic> json) {
    return PronunciationAlignment(
      referenceText: json['referenceText'] ?? json['reference_text'] ?? '',
      wordAlignments: List<Map<String, dynamic>>.from(
        json['wordAlignments'] ?? json['word_alignments'] ?? []
      ),
      duration: (json['duration'] ?? 0.0).toDouble(),
    );
  }
}

/// Pronunciation scoring result
class PronunciationResult {
  final double overallScore;
  final List<PhonemeError> phonemeErrors;
  final List<WordError> wordErrors;
  final PronunciationAlignment? alignment;
  final String feedback;
  final String model;
  final bool usedFallback;
  final Map<String, dynamic> metadata;

  PronunciationResult({
    required this.overallScore,
    this.phonemeErrors = const [],
    this.wordErrors = const [],
    this.alignment,
    required this.feedback,
    required this.model,
    this.usedFallback = false,
    this.metadata = const {},
  });

  /// Get quality level based on score
  String get qualityLevel {
    if (overallScore >= 0.9) return 'excellent';
    if (overallScore >= 0.75) return 'good';
    if (overallScore >= 0.6) return 'fair';
    if (overallScore >= 0.4) return 'needs_practice';
    return 'try_again';
  }

  /// Get emoji for quality level
  String get qualityEmoji {
    switch (qualityLevel) {
      case 'excellent': return '🌟';
      case 'good': return '👍';
      case 'fair': return '👌';
      case 'needs_practice': return '💪';
      default: return '🔄';
    }
  }

  Map<String, dynamic> toJson() => {
    'overallScore': overallScore,
    'phonemeErrors': phonemeErrors.map((e) => e.toJson()).toList(),
    'wordErrors': wordErrors.map((e) => e.toJson()).toList(),
    'alignment': alignment?.toJson(),
    'feedback': feedback,
    'model': model,
    'usedFallback': usedFallback,
    'qualityLevel': qualityLevel,
    'metadata': metadata,
  };
}

/// Pronunciation Scoring Service
class PronunciationScoringService {
  static final PronunciationScoringService _instance = PronunciationScoringService._internal();
  factory PronunciationScoringService() => _instance;

  final Dio _dio;
  final String? _mfaServiceUrlOverride;

  PronunciationScoringService._internal()
      : _dio = Dio(),
        _mfaServiceUrlOverride = null;

  @visibleForTesting
  PronunciationScoringService.testing(
    this._dio, {
    String? mfaServiceUrl,
  }) : _mfaServiceUrlOverride = mfaServiceUrl;
  
  // MFA service URL (optional)
  String? get _mfaServiceUrl =>
      _mfaServiceUrlOverride ?? EnvConfig.mfaServiceUrl;
  
  // Backend hybrid-polie endpoint
  String get _backendPronounceUrl => '${ApiContract.baseUrl}/hybrid-polie/pronounce';

  /// Score pronunciation
  /// 
  /// Attempts to use MFA service if configured, falls back to basic scoring
  Future<PronunciationResult> scorePronunciation({
    required String audioUrl,
    required String referenceText,
    required String? language,
    String? userId,
  }) async {
    if (audioUrl.trim().isEmpty || referenceText.trim().isEmpty) {
      throw pronunciationUnavailable;
    }

    final String? storedLanguage =
        storedPronunciationScoringLanguage(language);
    if (storedLanguage == null) {
      throw pronunciationUnavailable;
    }

    // Try MFA service first if configured
    if (_mfaServiceUrl != null && _mfaServiceUrl!.isNotEmpty) {
      try {
        final mfaResult = await _scoreMFA(
          audioUrl: audioUrl,
          referenceText: referenceText,
          language: storedLanguage,
        );
        return mfaResult;
      } catch (e) {
        debugPrint('MFA service failed, falling back to basic scoring: $e');
        // Fall through to backend/basic scoring
      }
    }

    // Try backend hybrid-polie service
    try {
      final backendResult = await _scoreViaBackend(
        audioUrl: audioUrl,
        referenceText: referenceText,
        language: storedLanguage,
      );
      return backendResult;
    } catch (e) {
      debugPrint('Backend pronunciation scoring failed: $e');
    }

    throw pronunciationUnavailable;
  }

  /// Score using MFA service
  Future<PronunciationResult> _scoreMFA({
    required String audioUrl,
    required String referenceText,
    required String language,
  }) async {
    final String? mfaLanguage = _mapToMFALanguage(language);
    if (mfaLanguage == null) {
      throw pronunciationUnavailable;
    }

    final response = await _dio.post(
      _mfaServiceUrl!,
      data: {
        'audio_url': audioUrl,
        'reference_text': referenceText,
        'language': mfaLanguage,
      },
      options: Options(
        receiveTimeout: const Duration(seconds: 30),
        headers: {'Content-Type': 'application/json'},
      ),
    );

    if (response.statusCode == 200 && response.data != null) {
      final data = response.data;
      final rawScore = data['score'];
      if (rawScore is! num) throw pronunciationUnavailable;
      final score = rawScore.toDouble();

      return PronunciationResult(
        overallScore: score,
        phonemeErrors: (data['phoneme_errors'] ?? [])
            .map<PhonemeError>((e) => PhonemeError.fromJson(e))
            .toList(),
        wordErrors: (data['word_errors'] ?? [])
            .map<WordError>((e) => WordError.fromJson(e))
            .toList(),
        alignment: data['alignment'] != null 
            ? PronunciationAlignment.fromJson(data['alignment'])
            : null,
        feedback: _generateFeedback(
          score,
          data['phoneme_errors'] ?? [],
          language,
        ),
        model: 'MFA',
        usedFallback: false,
        metadata: {
          'mfa_version': data['version'],
          'processing_time': data['processing_time'],
        },
      );
    }

    throw Exception('Invalid MFA response');
  }

  /// Score via backend hybrid-polie service
  Future<PronunciationResult> _scoreViaBackend({
    required String audioUrl,
    required String referenceText,
    required String language,
  }) async {
    final response = await _dio.post(
      _backendPronounceUrl,
      data: {
        'audioUrl': audioUrl,
        'referenceText': referenceText,
        'language': language,
      },
      options: Options(
        receiveTimeout: const Duration(seconds: 30),
        headers: {'Content-Type': 'application/json'},
      ),
    );

    if (response.statusCode == 200 && response.data != null) {
      final data = response.data;
      if (data['model'] == 'fallback' || data['code'] == 'pronunciation_unavailable') {
        throw pronunciationUnavailable;
      }
      final rawScore = data['score'];
      if (rawScore is! num) throw pronunciationUnavailable;
      final isFallback = false;

      return PronunciationResult(
        overallScore: rawScore.toDouble(),
        phonemeErrors: (data['phonemeErrors'] ?? [])
            .map<PhonemeError>((e) => PhonemeError.fromJson(e))
            .toList(),
        wordErrors: (data['wordErrors'] ?? [])
            .map<WordError>((e) => WordError.fromJson(e))
            .toList(),
        alignment: data['alignment'] != null 
            ? PronunciationAlignment.fromJson(data['alignment'])
            : null,
        feedback: data['feedback'] ?? _generateFeedback(
          rawScore.toDouble(),
          [],
          language,
        ),
        model: data['model'] ?? 'backend',
        usedFallback: isFallback,
        metadata: {
          'note': data['note'],
        },
      );
    }

    throw Exception('Invalid backend response');
  }

  /// Generate human-readable feedback
  String _generateFeedback(
    double score, 
    List<dynamic> phonemeErrors,
    String language,
  ) {
    final buffer = StringBuffer();
    
    // Overall assessment
    if (score >= 0.9) {
      buffer.writeln('Excellent pronunciation! 🌟');
      buffer.writeln('You sound like a native speaker.');
    } else if (score >= 0.75) {
      buffer.writeln('Good job! 👍');
      buffer.writeln('Your pronunciation is clear and understandable.');
    } else if (score >= 0.6) {
      buffer.writeln('Not bad! 👌');
      buffer.writeln('Keep practicing to improve your accent.');
    } else if (score >= 0.4) {
      buffer.writeln('Keep practicing! 💪');
      buffer.writeln('Focus on the sounds that are different from your native language.');
    } else {
      buffer.writeln('Let\'s try again! 🔄');
      buffer.writeln('Listen to the correct pronunciation and try to match it.');
    }

    // Specific feedback for phoneme errors
    if (phonemeErrors.isNotEmpty && phonemeErrors.length <= 3) {
      buffer.writeln('\nAreas to focus on:');
      for (final error in phonemeErrors.take(3)) {
        if (error is Map && error['suggestion'] != null) {
          buffer.writeln('• ${error['suggestion']}');
        }
      }
    }

    // Language-specific tips
    buffer.writeln(_getLanguageTip(language));

    return buffer.toString().trim();
  }

  /// Get language-specific pronunciation tip
  String _getLanguageTip(String language) {
    final lang = language.toLowerCase();
    
    switch (lang) {
      case 'yoruba':
        return '\n\n💡 Tip: Pay attention to tone marks (à, á, è, é, etc.) - they change word meaning!';
      case 'swahili':
        return '\n\n💡 Tip: Stress usually falls on the second-to-last syllable.';
      case 'hausa':
        return '\n\n💡 Tip: Watch for the ejective consonants (ɗ, ɓ, ƙ) - they\'re unique to Hausa!';
      case 'igbo':
        return '\n\n💡 Tip: Igbo has two tones (high and low) - practice hearing the difference.';
      case 'zulu':
        return '\n\n💡 Tip: Click consonants take practice - start with the dental click (c).';
      case 'amharic':
        return '\n\n💡 Tip: Practice the ejective sounds - they\'re consonants with a "pop".';
      default:
        return '';
    }
  }

  /// Map a stored language to an MFA-supported code.
  /// Missing, blank, or unmapped languages stay unmapped.
  String? _mapToMFALanguage(String language) {
    final String? storedLanguage =
        storedPronunciationScoringLanguage(language);
    if (storedLanguage == null) return null;

    final mapping = {
      'english': 'english',
      'yoruba': 'yoruba',
      'swahili': 'swahili',
      'hausa': 'hausa',
      'igbo': 'igbo',
      'zulu': 'zulu',
      'xhosa': 'xhosa',
      'amharic': 'amharic',
      'french': 'french',
      'arabic': 'arabic',
      'portuguese': 'portuguese',
    };

    return mapping[storedLanguage.toLowerCase()];
  }

  /// Check if MFA service is available
  Future<bool> isMFAAvailable() async {
    if (_mfaServiceUrl == null || _mfaServiceUrl!.isEmpty) {
      return false;
    }

    try {
      final response = await _dio.get(
        '$_mfaServiceUrl/health',
        options: Options(receiveTimeout: const Duration(seconds: 5)),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}
