import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../models/placement_question.dart';
import 'curriculum_service.dart';
import 'placement/cat_engine.dart';
import '../utils/text_sanitizer.dart';

/// Stored CEFR for a generated placement exercise.
/// Missing, null, or blank stays unlabeled. Does not invent A1.
String storedPlacementExerciseLevel(Object? value) {
  if (value == null) {
    return '';
  }
  return value.toString().trim();
}

/// Map one generated exercise into a placement question, or null when unusable.
/// A missing stored level stays unlabeled.
PlacementQuestion? placementQuestionFromGeneratedExercise({
  required Map<dynamic, dynamic> exercise,
  required String languageCode,
  required int counter,
}) {
  final type = (exercise['type'] ?? '').toString().toLowerCase();
  final prompt = (exercise['prompt'] ?? '').toString();
  final options =
      (exercise['options'] as List?)?.map((e) => e.toString()).toList();
  final answer = exercise['answer'];

  if (prompt.isEmpty || options == null || options.length < 2) {
    return null;
  }

  final correctIndex = options.indexWhere(
    (o) =>
        o.toString().trim().toLowerCase() ==
        answer.toString().trim().toLowerCase(),
  );
  if (correctIndex < 0) {
    return null;
  }

  final level = storedPlacementExerciseLevel(exercise['level']);
  final skill = type.contains('grammar')
      ? 'grammar'
      : type.contains('listening')
          ? 'listening'
          : type.contains('reading')
              ? 'reading'
              : 'vocab';

  return PlacementQuestion(
    id: 'gen_${languageCode}_${level}_$counter',
    languageCode: languageCode,
    level: level,
    skill: skill,
    prompt: prompt,
    options: options,
    correctIndex: correctIndex,
  );
}

/// Static placement test content and evaluation logic.
/// This gives each supported language a small but meaningful set of
/// questions at different CEFR bands. The structure is easy to extend.
class PlacementTestService {
  static List<PlacementQuestion> _sanitizeQuestions(List<PlacementQuestion> qs) {
    return qs
        .map(
          (q) => PlacementQuestion(
            id: q.id,
            languageCode: q.languageCode,
            level: q.level,
            skill: q.skill,
            prompt: TextSanitizer.sanitize(q.prompt),
            options: q.options.map(TextSanitizer.sanitize).toList(),
            correctIndex: q.correctIndex,
          ),
        )
        .toList();
  }

  /// Load questions for a language, expanding the static bank with
  /// curriculum- and Polie-generated items when available.
  static Future<List<PlacementQuestion>> loadQuestionsForLanguage(
    dynamic ref,
    String languageCode,
  ) async {
    // Start from the curated static bank.
    final base = questionsForLanguage(languageCode);

    try {
      final curriculumService = CurriculumService(ref as Ref);
      final langKey = languageCode.toLowerCase();

      // Try to generate a small set of additional exercises using Polie,
      // seeded from curriculum vocab/grammar when available.
      final compactA1 = await curriculumService.loadCompactCurriculum(langKey, 'A1');
      final vocabList = <Map<String, dynamic>>[];
      final grammarList = <String>[];

      if (compactA1 != null) {
        final units = (compactA1['units'] as List?) ?? [];
        if (units.isNotEmpty) {
          final firstUnit = units.first as Map<String, dynamic>;
          final lessons = (firstUnit['lessons'] as List?) ?? [];
          if (lessons.isNotEmpty) {
            final firstLesson = lessons.first as Map<String, dynamic>;
            final vocab = (firstLesson['vocab'] as List?) ?? [];
            for (final v in vocab.take(8)) {
              if (v is Map<String, dynamic>) {
                final word = (v['word'] ?? '').toString();
                final meaning = (v['meaning'] ?? '').toString();
                if (word.isNotEmpty && meaning.isNotEmpty) {
                  vocabList.add({'word': word, 'meaning': meaning});
                }
              } else if (v is String) {
                vocabList.add({'word': v, 'meaning': ''});
              }
            }
            final grammar = (firstLesson['grammar'] as List?) ?? [];
            for (final g in grammar.take(4)) {
              grammarList.add(g.toString());
            }
          }
        }
      }

      // Fall back to deriving a bit of vocab from static questions if needed.
      if (vocabList.isEmpty) {
        for (final q in base.take(6)) {
          vocabList.add({
            'word': q.prompt,
            'meaning': q.options[q.correctIndex],
          });
        }
      }

      final exercises = await curriculumService.generateExercises(
        language: langKey,
        level: 'A1',
        vocab: vocabList,
        grammar: grammarList,
      );

      final generated = <PlacementQuestion>[];
      var counter = 0;
      for (final ex in exercises) {
        if (counter >= 8) break; // keep placement test tight
        final question = placementQuestionFromGeneratedExercise(
          exercise: ex,
          languageCode: langKey,
          counter: counter,
        );
        if (question == null) continue;
        generated.add(question);
        counter++;
      }

      if (generated.isEmpty) {
        return _sanitizeQuestions(base);
      }

      // Combine static and generated, giving a richer, multi-skill placement.
      return _sanitizeQuestions([...base, ...generated]);
    } catch (_) {
      // If anything goes wrong, fall back to the static bank.
      return _sanitizeQuestions(base);
    }
  }

