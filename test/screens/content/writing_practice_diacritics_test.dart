import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/screens/content/writing_practice_screen.dart';

void main() {
  test('writing comparison keeps Yoruba and Igbo diacritics', () {
    expect(writingPracticeAnswersMatch('Ẹ káàrọ̀', 'Ẹ káàrọ̀'), isTrue);
    expect(writingPracticeAnswersMatch('  Ẹ káàrọ̀  ', 'Ẹ káàrọ̀'), isTrue);
    expect(writingPracticeAnswersMatch('Ẹ káàrọ̀', 'E kaaro'), isFalse);
    expect(writingPracticeAnswersMatch('E kaaro', 'Ẹ káàrọ̀'), isFalse);
    expect(writingPracticeAnswersMatch('ị̀', 'i'), isFalse);
    expect(writingPracticeAnswersMatch('káàrọ̀', 'kaaro'), isFalse);
  });

  test('WritingPracticeScreen is constructible without rewriting input', () {
    const screen = WritingPracticeScreen(language: 'yo');
    expect(screen.language, 'yo');
  });
}
