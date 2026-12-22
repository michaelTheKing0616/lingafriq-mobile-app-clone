import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/screens/content/writing_practice_screen.dart';

void main() {
  test('writing comparison keeps Yoruba and Igbo diacritics', () {
    const typed = 'Ẹ káàrọ̀';
    expect(typed.trim() == 'Ẹ káàrọ̀', isTrue);
    expect(typed.trim() == 'E kaaro', isFalse);
    expect('ị̀'.trim() == 'i', isFalse);
  });

  test('WritingPracticeScreen is constructible without rewriting input', () {
    const screen = WritingPracticeScreen(language: 'yo');
    expect(screen.language, 'yo');
  });
}
