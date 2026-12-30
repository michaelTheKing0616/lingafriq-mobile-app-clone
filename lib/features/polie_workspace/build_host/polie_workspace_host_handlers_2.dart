import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lingafriq/features/polie_workspace/polie_workspace_models.dart';
import 'package:lingafriq/services/ai/polie_voice_input_service.dart';
import 'package:lingafriq/services/voice/voice_api_service.dart';
import 'package:lingafriq/utils/supported_languages.dart';
import 'package:lingafriq/services/polie_tutor_saved_cards_service.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/screens/ai_chat/polie_workspace_shared.dart';


import 'package:lingafriq/features/polie_workspace/build_host/polie_workspace_host_state.dart';
import 'package:lingafriq/features/polie_workspace/build_host/polie_workspace_host_handlers_1.dart';
import 'package:lingafriq/features/polie_workspace/polie_tutor_difficulty.dart';

mixin PolieWorkspaceHostHandlers2 on PolieWorkspaceHostState, PolieWorkspaceHostHandlers1 {
Future<void> loadTutorLesson() async {
  if (tutorAutoLoadInFlight.value) return;
  if (context.mounted) tutorAutoLoadInFlight.value = true;
  if (context.mounted) isBusy.value = true;
  if (context.mounted) tutorFeedback.value = null;
  if (context.mounted) tutorFlipped.value = false;
  try {
    final selectedDifficulty = storedPolieTutorDifficulty(tutorDifficulty.value);
    final difficultyGuide = switch (selectedDifficulty) {
      'beginner' =>
        'Focus on simple vocabulary, basic greetings, common phrases. Include heavy transliteration. Keep explanations simple and encouraging.',
      'intermediate' =>
        'Focus on grammar concepts, sentence construction, cultural context. Include moderate transliteration. Introduce idiomatic usage.',
      'advanced' =>
        'Focus on idiomatic expressions, literary devices, nuanced usage, proverbs. Minimal transliteration. Challenge the learner.',
      _ => '',
    };
    final seenConceptList = tutorSeenConcepts.value.take(20).join(', ');
    final noveltyConstraint = seenConceptList.isEmpty
        ? ''
        : 'Do NOT repeat previously used concepts: $seenConceptList';
    final nonce = DateTime.now().microsecondsSinceEpoch;
    final json = await askForJson('''
Return STRICT JSON only.
{
 "concept":"title of the lesson concept",
 "explanation":"2-3 warm, clear sentences explaining the concept",
 "example":{"target_lang":"example phrase in $targetLanguage","transliteration":"phonetic guide","english":"English translation"},
 "memory_tip":"a memorable tip to remember this concept",
 "watch_out":"common mistake or tricky aspect, or null",
 "practice_question":"an instructive question for the learner to practice this concept",
 "practice_hint":"a subtle hint to help answer the practice question"
}

Generate a tutor card for $targetLanguage${polieTutorDifficultyLevelPhrase(selectedDifficulty)}.
$difficultyGuide
$noveltyConstraint
Use a fresh concept each time. Nonce: $nonce
Make the card intelligent, informative, and culturally rich.
''');
    if (json != null) {
      final parsed = TutorLessonPayload.fromJson(json, modeResponse.value);
      final hasCoreFields =
          parsed.concept.trim().isNotEmpty &&
          parsed.explanation.trim().isNotEmpty;
      if (hasCoreFields) {
        final conceptKey = parsed.concept.trim().toLowerCase();
        if (tutorSeenConcepts.value.contains(conceptKey)) {
          final retryJson = await askForJson('''
Return STRICT JSON only with all fields populated.
{
 "concept":"title of the lesson concept",
 "explanation":"2-3 warm, clear sentences explaining the concept",
 "example":{"target_lang":"example phrase in $targetLanguage","transliteration":"phonetic guide","english":"English translation"},
 "memory_tip":"a memorable tip to remember this concept",
 "watch_out":"common mistake or tricky aspect, or null",
 "practice_question":"an instructive question for the learner to practice this concept",
 "practice_hint":"a subtle hint to help answer the practice question"
}
Generate a COMPLETE and DIFFERENT tutor card concept for $targetLanguage${polieTutorDifficultyLevelPhrase(selectedDifficulty)}.
Do not use this concept again: ${parsed.concept}
Do not use any of these prior concepts: ${tutorSeenConcepts.value.take(20).join(', ')}
Nonce: ${DateTime.now().microsecondsSinceEpoch}
''');
          if (retryJson != null) {
            final retryParsed = TutorLessonPayload.fromJson(
              retryJson,
              modeResponse.value,
            );
            if (context.mounted) tutorSeenConcepts.value = {
              ...tutorSeenConcepts.value,
              retryParsed.concept.trim().toLowerCase(),
            };
            await PolieTutorSavedCardsService.addSeenConceptKey(
              targetLanguage: targetLanguage,
              difficulty: selectedDifficulty,
              conceptKey: retryParsed.concept.trim().toLowerCase(),
            );
            if (context.mounted) tutorLesson.value = retryParsed;
            await refreshTutorSavedCards();
          } else {
            if (context.mounted) tutorLesson.value = parsed;
            await refreshTutorSavedCards();
          }
          return;
        }
        if (context.mounted) tutorSeenConcepts.value = {...tutorSeenConcepts.value, conceptKey};
        await PolieTutorSavedCardsService.addSeenConceptKey(
          targetLanguage: targetLanguage,
          difficulty: selectedDifficulty,
          conceptKey: conceptKey,
        );
        if (context.mounted) tutorLesson.value = parsed;
        await refreshTutorSavedCards();
      } else {
        // Retry once with stricter completeness constraints.
        final retryJson = await askForJson('''
Return STRICT JSON only with all fields populated.
{
 "concept":"title of the lesson concept",
 "explanation":"2-3 warm, clear sentences explaining the concept",
 "example":{"target_lang":"example phrase in $targetLanguage","transliteration":"phonetic guide","english":"English translation"},
 "memory_tip":"a memorable tip to remember this concept",
 "watch_out":"common mistake or tricky aspect, or null",
 "practice_question":"an instructive question for the learner to practice this concept",
 "practice_hint":"a subtle hint to help answer the practice question"
}
Do not leave concept or explanation empty.
Generate a complete tutor card for $targetLanguage${polieTutorDifficultyLevelPhrase(selectedDifficulty)}.
''');
        if (retryJson != null) {
          if (context.mounted) tutorLesson.value = TutorLessonPayload.fromJson(
            retryJson,
            modeResponse.value,
          );
          final ck = tutorLesson.value!.concept.trim().toLowerCase();
          if (ck.isNotEmpty) {
            if (context.mounted) tutorSeenConcepts.value = {...tutorSeenConcepts.value, ck};
            await PolieTutorSavedCardsService.addSeenConceptKey(
              targetLanguage: targetLanguage,
              difficulty: selectedDifficulty,
              conceptKey: ck,
            );
          }
          await refreshTutorSavedCards();
        }
      }
    }
  } catch (e) {
    if (context.mounted) modeError.value =
        'Failed to load tutor card: ${e.toString().length > 80 ? e.toString().substring(0, 80) : e}';
  } finally {
    // The screen may close while the tutor card is still loading.
    if (context.mounted) {
      if (context.mounted) isBusy.value = false;
      if (context.mounted) tutorAutoLoadInFlight.value = false;
    }
  }
}


Future<void> saveCurrentTutorCard() async {
  final lesson = tutorLesson.value;
  if (lesson == null) return;
  final conceptKey = lesson.concept.trim().toLowerCase();
  if (conceptKey.isEmpty) return;
  await PolieTutorSavedCardsService.saveCard(
    PolieTutorSavedCard(
      targetLanguage: targetLanguage,
      difficulty: storedPolieTutorDifficulty(tutorDifficulty.value),
      conceptKey: conceptKey,
      concept: lesson.concept,
      explanation: lesson.explanation,
      exampleTarget: lesson.example.targetLang,
      exampleTransliteration: lesson.example.transliteration,
      exampleEnglish: lesson.example.english,
      memoryTip: lesson.memoryTip,
      watchOut: lesson.watchOut,
      practiceQuestion: lesson.practiceQuestion,
      practiceHint: lesson.practiceHint,
      savedAt: DateTime.now(),
    ),
  );
  await refreshTutorSavedCards();
}


Future<void> openTutorSavedCards() async {
  final l10n = AppLocalizations.of(context)!;
  await refreshTutorSavedCards();
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) => StatefulBuilder(
      builder: (sheetContext, setSheetState) {
        final items = tutorSavedCards.value;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Text(
                      l10n.polieTutorSavedCards,
                      style: Theme.of(sheetContext).textTheme.titleLarge,
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => Navigator.of(sheetContext).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (items.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      l10n.polieTutorNoSavedCardsYet,
                      style: Theme.of(sheetContext).textTheme.bodyMedium,
                    ),
                  )
                else
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: items.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (_, index) {
                        final c = items[index];
                        return ListTile(
                          title: Text(c.concept),
                          subtitle: Text(
                            c.exampleTarget,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          onTap: () {
                            tutorLesson.value = TutorLessonPayload(
                              concept: c.concept,
                              explanation: c.explanation,
                              example: TutorExample(
                                targetLang: c.exampleTarget,
                                transliteration: c.exampleTransliteration,
                                english: c.exampleEnglish,
                              ),
                              memoryTip: c.memoryTip,
                              watchOut: c.watchOut,
                              practiceQuestion: c.practiceQuestion,
                              practiceHint: c.practiceHint,
                            );
                            tutorFeedback.value = null;
                            tutorFlipped.value = false;
                            Navigator.of(sheetContext).pop();
                            refreshTutorSavedCards();
                          },
                          trailing: TextButton(
                            onPressed: () async {
                              await PolieTutorSavedCardsService.removeCard(
                                c.conceptKey,
                              );
                              await refreshTutorSavedCards();
                              setSheetState(() {});
                            },
                            child: Text(l10n.polieTutorRemoveSavedCard),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    ),
  );
}


Future<void> checkTutorAnswer() async {
  final answer = tutorInput.text.trim();
  if (answer.isEmpty || tutorLesson.value == null) return;
  isBusy.value = true;
  try {
    final questionCtx = tutorLesson.value!.practiceQuestion != null
        ? 'Practice question: ${tutorLesson.value!.practiceQuestion}'
        : 'Expected style example: ${tutorLesson.value!.example.targetLang}';
    final json = await askForJson('''
Return STRICT JSON only.
{
 "verdict":"correct|close|incorrect",
 "score":0,
 "encouragement":"...",
 "correction":"...",
 "why":"...",
 "native_speaker_note":"...|null",
 "next_step":"one concrete next exercise the learner should do now",
 "drill":"short micro-drill question to practice immediately"
}

Language: $targetLanguage
Concept: ${tutorLesson.value!.concept}
$questionCtx
User answer: "$answer"
Evaluate pedagogically:
- Give complete correction, not partial
- Explain why in plain learner-friendly language
- Give one next action and one micro drill
''');
    if (json != null) {
      tutorFeedback.value = TutorFeedbackPayload.fromJson(
        json,
        modeResponse.value,
      );
      final PolieTutorTurnDraft draft = polieTutorTurnDraft(
        userInput: answer,
        response: <String>[
          tutorFeedback.value!.why,
          tutorFeedback.value!.correction,
        ].join(' '),
        hasBackendEvaluator: const bool.fromEnvironment(
          'ENABLE_BACKEND_TUTOR_EVALUATOR',
        ),
        names: polieTutorTopicNames(l10nOf(context)),
      );
      harvest.tutorTurns.add(draft);
      final storedCefrLevel =
          (await tutorProgress.readStoredProgress(targetLanguage))
              ?.currentCefrLevel;
      await tutorProgress.recordSession(
        polieBuildTutorSessionResult(
          language: targetLanguage,
          answer: answer,
          verdict: tutorFeedback.value!,
          concept: tutorLesson.value!.concept,
          cefrLevel: storedCefrLevel,
          extraTopics: draft.topics,
          extraGrammar: draft.grammar,
          vocabularyOverride: draft.vocabulary,
          extraMetadata: Map<String, dynamic>.from(draft.metadata),
        ),
      );
    }
  } catch (e) {
    modeError.value =
        'Failed to check answer: ${e.toString().length > 80 ? e.toString().substring(0, 80) : e}';
  } finally {
    isBusy.value = false;
  }
}


Future<void> sendRoleplayTurn() async {
  final input = roleplayInput.text.trim();
  if (input.isEmpty) return;
  roleplayMessages.value = [
    ...roleplayMessages.value,
    RoleplayTurn.user(input),
  ];
  roleplayInput.clear();
  isBusy.value = true;
  try {
    final json = await askForJson('''
Return STRICT JSON only. Do NOT include any text outside the JSON object.
{
 "character_response":{
  "target_lang":"a reply in $targetLanguage",
  "transliteration":"phonetic guide",
  "english":"English translation",
  "emotion":"curious|warm|impatient|amused|surprised|neutral",
  "action":"optional physical action or null"
 },
 "coaching":{
  "user_accuracy":null,
  "feedback_type":"praise|suggestion|correction|encouragement",
  "feedback":"1-2 sentences of feedback",
  "better_phrasing":"improved version or null"
 }
}

Roleplay scene: ${roleplayScene.value}
Difficulty: ${roleplayDifficulty.value}
Target language: $targetLanguage
User line: "$input"
Stay in character. Respond naturally for the scene.
''');
    if (json != null) {
      final RoleplayPayload payload = RoleplayPayload.fromJson(
        json,
        modeResponse.value,
      );
      roleplayMessages.value = [
        ...roleplayMessages.value,
        RoleplayTurn.ai(payload),
      ];
      harvest.roleplayNotes.add(
        polieRoleplayTurnNote(input, payload.characterResponse.targetLang),
      );
    } else {
      roleplayMessages.value = [
        ...roleplayMessages.value,
        RoleplayTurn.ai(
          const RoleplayPayload(
            characterResponse: RoleplayCharacterResponse(
              targetLang: '...',
              transliteration: '-',
              english: 'LingAI could not understand that reply. Please try again.',
              emotion: 'neutral',
              action: null,
            ),
            coaching: RoleplayCoaching(
              userAccuracy: 0,
              feedbackType: 'encouragement',
              feedback:
                  'There was a parsing error. Please try your line again.',
              betterPhrasing: null,
            ),
          ),
        ),
      ];
    }
  } catch (e) {
    modeError.value =
        'Roleplay error: ${e.toString().length > 80 ? e.toString().substring(0, 80) : e}';
  } finally {
    isBusy.value = false;
  }
}


Future<void> toggleConversationVoiceInput() async {
  if (voiceListening.value) {
    await stopConversationHoldToTalk();
    return;
  }
  await startConversationHoldToTalk();
}

Future<void> startConversationHoldToTalk() async {
  voiceErrorMessage.value = null;
  if (voiceListening.value) return;
  try {
    late StreamSubscription<PolieVoiceTranscript> sub;
    sub = voiceService.transcripts.listen(
      (t) {
        conversationInput.text = t.text;
        conversationInput.selection = TextSelection.fromPosition(
          TextPosition(offset: conversationInput.text.length),
        );
      },
      onError: (e) {
        voiceErrorMessage.value = e.toString();
        sub.cancel();
      },
      onDone: () {
        sub.cancel();
      },
    );
    voiceListening.value = true;
    await voiceService.startHold(language: targetLanguage);
  } catch (e) {
    voiceErrorMessage.value = e.toString();
    voiceListening.value = false;
  }
}

Future<void> stopConversationHoldToTalk() async {
  if (!voiceListening.value) return;
  voiceListening.value = false;
  try {
    final bytes = await voiceService.stopHold();
    conversationInput.clear();
    final Map<String, dynamic>? payload = await ref
        .read(voiceApiServiceProvider)
        .transcribeAudioBytes(
          audioBytes: bytes,
          language: SupportedLanguages.getLanguageCode(targetLanguage),
        );
    final String transcript = polieTranscriptFromGatewayPayload(payload);
    if (transcript.isEmpty) {
      voiceErrorMessage.value =
          'The speech gateway did not return a transcript. Hold to talk again.';
      modeError.value = voiceErrorMessage.value;
      return;
    }
    pendingVoiceConversationText.value = transcript;
  } catch (e) {
    voiceErrorMessage.value =
        'Hold to talk failed: ${e.toString().length > 80 ? e.toString().substring(0, 80) : e}';
    modeError.value = voiceErrorMessage.value;
  }
}

}