  static List<PlacementQuestion> questionsForLanguage(String languageCode) {
    final code = languageCode.toLowerCase();
    final List<PlacementQuestion> qs;

    if (code.contains('yoruba')) {
      qs = _yorubaQuestions;
    } else if (code.contains('swahili')) {
      qs = _swahiliQuestions;
    } else if (code.contains('hausa')) {
      qs = _hausaQuestions;
    } else if (code.contains('igbo')) {
      qs = _igboQuestions;
    } else if (code.contains('zulu')) {
      qs = _zuluQuestions;
    } else if (code.contains('xhosa')) {
      qs = _xhosaQuestions;
    } else if (code.contains('amharic') || code == 'am') {
      qs = _amharicQuestions;
    } else if (code.contains('twi')) {
      qs = _twiQuestions;
    } else if (code.contains('afrikaans')) {
      qs = _afrikaansQuestions;
    } else if (code.contains('pidgin')) {
      qs = _pidginQuestions;
    } else if (code.contains('wolof')) {
      qs = _wolofQuestions;
    } else if (code.contains('somali')) {
      qs = _somaliQuestions;
    } else {
      // Fallback: use Swahili set as a reasonable default
      qs = _swahiliQuestions;
    }

    return _sanitizeQuestions(qs);
  }

  /// Score a placement from calibrated items only.
  ///
  /// The static question banks have no calibrated parameters, so [evaluate]
  /// asks the engine to ignore them and returns unsure.
  static PlacementResult evaluate({
    required String languageCode,
    required List<PlacementQuestion> questions,
    required List<int?> selectedIndices,
  }) {
    var correct = 0;
    for (var i = 0; i < questions.length; i++) {
      final sel = (i < selectedIndices.length) ? selectedIndices[i] : null;
      if (sel != null && sel == questions[i].correctIndex) {
        correct++;
      }
    }
    final placement = const CatEngine().run(
      bank: [
        for (final question in questions)
          CatItem(id: question.id, a: 1, b: 0, calibrated: false),
      ],
      respond: (_) => throw StateError('uncalibrated placement items are not scored'),
    );
    return PlacementResult(
      languageCode: languageCode,
      level: placement.label,
      score: 0,
      totalQuestions: questions.length,
      correct: correct,
      provisional: placement.provisional,
      ability: placement.ability,
      intervalLow: placement.intervalLow,
      intervalHigh: placement.intervalHigh,
    );
  }

