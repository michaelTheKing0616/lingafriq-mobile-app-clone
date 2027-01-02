import 'dart:convert';

import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/games/gamekit/game_scoring.dart'
    show gameKitRealSpeakingScorerFlagKey;
import 'package:lingafriq/providers/dio_provider.dart' show client;
import 'package:lingafriq/services/ai_gateway_client.dart';
import 'package:lingafriq/services/feature_flag_service.dart';
import 'package:lingafriq/services/quiz/diacritic_grader.dart' show nfc;
import 'package:lingafriq/services/quiz/item_graders.dart' show foldAnswer;
import 'package:lingafriq/utils/supported_languages.dart';

/// Gateway mode that corrects learner writing (P6-026).
const String writingFeedbackMode = 'tutor_correct';

/// Longest text sent for one check.
const int writingFeedbackMaxLength = 1500;

const int _maxTokens = 900;
const int _maxNotes = 8;
const double _lowConfidence = 0.5;

/// ISO code for a stored learner language such as `yoruba`.
String writingLanguageCode(String language) {
  final String raw = language.trim().toLowerCase();
  final String key =
      SupportedLanguages.getKeyFromCode(raw) ??
      SupportedLanguages.getKeyFromDisplayName(raw) ??
      raw;
  return SupportedLanguages.getLanguageCode(key);
}

String _letters(String value) => foldAnswer(
  value.trim().toLowerCase().replaceAll('ǹ', 'n'),
  diacriticInsensitive: true,
);

/// True when two answers differ only in tone marks or letter marks.
bool writingOnlyMarksDiffer(String typed, String expected) {
  final String a = nfc(typed.trim());
  final String b = nfc(expected.trim());
  if (a.isEmpty || a.toLowerCase() == b.toLowerCase()) return false;
  return _letters(a) == _letters(b);
}

enum WritingCategory { tone, diacritic, grammar, register }

enum WritingFailure { notReleased, unavailable, offline, limit, tooLong }

/// One remark about part of the learner's text.
class WritingNote {
  const WritingNote({
    this.original,
    this.suggestion,
    this.explanation,
    this.category,
    this.isUncertain = false,
    this.isAboutTone = false,
    this.audioUrl,
  });

  final String? original;

  /// Always null when [isUncertain].
  final String? suggestion;

  /// Always null when [isUncertain].
  final String? explanation;
  final WritingCategory? category;
  final bool isUncertain;
  final bool isAboutTone;

  /// Native recording offered for an uncertain span.
  final String? audioUrl;
}

/// Outcome of one check. Either [failure] is set or the rest is filled.
class WritingReview {
  const WritingReview({
    this.suggestion,
    this.explanation,
    this.category,
    this.notes = const <WritingNote>[],
    this.hasNoChanges = false,
  }) : failure = null;

  const WritingReview.failed(WritingFailure this.failure)
    : suggestion = null,
      explanation = null,
      category = null,
      notes = const <WritingNote>[],
      hasNoChanges = false;

  final WritingFailure? failure;
  final String? suggestion;
  final String? explanation;
  final WritingCategory? category;
  final List<WritingNote> notes;
  final bool hasNoChanges;
}

typedef _Json = Map<dynamic, dynamic>;

final RegExp _uncertainWord = RegExp(
  'uncert|unsure|unclear|ambig|not[_ -]?sure|abstain|abstention',
  caseSensitive: false,
);

String? _text(_Json map, List<String> keys) {
  for (final String key in keys) {
    final Object? value = map[key];
    if (value is String && value.trim().isNotEmpty) return value.trim();
  }
  return null;
}

WritingCategory? _category(_Json map) {
  final String raw =
      (_text(map, const <String>['category', 'type', 'kind']) ?? '')
          .toLowerCase();
  if (raw.contains('tone') || raw.contains('tonal')) {
    return WritingCategory.tone;
  }
  if (raw.contains('diacritic')) return WritingCategory.diacritic;
  if (raw.contains('grammar')) return WritingCategory.grammar;
  if (raw.contains('register')) return WritingCategory.register;
  return null;
}

bool _isLow(Object? value) {
  if (value is num) return value <= 1 && value < _lowConfidence;
  return value is String && value.trim().toLowerCase() == 'low';
}

bool _isUncertain(_Json map) {
  for (final MapEntry<dynamic, dynamic> entry in map.entries) {
    final String key = '${entry.key}'.toLowerCase();
    final Object? value = entry.value;
    if (_uncertainWord.hasMatch(key)) {
      if (value == true) return true;
      if (value is String &&
          !<String>{
            '',
            'false',
            'none',
            'no',
          }.contains(value.trim().toLowerCase())) {
        return true;
      }
    }
    if (key.contains('confidence') && (_isLow(value) || value == true)) {
      return true;
    }
  }
  for (final String key in const <String>[
    'status',
    'state',
    'verdict',
    'action',
    'kind',
    'type',
    'category',
    'reason',
    'copy_key',
    'copyKey',
  ]) {
    final Object? value = map[key];
    if (value is String && _uncertainWord.hasMatch(value)) return true;
  }
  return false;
}

