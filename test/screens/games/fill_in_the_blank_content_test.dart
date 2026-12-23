import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/screens/games/fill_in_the_blank_content.dart';
import 'package:lingafriq/screens/games/fill_in_the_blank_game.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Yoruba loads expert-reviewed pattern cloze items with stored recordings',
      () async {
    final items = await const FillInTheBlankContentLoader().load('Yoruba');
    expect(items, isNotEmpty);
    for (final item in items) {
      expect(item.sentenceWithBlank, contains(kFillInTheBlankMarker));
      expect(item.sentenceWithBlank, isNot(contains(item.expectedAnswer + '  ')));
      expect(item.audioPath, startsWith('https://'));
      expect(item.grammarSkillId, startsWith('yo.pat.'));
      expect(item.dialogueSource, contains('patterns/yo.json#'));
    }
    expect(items.map((i) => i.expectedAnswer).toSet(), contains('ń'));
  });

  test('language without reviewed pattern audio gets no invented items',
      () async {
    final items = await const FillInTheBlankContentLoader().load('Swahili');
    expect(items, isEmpty);
  });
}