  /// Run placement on items that already carry calibrated 2PL parameters.
  static CatPlacement place({
    required List<CatItem> items,
    required bool Function(CatItem item) respond,
  }) {
    return const CatEngine().run(bank: items, respond: respond);
  }

  // --- Question banks (trimmed but meaningful, easy to extend) ---

  static final List<PlacementQuestion> _yorubaQuestions = [
    const PlacementQuestion(
      id: 'yo_a1_greeting',
      languageCode: 'yoruba',
      level: 'A1',
      skill: 'vocab',
      prompt: 'What does this Yoruba greeting mean: “Báwo ni?”',
      options: [
        'How are you?',
        'Where are you going?',
        'What is your name?',
        'Good morning',
      ],
      correctIndex: 0,
    ),
    const PlacementQuestion(
      id: 'yo_a1_thanks',
      languageCode: 'yoruba',
      level: 'A1',
      skill: 'vocab',
      prompt: 'How do you say “Thank you” in Yoruba?',
      options: [
        'Ṣé dáadáa ni?',
        'Ẹ kú ìròlé',
        'Ẹ ṣé',
        'Má bínú',
      ],
      correctIndex: 2,
    ),
    const PlacementQuestion(
      id: 'yo_a1_good_morning',
      languageCode: 'yoruba',
      level: 'A1',
      skill: 'vocab',
      prompt: 'Which Yoruba phrase is closest to “Good morning”?',
      options: [
        'Ẹ káàrọ̀',
        'Ẹ kú alẹ́',
        'Báwo ni?',
        'Ẹ ṣé',
      ],
      correctIndex: 0,
    ),
    const PlacementQuestion(
      id: 'yo_a1_please',
      languageCode: 'yoruba',
      level: 'A1',
      skill: 'vocab',
      prompt: 'How do you say “Please” in Yoruba?',
      options: [
        'Jọ̀ọ́',
        'Ẹ ṣé',
        'Dáradára',
        'Kí ni?',
      ],
      correctIndex: 0,
    ),
    const PlacementQuestion(
      id: 'yo_a2_tone',
      languageCode: 'yoruba',
      level: 'A2',
      skill: 'listening',
      prompt: 'Which pair best shows how tone changes meaning in Yoruba?',
      options: [
        '“ilé” (house) vs “ilé” (house)',
        '“bá” (to meet) vs “bà” (to spoil)',
        '“ọmọ” vs “ọmọ” (same meaning)',
        '“ẹ̀kọ́” vs “ẹ̀kọ́” (same meaning)',
      ],
      correctIndex: 1,
    ),
    const PlacementQuestion(
      id: 'yo_a2_negation',
      languageCode: 'yoruba',
      level: 'A2',
      skill: 'grammar',
      prompt: 'In Yoruba, which particle is commonly used to negate a verb (e.g., “I did not go”)?',
      options: [
        'Kò',
        'Ní',
        'Ṣé',
        'Tí',
      ],
      correctIndex: 0,
    ),
    const PlacementQuestion(
      id: 'yo_a2_i_am',
      languageCode: 'yoruba',
      level: 'A2',
      skill: 'grammar',
      prompt: 'Choose the best Yoruba equivalent of “I am a student.”',
      options: [
        'Mo jẹ́ akẹ́kọ̀ọ́.',
        'Ṣé o jẹ́ akẹ́kọ̀ọ́?',
        'Ẹ káàrọ̀, akẹ́kọ̀ọ́.',
        'Kò jẹ́ akẹ́kọ̀ọ́.',
      ],
      correctIndex: 0,
    ),
    const PlacementQuestion(
      id: 'yo_b1_question_word',
      languageCode: 'yoruba',
      level: 'B1',
      skill: 'vocab',
      prompt: 'Which Yoruba word is commonly used for “where”?',
      options: [
        'Níbo',
        'Kí ni',
        'Báwo',
        'Tálọ́',
      ],
      correctIndex: 0,
    ),
    const PlacementQuestion(
      id: 'yo_b1_time_phrase',
      languageCode: 'yoruba',
      level: 'B1',
      skill: 'reading',
      prompt: 'Which sentence best matches “I will come tomorrow”?',
      options: [
        'Màá wá lọ́la.',
        'Mo wá lónìí.',
        'Mo ti wá.',
        'Kò sí lọ́la.',
      ],
      correctIndex: 0,
    ),
  ];