bool _mentionsTone(_Json map) {
  final WritingCategory? category = _category(map);
  if (category != null) {
    return category == WritingCategory.tone ||
        category == WritingCategory.diacritic;
  }
  return map.entries.any((MapEntry<dynamic, dynamic> e) {
    final String key = '${e.key}'.toLowerCase();
    if (key.contains('tone') && (e.value == true || _isLow(e.value))) {
      return true;
    }
    final Object? value = e.value;
    return value is String &&
        _uncertainWord.hasMatch(value) &&
        value.toLowerCase().contains('tone') &&
        !value.contains(' ');
  });
}

String? _audio(_Json map) => _text(map, const <String>[
  'audio_native_url',
  'native_audio_url',
  'nativeAudioUrl',
  'audio_url',
  'audioUrl',
]);

const List<String> _suggestionKeys = <String>[
  'suggestion',
  'suggested',
  'suggested_text',
  'suggestedText',
  'corrected',
  'corrected_text',
  'correctedText',
  'correction',
  'replacement',
  'to',
];

const List<String> _explanationKeys = <String>[
  'explanation',
  'feedback',
  'message',
  'summary',
];

String? _span(_Json map, String source) {
  final String? named = _text(map, const <String>[
    'original',
    'original_text',
    'originalText',
    'span',
    'text',
    'word',
    'token',
    'surface',
    'from',
  ]);
  if (named != null) return named;
  final Object? nested = map['span'];
  final _Json range = nested is Map ? nested : map;
  final Object? start = range['start'];
  final Object? end = range['end'];
  if (start is int && end is int && start >= 0 && end > start) {
    if (end <= source.length) return source.substring(start, end);
  }
  return null;
}

WritingNote? _note(
  Object? raw,
  String source, {
  required bool uncertain,
  bool aboutTone = false,
}) {
  if (raw is String) {
    final String text = raw.trim();
    if (text.isEmpty) return null;
    return uncertain
        ? WritingNote(original: text, isUncertain: true, isAboutTone: aboutTone)
        : WritingNote(explanation: text);
  }
  if (raw is! Map) return null;
  final String? original = _span(raw, source);
  final WritingCategory? category = _category(raw);
  if (uncertain || _isUncertain(raw)) {
    return WritingNote(
      original: original,
      category: category,
      isUncertain: true,
      isAboutTone: category == null
          ? aboutTone || _mentionsTone(raw)
          : _mentionsTone(raw),
      audioUrl: _audio(raw),
    );
  }
  final String? suggestion = _text(raw, _suggestionKeys);
  final String? explanation = _text(raw, _explanationKeys);
  if (suggestion == null && explanation == null) return null;
  return WritingNote(
    original: original,
    suggestion: suggestion,
    explanation: explanation,
    category: category,
  );
}

_Json? _decode(Object? raw) {
  if (raw is Map) return raw;
  if (raw is! String) return null;
  final int start = raw.indexOf('{');
  final int end = raw.lastIndexOf('}');
  if (start < 0 || end < start) return null;
  try {
    final Object? decoded = jsonDecode(raw.substring(start, end + 1));
    return decoded is Map ? decoded : null;
  } on FormatException {
    return null;
  }
}

Object? _content(Map<String, dynamic> body) {
  final Object? direct = body['content'] ?? body['answer'];
  if (direct != null) return direct;
  final Object? choices = body['choices'];
  if (choices is List && choices.isNotEmpty && choices.first is Map) {
    final Object? message = (choices.first as _Json)['message'];
    if (message is Map) return message['content'];
  }
  return null;
}

