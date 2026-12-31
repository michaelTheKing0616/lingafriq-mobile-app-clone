// Historical Personas: display helpers built on the backend personality
// payload and the curated persona-mission vocabulary. No invented quotes.

import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../../services/ai/historical_personality_service.dart';

class PersonaPhrase {
  const PersonaPhrase(this.text, this.meaning);
  final String text;
  final String meaning;
}

/// Curated phrases taken from assets/data/persona_missions.json (greetings,
/// thanks, polite requests). Everyday language, never attributed as quotes.
const Map<String, List<PersonaPhrase>> kPersonaPhrases = {
  'yoruba': [
    PersonaPhrase('Ẹ kú àárọ̀', 'Good morning'),
    PersonaPhrase('Ẹ jọ̀wọ́', 'Please'),
    PersonaPhrase('Ẹ ṣé pupọ̀', 'Thank you very much'),
  ],
  'hausa': [
    PersonaPhrase('Sannu', 'Hello'),
    PersonaPhrase('Ina lafiya?', 'How are you?'),
    PersonaPhrase('A hankuri', 'Gently, please be patient'),
  ],
  'swahili': [
    PersonaPhrase('Habari', 'How are you?'),
    PersonaPhrase('Karibu', 'Welcome'),
    PersonaPhrase('Asante', 'Thank you'),
  ],
  'pidgin': [
    PersonaPhrase('How far?', 'How are you?'),
    PersonaPhrase('Abeg', 'Please'),
    PersonaPhrase('No wahala', 'No problem'),
  ],
  'igbo': [
    PersonaPhrase('Ndewo', 'Hello'),
    PersonaPhrase('Kedu ka ị mere?', 'How are you?'),
    PersonaPhrase('Daalụ', 'Thank you'),
  ],
  'zulu': [
    PersonaPhrase('Sawubona', 'Hello'),
    PersonaPhrase('Unjani?', 'How are you?'),
    PersonaPhrase('Siyabonga', 'Thank you'),
  ],
  'xhosa': [
    PersonaPhrase('Molo', 'Hello'),
    PersonaPhrase('Unjani?', 'How are you?'),
    PersonaPhrase('Enkosi', 'Thank you'),
  ],
  'wolof': [
    PersonaPhrase('Nanga def', 'How are you?'),
    PersonaPhrase('Maa ngi fi', 'I am fine'),
    PersonaPhrase('Jërëjëf', 'Thank you'),
  ],
  'afrikaans': [
    PersonaPhrase('Goeie môre', 'Good morning'),
    PersonaPhrase('Hoe gaan dit?', 'How are you?'),
    PersonaPhrase('Dankie', 'Thank you'),
  ],
  'amharic': [
    PersonaPhrase('ሰላም', 'Hello, peace'),
    PersonaPhrase('እባክህ', 'Please'),
    PersonaPhrase('አመሰግናለሁ', 'Thank you'),
  ],
  'twi': [
    PersonaPhrase('Maakye', 'Good morning'),
    PersonaPhrase('Ɛte sɛn?', 'How are you?'),
    PersonaPhrase('Meda wo ase', 'Thank you'),
  ],
  'somali': [
    PersonaPhrase('Salaan', 'Greetings'),
    PersonaPhrase('Sidee tahay?', 'How are you?'),
    PersonaPhrase('Mahadsanid', 'Thank you'),
  ],
  'lingala': [
    PersonaPhrase('Mbote', 'Hello'),
    PersonaPhrase('Boni?', 'How are you?'),
    PersonaPhrase('Matondi', 'Thank you'),
  ],
  'shona': [
    PersonaPhrase('Mhoro', 'Hello'),
    PersonaPhrase('Makadii?', 'How are you?'),
    PersonaPhrase('Ndatenda', 'Thank you'),
  ],
};

const Map<String, String> _personaLanguageCodes = {
  'yo': 'yoruba',
  'ha': 'hausa',
  'ig': 'igbo',
  'sw': 'swahili',
  'zu': 'zulu',
  'xh': 'xhosa',
  'am': 'amharic',
  'tw': 'twi',
  'af': 'afrikaans',
  'wo': 'wolof',
  'so': 'somali',
  'ln': 'lingala',
  'sn': 'shona',
};

const Map<String, String> _languageAliases = {
  'akan': 'twi',
  'asante twi': 'twi',
  'nigerian pidgin': 'pidgin',
  'pcm': 'pidgin',
  'kiswahili': 'swahili',
  'isizulu': 'zulu',
  'isixhosa': 'xhosa',
};

/// Normalises a language label ("English/Xhosa", "Yoruba") to a phrase key.
/// Prefers the learner's language when the persona speaks it, then any
/// African language with curated phrases.
String? personaPhraseLanguage(String language, {String? learnerLanguage}) {
  final parts = language
      .toLowerCase()
      .split(RegExp(r'[/,&]| and '))
      .map((s) => _languageAliases[s.trim()] ?? s.trim())
      .where((s) => s.isNotEmpty)
      .toList();
  final learner = learnerLanguage?.trim().toLowerCase();
  if (learner != null && learner.isNotEmpty) {
    final l = _languageAliases[_personaLanguageCodes[learner] ?? learner] ??
        (_personaLanguageCodes[learner] ?? learner);
    if (kPersonaPhrases.containsKey(l)) return l;
  }
  for (final p in parts) {
    if (kPersonaPhrases.containsKey(p)) return p;
  }
  return null;
}