  static final List<PlacementQuestion> _swahiliQuestions = [
    const PlacementQuestion(
      id: 'sw_a1_greeting',
      languageCode: 'swahili',
      level: 'A1',
      skill: 'vocab',
      prompt: 'What does the Swahili phrase “Habari gani?” mean?',
      options: [
        'What is your name?',
        'How are you? / What\'s the news?',
        'Where are you from?',
        'Good night',
      ],
      correctIndex: 1,
    ),
    const PlacementQuestion(
      id: 'sw_a1_reply',
      languageCode: 'swahili',
      level: 'A1',
      skill: 'vocab',
      prompt: 'Which is a natural reply to “Asante”?',
      options: [
        'Karibu',
        'Samahani',
        'Ndiyo',
        'Hapana',
      ],
      correctIndex: 0,
    ),
    const PlacementQuestion(
      id: 'sw_a2_verb',
      languageCode: 'swahili',
      level: 'A2',
      skill: 'grammar',
      prompt: 'Complete: “Nina ___ Kiswahili kidogo.”',
      options: [
        'sema',
        'ongea',
        'jua',
        'zungumza',
      ],
      correctIndex: 2, // "najua Kiswahili kidogo" pattern
    ),
  ];

  static final List<PlacementQuestion> _hausaQuestions = [
    const PlacementQuestion(
      id: 'ha_a1_greeting',
      languageCode: 'hausa',
      level: 'A1',
      skill: 'vocab',
      prompt: 'What does “Sannu” mean in Hausa?',
      options: [
        'Goodbye',
        'Welcome',
        'Hello',
        'Thank you',
      ],
      correctIndex: 2,
    ),
    const PlacementQuestion(
      id: 'ha_a1_thanks',
      languageCode: 'hausa',
      level: 'A1',
      skill: 'vocab',
      prompt: 'How do you say “Thank you very much” in Hausa?',
      options: [
        'Na gode sosai',
        'Ina wuni',
        'Sai anjima',
        'Lafiya lau',
      ],
      correctIndex: 0,
    ),
  ];

  static final List<PlacementQuestion> _igboQuestions = [
    const PlacementQuestion(
      id: 'ig_a1_greeting',
      languageCode: 'igbo',
      level: 'A1',
      skill: 'vocab',
      prompt: 'What does “Kedu?” mean in Igbo?',
      options: [
        'How are you?',
        'What is your name?',
        'Where are you going?',
        'Good afternoon',
      ],
      correctIndex: 0,
    ),
    const PlacementQuestion(
      id: 'ig_a1_thanks',
      languageCode: 'igbo',
      level: 'A1',
      skill: 'vocab',
      prompt: 'How do you say “Thank you” in Igbo?',
      options: [
        'Nnoo',
        'Imela',
        'Biko',
        'Kachifo',
      ],
      correctIndex: 1,
    ),
  ];