/// Reads a `tutor_correct` reply. Numeric scores are ignored, and anything
/// the reply marks as uncertain loses its suggested fix.
WritingReview parseWritingReview(Map<String, dynamic> body, String source) {
  final _Json? decoded = _decode(_content(body));
  final _Json data = decoded ?? body;

  final List<WritingNote> unclear = <WritingNote>[];
  final List<WritingNote> clear = <WritingNote>[];

  for (final _Json holder in <_Json>[data, if (decoded != null) body]) {
    for (final MapEntry<dynamic, dynamic> entry in holder.entries) {
      final String key = '${entry.key}'.toLowerCase();
      final Object? value = entry.value;
      if (!_uncertainWord.hasMatch(key)) continue;
      final List<Object?> items = value is List
          ? value.cast<Object?>()
          : value is Map
          ? <Object?>[value]
          : const <Object?>[];
      for (final Object? item in items) {
        // A bare list of unclear spans is how this mode reports tone.
        final WritingNote? note = _note(
          item,
          source,
          uncertain: true,
          aboutTone: true,
        );
        if (note != null) unclear.add(note);
      }
    }
  }

  final bool wholeUncertain =
      _isUncertain(data) || (decoded != null && _isUncertain(body));
  final Object? items =
      data['corrections'] ??
      data['suggestions'] ??
      data['edits'] ??
      data['issues'] ??
      data['spans'];
  if (items is List) {
    for (final Object? item in items) {
      final WritingNote? note = _note(item, source, uncertain: false);
      if (note == null) continue;
      if (note.isUncertain) {
        unclear.add(note);
      } else if (!wholeUncertain) {
        clear.add(note);
      }
    }
  }

  final WritingCategory? category = _category(data);
  if (wholeUncertain && unclear.isEmpty) {
    unclear.add(
      WritingNote(
        category: category,
        isUncertain: true,
        isAboutTone: _mentionsTone(data) || _mentionsTone(body),
        audioUrl: _audio(data) ?? _audio(body),
      ),
    );
  }

  final String? corrected = _text(data, const <String>[
    'corrected_text',
    'correctedText',
    'corrected',
    'suggested_text',
    'suggestedText',
  ]);
  final String? explanation = _text(
    data,
    decoded == null
        ? const <String>['explanation', 'feedback']
        : _explanationKeys,
  );

  if (unclear.isNotEmpty) {
    // The full rewrite and its summary may repeat the guess.
    final Set<String> hidden = <String>{
      for (final WritingNote note in unclear)
        if (note.original != null) _letters(note.original!),
    };
    final Iterable<WritingNote> safe = clear.where(
      (WritingNote note) =>
          note.original != null && !hidden.contains(_letters(note.original!)),
    );
    return WritingReview(
      notes: <WritingNote>[...unclear, ...safe].take(_maxNotes).toList(),
    );
  }
  if (corrected == null && explanation == null && clear.isEmpty) {
    return const WritingReview.failed(WritingFailure.unavailable);
  }
  final bool changed =
      corrected != null && nfc(corrected) != nfc(source.trim());
  return WritingReview(
    suggestion: changed ? corrected : null,
    explanation: explanation,
    category: changed ? category : null,
    notes: clear.take(_maxNotes).toList(),
    hasNoChanges: corrected != null && !changed && clear.isEmpty,
  );
}

/// Release gate for AI writing feedback (hard stop H1).
///
/// It follows the same default-off flag as the scorer. Writing is not a
/// speaking game, so the game adapter list does not apply.
class WritingFeedbackGate {
  WritingFeedbackGate({FeatureFlagService? flags})
    : _flags = flags ?? FeatureFlagService(safeDefault: false);

  final FeatureFlagService _flags;

  /// Read on every use, because a stale flag falls back to off.
  bool get isLive =>
      _flags.isOn(gameKitRealSpeakingScorerFlagKey, DateTime.now());
}

/// Sends learner writing to the backend AI gateway. Stores nothing.
class WritingFeedbackService {
  WritingFeedbackService(this._gateway, {WritingFeedbackGate? gate})
    : _gate = gate ?? WritingFeedbackGate();

  final AiGatewayClient _gateway;
  final WritingFeedbackGate _gate;

  bool get isLive => _gate.isLive;

  /// Returns feedback or a failure. Never throws and never edits [text].
  Future<WritingReview> review({
    required String text,
    required String language,
  }) async {
    if (!isLive) return const WritingReview.failed(WritingFailure.notReleased);
    final String source = text.trim();
    if (source.length > writingFeedbackMaxLength) {
      return const WritingReview.failed(WritingFailure.tooLong);
    }
    final String code = writingLanguageCode(language);
    try {
      final Map<String, dynamic> body = await _gateway.completeChat(
        mode: writingFeedbackMode,
        messages: <Map<String, String>>[
          <String, String>{
            'role': 'user',
            'content': jsonEncode(<String, String>{
              'learner_text': source,
              'target_language': code,
            }),
          },
        ],
        languageCode: code,
        maxTokens: _maxTokens,
      );
      return parseWritingReview(body, source);
    } on AiGatewayException catch (error) {
      if (error.errorCode == 'quota_exceeded') {
        return const WritingReview.failed(WritingFailure.limit);
      }
      return const WritingReview.failed(WritingFailure.unavailable);
    }
  }
}

final Provider<WritingFeedbackService> writingFeedbackServiceProvider =
    Provider<WritingFeedbackService>(
      (Ref ref) => WritingFeedbackService(AiGatewayClient(ref.read(client))),
    );
