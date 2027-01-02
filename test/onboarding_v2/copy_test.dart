import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _arb(String l) =>
    jsonDecode(File('lib/l10n/app_$l.arb').readAsStringSync());

int _syllables(String raw) {
  final w = raw.toLowerCase().replaceAll("'", '');
  var n = RegExp('[aeiouy]+').allMatches(w).length;
  if (n > 1 && w.endsWith('e') && !RegExp(r'([^aeiouy]le|ee)$').hasMatch(w)) {
    n--;
  } else if (n > 1 && w.endsWith('ed') && !RegExp('[td]ed\$').hasMatch(w)) {
    n--;
  } else if (n > 1 &&
      w.endsWith('es') &&
      !RegExp(r'(s|x|z|ch|sh|c|g|[^aeiouy]l)es$').hasMatch(w)) {
    n--;
  }
  return n < 1 ? 1 : n;
}

List<String> _words(String t) => [
  for (final m in RegExp(
    r"[A-Za-z']+",
  ).allMatches(t.replaceAll(RegExp(r'\{\w+\}'), 'it')))
    m[0]!,
];

double _grade(String t) {
  final w = _words(t);
  final s = RegExp('[.!?]+').allMatches(t).length;
  final syl = w.fold(0, (n, x) => n + _syllables(x));
  return 0.39 * w.length / (s == 0 ? 1 : s) + 11.8 * syl / w.length - 15.59;
}

void main() {
  final en = _arb('en');
  final copy = {
    for (final e in en.entries)
      if (!e.key.startsWith('@') &&
          (en['@${e.key}'] as Map?)?['description'] == 'Onboarding v2.')
        e.key: e.value as String,
  };
  final source = [
    for (final d in ['steps', 'v2'])
      for (final f in Directory('lib/screens/onboarding/$d').listSync())
        (f as File).readAsStringSync(),
  ].join('\n');

  test('deck keys replace the old village questions', () {
    for (final k in [
      'onboardingWelcome',
      'onboardingAskTarget',
      'onboardingAskBirthYear',
      'onboardingAskWhy',
      'onboardingAskSpeak',
      'onboardingAskTime',
      'onboardingAskSave',
    ]) {
      expect(copy, contains(k));
      expect(source, contains('.$k'));
    }
  });

  test('every sentence of four words or more reads at grade 7 or below', () {
    expect(copy.length, greaterThan(200));
    final hard = {
      for (final e in copy.entries)
        // C19: the formula is meaningless on one to three word labels.
        if (_words(e.value).length > 3 && _grade(e.value) > 7)
          e.key: _grade(e.value),
    };
    expect(hard, isEmpty);
  });

  test('feedback copy reads at grade 7 or below', () {
    for (final e in copy.entries) {
      if (e.key.startsWith('journeyFb') && _words(e.value).length > 3) {
        expect(_grade(e.value), lessThanOrEqualTo(7), reason: e.key);
      }
    }
  });

  test('old phrases and learning styles are gone from the live flow', () {
    final all = '${copy.values.join('\n')}\n$source'.toLowerCase();
    for (final old in [
      'welcome elder',
      'weaver',
      "elder's question",
      'seek knowledge',
      'learning_style',
      'how do you learn best',
      'world-class',
      'seamless',
      '—',
    ]) {
      expect(all, isNot(contains(old)));
    }
  });

  test('French and Arabic cover every string', () {
    for (final l in ['fr', 'ar']) {
      final other = _arb(l);
      expect(copy.keys.where((k) => other[k] is! String), isEmpty, reason: l);
    }
  });
}
