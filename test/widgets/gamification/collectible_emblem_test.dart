
import 'package:flutter/material.dart' hide Badge;
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/models/badge_model.dart';
import 'package:lingafriq/widgets/gamification/collectible_emblem.dart';
import 'package:lingafriq/widgets/gamification/emblem_catalog.g.dart';
import 'package:lingafriq/widgets/gamification/emblem_svg.dart';

void main() {
  test('every primary badge id has its own emblem', () {
    for (final Badge b in BadgeDefinitions.getAllBadges()) {
      expect(kEmblemSvg.containsKey('badge:' + b.id), isTrue, reason: b.id);
    }
  });

  test('known ids resolve and unknown ids do not', () {
    expect(emblemSourceFor('streak_7', catalog: 'achievement'), isNotNull);
    expect(emblemSourceFor('does_not_exist'), isNull);
  });

  test('every emblem parses into drawable shapes', () {
    for (final MapEntry<String, String> e in kEmblemSvg.entries) {
      expect(EmblemSvg.parse(e.value).shapeCount, greaterThan(1), reason: e.key);
    }
  });

  testWidgets('badge and currency icons paint', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Row(children: [
        CollectibleBadgeIcon(id: 'streak_7', catalog: 'achievement'),
        CollectibleBadgeIcon(id: 'unknown', locked: true),
        CurrencyIcon(currency: WalletCurrency.cowries),
        CurrencyIcon(currency: WalletCurrency.manillas),
      ]),
    ));
    expect(find.byType(CustomPaint), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
