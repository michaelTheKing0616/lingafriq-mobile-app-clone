import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/design/tone_lens/tone_contour.dart';

const starterPackAsset = 'assets/data/onboarding/starter_pack.json';

enum StarterTheme { greeting, family, market, travel }

enum StarterRegion { west, east, central, south, north }

/// Text in the learner's app language, falling back to English.
class LocalText {
  const LocalText(this._values);
  final Map<String, String> _values;

  static LocalText? parse(Object? raw) {
    if (raw is! Map || raw['en'] is! String) return null;
    return LocalText({
      for (final e in raw.entries)
        if (e.value is String) '${e.key}': e.value as String,
    });
  }

  String of(String locale) => _values[locale] ?? _values['en']!;
}

class StarterWord {
  const StarterWord({
    required this.id,
    required this.theme,
    required this.text,
    required this.gloss,
    this.say = '',
    this.note,
    this.tones = const [],
    this.audio,
    this.audioSlow,
  });

  final String id;
  final StarterTheme theme;
  final String text;
  final String say;
  final LocalText gloss;
  final LocalText? note;
  final List<ToneContourKind> tones;

  /// Recorded native audio. Null means none exists yet.
  final String? audio;
  final String? audioSlow;

  bool get hasAudio => audio != null;

  static String? _clip(Object? v) =>
      v is String && v.trim().isNotEmpty ? v : null;

  factory StarterWord.fromJson(Map<String, dynamic> j) => StarterWord(
    id: j['id'] as String,
    theme: StarterTheme.values.byName(j['theme'] as String),
    text: j['text'] as String,
    say: j['say'] as String? ?? '',
    gloss:
        LocalText.parse(j['gloss']) ?? (throw const FormatException('gloss')),
    note: LocalText.parse(j['note']),
    tones: [
      for (final t in j['tones'] as List? ?? const [])
        ToneContourKind.values.byName(t as String),
    ],
    audio: _clip(j['audio']),
    audioSlow: _clip(j['audio_slow']),
  );
}

class StarterLanguage {
  const StarterLanguage({
    required this.code,
    required this.key,
    required this.endonym,
    required this.name,
    required this.region,
    this.variety,
    this.art,
    this.available = true,
    this.tonal = false,
    this.words = const [],
  });

  final String code;
  final String key;
  final String endonym;
  final LocalText name;
  final StarterRegion region;
  final LocalText? variety;
  final String? art;
  final bool available;
  final bool tonal;
  final List<StarterWord> words;

  StarterWord get greeting => words.first;

  List<StarterWord> themed(StarterTheme t) => [
    for (final w in words)
      if (w.theme == t) w,
  ];

  bool matches(String query, String locale) {
    final q = foldForSearch(query.trim());
    if (q.isEmpty) return true;
    return [
      endonym,
      name.of(locale),
      name.of('en'),
      key,
    ].any((s) => foldForSearch(s).contains(q));
  }

  factory StarterLanguage.fromJson(Map<String, dynamic> j) {
    final words = [
      for (final w in j['words'] as List? ?? const [])
        StarterWord.fromJson(w as Map<String, dynamic>),
    ];
    return StarterLanguage(
      code: j['code'] as String,
      key: j['key'] as String? ?? j['code'] as String,
      endonym: j['endonym'] as String,
      name: LocalText.parse(j['name']) ?? (throw const FormatException('name')),
      region: StarterRegion.values.byName(j['region'] as String),
      variety: LocalText.parse(j['variety']),
      art: j['art'] as String?,
      available: j['available'] == true && words.isNotEmpty,
      tonal: j['tonal'] == true,
      words: words,
    );
  }
}

const _folds = {
  'àáâãä': 'a',
  'èéêëẹɛ': 'e',
  'ìíîïị': 'i',
  'òóôõöọɔ': 'o',
  'ùúûüụ': 'u',
  'ṣ': 's',
  'ñńṅŋ': 'n',
  'ç': 'c',
  'ɓ': 'b',
  'ɗ': 'd',
  'ƙ': 'k',
};

/// Lowercases and strips common diacritics so "yoruba" finds "Yorùbá".
String foldForSearch(String s) {
  final out = StringBuffer();
  for (final r in s.toLowerCase().runes) {
    if (r >= 0x300 && r <= 0x36f) continue;
    var ch = String.fromCharCode(r);
    for (final e in _folds.entries) {
      if (e.key.contains(ch)) {
        ch = e.value;
        break;
      }
    }
    out.write(ch);
  }
  return out.toString();
}

class StarterPack {
  const StarterPack({required this.languages, this.review = 'beta'});
  final List<StarterLanguage> languages;
  final String review;

  bool get isBeta => review == 'beta';

  /// An available language, or null.
  StarterLanguage? find(String? code) {
    for (final l in languages) {
      if (l.code == code && l.available) return l;
    }
    return null;
  }

  factory StarterPack.parse(String source) {
    final j = jsonDecode(source);
    if (j is! Map<String, dynamic> || j['languages'] is! List) {
      throw const FormatException('starter_pack');
    }
    try {
      return StarterPack(
        review: j['review'] as String? ?? 'beta',
        languages: [
          for (final l in j['languages'] as List)
            StarterLanguage.fromJson(l as Map<String, dynamic>),
        ],
      );
    } on TypeError catch (e) {
      throw FormatException('$e');
    } on ArgumentError catch (e) {
      throw FormatException('$e');
    }
  }
}

final starterPackProvider = FutureProvider<StarterPack>(
  (ref) async => StarterPack.parse(
    await rootBundle.loadString(starterPackAsset, cache: false),
  ),
  retry: (_, _) => null,
);