  static final List<PlacementQuestion> _zuluQuestions = [
    const PlacementQuestion(
      id: 'zu_a1_greeting',
      languageCode: 'zulu',
      level: 'A1',
      skill: 'vocab',
      prompt: 'What does “Sawubona” mean in isiZulu?',
      options: [
        'Goodbye',
        'Hello',
        'Thank you',
        'Please',
      ],
      correctIndex: 1,
    ),
    const PlacementQuestion(
      id: 'zu_a1_thanks',
      languageCode: 'zulu',
      level: 'A1',
      skill: 'vocab',
      prompt: 'How do you say “Thank you” in isiZulu?',
      options: [
        'Ngiyabonga',
        'Ngicela',
        'Sawubona',
        'Hamba kahle',
      ],
      correctIndex: 0,
    ),
    const PlacementQuestion(
      id: 'zu_a1_please',
      languageCode: 'zulu',
      level: 'A1',
      skill: 'vocab',
      prompt: 'Which isiZulu word is commonly used for “please”?',
      options: [
        'Ngicela',
        'Ngiyabonga',
        'Yebo',
        'Cha',
      ],
      correctIndex: 0,
    ),
    const PlacementQuestion(
      id: 'zu_a2_yesno',
      languageCode: 'zulu',
      level: 'A2',
      skill: 'vocab',
      prompt: 'Choose the correct pair for “yes” and “no” in isiZulu.',
      options: [
        'Yebo / Cha',
        'Cha / Yebo',
        'Sawubona / Hamba kahle',
        'Ngiyabonga / Ngicela',
      ],
      correctIndex: 0,
    ),
  ];

  static final List<PlacementQuestion> _afrikaansQuestions = [
    const PlacementQuestion(
      id: 'af_a1_greeting',
      languageCode: 'afrikaans',
      level: 'A1',
      skill: 'vocab',
      prompt: 'What does “Goeie more” mean in Afrikaans?',
      options: [
        'Good morning',
        'Good evening',
        'Thank you',
        'How are you?',
      ],
      correctIndex: 0,
    ),
    const PlacementQuestion(
      id: 'af_a1_thanks',
      languageCode: 'afrikaans',
      level: 'A1',
      skill: 'vocab',
      prompt: 'How do you say “Thank you” in Afrikaans?',
      options: [
        'Dankie',
        'Asseblief',
        'Hallo',
        'Totsiens',
      ],
      correctIndex: 0,
    ),
    const PlacementQuestion(
      id: 'af_a1_please',
      languageCode: 'afrikaans',
      level: 'A1',
      skill: 'vocab',
      prompt: 'What does “Asseblief” mean?',
      options: [
        'Please',
        'Sorry',
        'Welcome',
        'Good night',
      ],
      correctIndex: 0,
    ),
    const PlacementQuestion(
      id: 'af_a2_order',
      languageCode: 'afrikaans',
      level: 'A2',
      skill: 'grammar',
      prompt: 'Which sentence is a natural Afrikaans word order for “I like coffee”?',
      options: [
        'Ek hou van koffie.',
        'Ek koffie hou van.',
        'Hou ek van koffie.',
        'Van koffie ek hou.',
      ],
      correctIndex: 0,
    ),
  ];

  static final List<PlacementQuestion> _pidginQuestions = [
    const PlacementQuestion(
      id: 'pcm_a1_greeting',
      languageCode: 'pidgin',
      level: 'A1',
      skill: 'vocab',
      prompt: 'What does “How far?” mean in Nigerian Pidgin?',
      options: [
        'How tall are you?',
        'How are you / what\'s up?',
        'How far is the place?',
        'Where are you?',
      ],
      correctIndex: 1,
    ),
    const PlacementQuestion(
      id: 'pcm_a1_thanks',
      languageCode: 'pidgin',
      level: 'A1',
      skill: 'vocab',
      prompt: 'Which phrase is closest to “Thank you” in Nigerian Pidgin?',
      options: [
        'I dey thank you',
        'Wetin dey happen?',
        'Abeg',
        'You welcome',
      ],
      correctIndex: 0,
    ),
    const PlacementQuestion(
      id: 'pcm_a1_please',
      languageCode: 'pidgin',
      level: 'A1',
      skill: 'vocab',
      prompt: 'What does “Abeg” commonly mean in Nigerian Pidgin?',
      options: [
        'Please',
        'Goodbye',
        'Morning',
        'Food',
      ],
      correctIndex: 0,
    ),
    const PlacementQuestion(
      id: 'pcm_a2_meaning',
      languageCode: 'pidgin',
      level: 'A2',
      skill: 'reading',
      prompt: 'If someone says “I no fit come today”, what do they mean?',
      options: [
        'I can’t come today.',
        'I will come today.',
        'I came today.',
        'I don’t know today.',
      ],
      correctIndex: 0,
    ),
  ];