String _cap(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

/// Display name of the practice language, or empty when none is curated.
String personaPracticeLanguageName(
  HistoricalPersonality p, {
  String? learnerLanguage,
}) {
  final key =
      personaPhraseLanguage(p.language, learnerLanguage: learnerLanguage);
  return key == null ? '' : _cap(key);
}

List<PersonaPhrase> personaPhrasesFor(
  HistoricalPersonality p, {
  String? learnerLanguage,
}) {
  final key =
      personaPhraseLanguage(p.language, learnerLanguage: learnerLanguage);
  return key == null ? const [] : kPersonaPhrases[key]!;
}

/// Scenic painting language for a persona (falls back to the Yoruba scene).
String personaScenicLanguage(HistoricalPersonality p) =>
    personaPhraseLanguage(p.language) ?? 'yoruba';

String _ordinalCentury(int c) {
  final suffix = (c % 100 >= 11 && c % 100 <= 13)
      ? 'th'
      : switch (c % 10) { 1 => 'st', 2 => 'nd', 3 => 'rd', _ => 'th' };
  return '$c$suffix century';
}

int? _yearOf(String? raw) {
  if (raw == null) return null;
  final m = RegExp(r'\d{3,4}').firstMatch(raw);
  if (m == null) return null;
  final y = int.tryParse(m.group(0)!);
  if (y == null) return null;
  return raw.toUpperCase().contains('BC') ? -y : y;
}

/// Era label: backend cultural_context.era, else derived from life dates.
String personaEraLabel(HistoricalPersonality p) {
  final era = (p.culturalContext['era'] ?? '').toString().trim();
  if (era.isNotEmpty) return era;
  final birth = _yearOf(p.birthDate);
  final death = _yearOf(p.deathDate);
  final anchor = death ?? birth;
  if (anchor == null || anchor <= 0) {
    final b = p.birthDate?.trim() ?? '';
    final d = p.deathDate?.trim() ?? '';
    if (b.isEmpty && d.isEmpty) return '';
    return [b, d].where((s) => s.isNotEmpty).join(' – ');
  }
  final c1 = birth != null && birth > 0 ? ((birth - 1) ~/ 100) + 1 : null;
  final c2 = ((anchor - 1) ~/ 100) + 1;
  if (c1 != null && c1 != c2) {
    return '${_ordinalCentury(c1)} – ${_ordinalCentury(c2)}';
  }
  return _ordinalCentury(c2);
}

/// Life dates as "1918 – 2013" when known.
String personaLifeDates(HistoricalPersonality p) {
  final b = p.birthDate?.trim() ?? '';
  final d = p.deathDate?.trim() ?? '';
  if (b.isEmpty && d.isEmpty) return '';
  return '${b.isEmpty ? '?' : b} – ${d.isEmpty ? '?' : d}';
}

/// "Lesson from history": a documented achievement, or the first bio sentence.
/// Always a factual summary, never presented as the person's words.
String personaLesson(HistoricalPersonality p) {
  for (final a in p.achievements) {
    if (a.trim().isNotEmpty) return a.trim();
  }
  final bio = p.biography.trim();
  if (bio.isEmpty) return '';
  final end = bio.indexOf('. ');
  return end > 0 ? bio.substring(0, end + 1) : bio;
}

/// Short bio for gallery cards.
String personaShortBio(HistoricalPersonality p, {int max = 120}) {
  final bio = p.biography.trim();
  if (bio.length <= max) return bio;
  final cut = bio.lastIndexOf(' ', max);
  return '${bio.substring(0, cut > 40 ? cut : max).trim()}…';
}

/// Initials for the portrait medallion.
String personaInitials(String name) {
  final words = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((w) =>
          w.isNotEmpty &&
          w[0].toUpperCase() == w[0] &&
          RegExp(r'[A-Za-zÀ-ÿ]').hasMatch(w[0]))
      .toList();
  if (words.isEmpty) return '?';
  if (words.length == 1) return words.first[0].toUpperCase();
  return (words.first[0] + words.last[0]).toUpperCase();
}

/// Conversation starters: persona-mission prompts for the persona's language
/// first, then neutral, respectful prompts.
Future<List<String>> personaConversationStarters(
  HistoricalPersonality p, {
  String? learnerLanguage,
}) async {
  final starters = <String>[];
  final key =
      personaPhraseLanguage(p.language, learnerLanguage: learnerLanguage);
  if (key != null) {
    try {
      final raw =
          await rootBundle.loadString('assets/data/persona_missions.json');
      final json = jsonDecode(raw) as Map<String, dynamic>;
      for (final m in (json['missions'] as List? ?? const [])) {
        if (m is! Map ||
            (m['language'] ?? '').toString().toLowerCase() != key) {
          continue;
        }
        for (final s in (m['steps'] as List? ?? const [])) {
          final prompt = s is Map ? (s['polie_prompt'] ?? '').toString() : '';
          if (prompt.trim().isNotEmpty) starters.add(prompt.trim());
        }
      }
    } catch (_) {}
  }
  starters.addAll(const [
    'What was life like when you were young?',
    'What are you most proud of?',
    'What can we learn from your time?',
  ]);
  return starters.toSet().take(4).toList();
}

/// LingAI-style hint steps for speaking in the target language.
List<String> personaHintSteps(
  HistoricalPersonality p, {
  String? learnerLanguage,
}) {
  final phrases = personaPhrasesFor(p, learnerLanguage: learnerLanguage);
  if (phrases.isEmpty) {
    return const [
      'Start with a polite greeting.',
      'Ask one short question about their life or work.',
      'Thank them before you say goodbye.',
    ];
  }
  final name =
      personaPracticeLanguageName(p, learnerLanguage: learnerLanguage);
  return [
    for (final ph in phrases) '$name: "${ph.text}" means "${ph.meaning}".',
    'Put it together: greet them, ask one question, then thank them.',
  ];
}
