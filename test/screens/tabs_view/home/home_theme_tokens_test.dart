import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/design/tokens.g.dart';
import 'package:lingafriq/screens/tabs_view/home/home_parts.dart';

/// Designed Home language-tile colours. Values must stay exact so a later
/// token swap cannot drift the rendered palette.
const Map<String, (int, int)> _kCuratedTileArgb = {
  'swahili': (0xFF0B6262, 0xFF5FD0C4),
  'yoruba': (0xFF2E3A87, 0xFF9FB0FF),
  'hausa': (0xFF8A4A10, 0xFFF2B35B),
  'zulu': (0xFF8A2D4F, 0xFFF59AB8),
  'igbo': (0xFF1F6B3A, 0xFF8EE0A6),
  'amharic': (0xFF5B3A9A, 0xFFC6B2FF),
  'twi': (0xFF9C3B12, 0xFFFFB27A),
  'xhosa': (0xFF2F4F7A, 0xFF9CC3F5),
  'pidgin': (0xFF6A5A0A, 0xFFF2D65B),
  'igala': (0xFF7A2E2E, 0xFFF0A08A),
  'tiv': (0xFF3F5E1A, 0xFFC4E58A),
  'somali': (0xFF155A8A, 0xFF8CCBF5),
  'shona': (0xFF6B4423, 0xFFE8B98A),
  'lingala': (0xFF0F5E4A, 0xFF7FE0C2),
  'kinyarwanda': (0xFF3A5A8C, 0xFFB5D0FF),
  'wolof': (0xFF7A3F6E, 0xFFF0B0E0),
};

void main() {
  test('Yoruba Home tile fill uses LingAfriqTokens.navy', () {
    expect(kLanguageIdentities()['yoruba']!.base, LingAfriqTokens.navy);
    expect(LingAfriqTokens.navy.toARGB32(), 0xFF2E3A87);
  });

  test('curated Home language tiles keep their designed ARGB colours', () {
    final identities = kLanguageIdentities();
    expect(identities.keys, unorderedEquals(_kCuratedTileArgb.keys));
    for (final entry in _kCuratedTileArgb.entries) {
      final identity = identities[entry.key]!;
      expect(
        identity.base.toARGB32(),
        entry.value.$1,
        reason: '${entry.key} base',
      );
      expect(
        identity.accent.toARGB32(),
        entry.value.$2,
        reason: '${entry.key} accent',
      );
    }
  });

  test('remaining Home Color literals have no exact LingAfriqTokens match', () {
    final tokenSource = File('lib/design/tokens.g.dart').readAsStringSync();
    final homeSource = File(
      'lib/screens/tabs_view/home/home_parts.dart',
    ).readAsStringSync();
    final tokenValues = RegExp(r'Color\((0x[0-9A-Fa-f]+)\)')
        .allMatches(tokenSource)
        .map((match) => match.group(1)!.toUpperCase())
        .toSet();
    final remaining = RegExp(r'Color\((0x[0-9A-Fa-f]+)\)')
        .allMatches(homeSource)
        .map((match) => match.group(1)!.toUpperCase())
        .toList();

    expect(remaining, isNotEmpty);
    for (final literal in remaining) {
      expect(
        tokenValues.contains(literal),
        isFalse,
        reason:
            '$literal already exists on LingAfriqTokens and should use that token',
      );
    }
  });
}