  // Additional supported languages (to avoid falling back to Swahili for users).
  static final List<PlacementQuestion> _xhosaQuestions = [
    const PlacementQuestion(
      id: 'xh_a1_greeting',
      languageCode: 'xhosa',
      level: 'A1',
      skill: 'vocab',
      prompt: 'What does “Molo” mean in isiXhosa?',
      options: ['Hello', 'Goodbye', 'Thank you', 'Please'],
      correctIndex: 0,
    ),
    const PlacementQuestion(
      id: 'xh_a1_thanks',
      languageCode: 'xhosa',
      level: 'A1',
      skill: 'vocab',
      prompt: 'How do you say “Thank you” in isiXhosa?',
      options: ['Enkosi', 'Ewe', 'Hayi', 'Molo'],
      correctIndex: 0,
    ),
    const PlacementQuestion(
      id: 'xh_a1_yes',
      languageCode: 'xhosa',
      level: 'A1',
      skill: 'vocab',
      prompt: 'Which word means “yes” in isiXhosa?',
      options: ['Ewe', 'Hayi', 'Enkosi', 'Ndicela'],
      correctIndex: 0,
    ),
    const PlacementQuestion(
      id: 'xh_a2_no',
      languageCode: 'xhosa',
      level: 'A2',
      skill: 'vocab',
      prompt: 'Which word means “no” in isiXhosa?',
      options: ['Hayi', 'Ewe', 'Enkosi', 'Molo'],
      correctIndex: 0,
    ),
  ];

  static final List<PlacementQuestion> _amharicQuestions = [
    const PlacementQuestion(
      id: 'am_a1_greeting',
      languageCode: 'amharic',
      level: 'A1',
      skill: 'vocab',
      prompt: 'Which Amharic greeting means “hello”?',
      options: ['ሰላም (Selam)', 'አመሰግናለሁ (Amesegenallo)', 'እሺ (Ishi)', 'ቻው (Chao)'],
      correctIndex: 0,
    ),
    const PlacementQuestion(
      id: 'am_a1_thanks',
      languageCode: 'amharic',
      level: 'A1',
      skill: 'vocab',
      prompt: 'Which Amharic phrase means “thank you”?',
      options: ['አመሰግናለሁ (Amesegenallo)', 'ሰላም (Selam)', 'እሺ (Ishi)', 'በጣም (Betam)'],
      correctIndex: 0,
    ),
    const PlacementQuestion(
      id: 'am_a1_yes',
      languageCode: 'amharic',
      level: 'A1',
      skill: 'vocab',
      prompt: 'Which word is commonly used for “okay/yes” in Amharic?',
      options: ['እሺ (Ishi)', 'ሰላም (Selam)', 'አመሰግናለሁ (Amesegenallo)', 'አይ (Ay)'],
      correctIndex: 0,
    ),
    const PlacementQuestion(
      id: 'am_a2_no',
      languageCode: 'amharic',
      level: 'A2',
      skill: 'vocab',
      prompt: 'Which word means “no” in Amharic?',
      options: ['አይ (Ay)', 'እሺ (Ishi)', 'ሰላም (Selam)', 'እንኳን (Enkwan)'],
      correctIndex: 0,
    ),
  ];

  static final List<PlacementQuestion> _twiQuestions = [
    const PlacementQuestion(
      id: 'tw_a1_greeting',
      languageCode: 'twi',
      level: 'A1',
      skill: 'vocab',
      prompt: 'What does the Twi greeting “Ɛte sɛn?” mean?',
      options: ['How are you?', 'Good morning', 'Thank you', 'Goodbye'],
      correctIndex: 0,
    ),
    const PlacementQuestion(
      id: 'tw_a1_thanks',
      languageCode: 'twi',
      level: 'A1',
      skill: 'vocab',
      prompt: 'Which Twi phrase means “thank you”?',
      options: ['Medaase', 'Aane', 'Dabi', 'Maakye'],
      correctIndex: 0,
    ),
    const PlacementQuestion(
      id: 'tw_a1_yesno',
      languageCode: 'twi',
      level: 'A1',
      skill: 'vocab',
      prompt: 'Choose the correct pair for “yes” and “no” in Twi.',
      options: ['Aane / Dabi', 'Dabi / Aane', 'Medaase / Maakye', 'Maakye / Medaase'],
      correctIndex: 0,
    ),
    const PlacementQuestion(
      id: 'tw_a2_goodmorning',
      languageCode: 'twi',
      level: 'A2',
      skill: 'vocab',
      prompt: 'What does “Maakye” mean?',
      options: ['Good morning', 'Good night', 'Please', 'Welcome'],
      correctIndex: 0,
    ),
  ];

  static final List<PlacementQuestion> _wolofQuestions = [
    const PlacementQuestion(
      id: 'wo_a1_greeting',
      languageCode: 'wolof',
      level: 'A1',
      skill: 'vocab',
      prompt: 'Which Wolof greeting is commonly used for “hello”?',
      options: ['Salaam aleekum', 'Jërëjëf', 'Ba beneen yoon', 'Waaw'],
      correctIndex: 0,
    ),
    const PlacementQuestion(
      id: 'wo_a1_thanks',
      languageCode: 'wolof',
      level: 'A1',
      skill: 'vocab',
      prompt: 'Which Wolof word means “thank you”?',
      options: ['Jërëjëf', 'Waaw', 'Déedéet', 'Salaam'],
      correctIndex: 0,
    ),
    const PlacementQuestion(
      id: 'wo_a1_yesno',
      languageCode: 'wolof',
      level: 'A1',
      skill: 'vocab',
      prompt: 'Which word means “yes” in Wolof?',
      options: ['Waaw', 'Déedéet', 'Jërëjëf', 'Ba beneen yoon'],
      correctIndex: 0,
    ),
    const PlacementQuestion(
      id: 'wo_a2_no',
      languageCode: 'wolof',
      level: 'A2',
      skill: 'vocab',
      prompt: 'Which word means “no” in Wolof?',
      options: ['Déedéet', 'Waaw', 'Jërëjëf', 'Salaam'],
      correctIndex: 0,
    ),
  ];

  static final List<PlacementQuestion> _somaliQuestions = [
    const PlacementQuestion(
      id: 'so_a1_greeting',
      languageCode: 'somali',
      level: 'A1',
      skill: 'vocab',
      prompt: 'What does “Salaan” mean in Somali?',
      options: ['Hello', 'Goodbye', 'Thank you', 'Please'],
      correctIndex: 0,
    ),
    const PlacementQuestion(
      id: 'so_a1_thanks',
      languageCode: 'somali',
      level: 'A1',
      skill: 'vocab',
      prompt: 'How do you say “thank you” in Somali?',
      options: ['Mahadsanid', 'Salaan', 'Haye', 'Maya'],
      correctIndex: 0,
    ),
    const PlacementQuestion(
      id: 'so_a1_yesno',
      languageCode: 'somali',
      level: 'A1',
      skill: 'vocab',
      prompt: 'Which word means “yes/okay” in Somali?',
      options: ['Haye', 'Maya', 'Mahadsanid', 'Salaan'],
      correctIndex: 0,
    ),
    const PlacementQuestion(
      id: 'so_a2_no',
      languageCode: 'somali',
      level: 'A2',
      skill: 'vocab',
      prompt: 'Which word means “no” in Somali?',
      options: ['Maya', 'Haye', 'Salaan', 'Mahadsanid'],
      correctIndex: 0,
    ),
  ];
}


