import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/l10n/generated/app_localizations_en.dart';

const _enArb = 'lib/l10n/app_en.arb';

const _retryBodyValues = <String, String>{
  'errorOccurred': 'Something went wrong on our side. The app lost the last step. Retry or restart the lesson.',
  'gamesGreetingGauntletError': 'We could not load greeting scenarios for this language yet. Retry when you are online.',
  'gamekitFeedbackError': 'We could not score that turn. Retry.',
  'pron_unavailable': 'We could not score your speech. The scorer is temporarily unavailable. Retry in a moment; no score is shown.',
  'avatarEditorLoadError': 'We could not load avatar styles. Retry shortly.',
  'pgErrorBody': 'Your progress is safe on this device. Retry in a moment.',
  'lsErrorBody': 'Your progress is safe. Retry in a moment.',
  'lbErrorBody': 'Your XP is safe. Retry in a moment.',
  'gcReportFailed': 'Couldn’t send the report. Retry.',
  'gcBlockFailed': 'Couldn’t block. Retry.',
  'rbSendFailed': 'Could not send that. Retry.',
  'rbBlockFailed': 'Could not block this person. Retry.',
  'gcErrorServerBody': 'Something went wrong on our side. Nothing you wrote was lost. Retry in a moment.',
  'gdmError': 'We could not load messages. Retry.',
  'gdmActionFailed': 'That did not work. Retry.',
  'gccError': 'Could not join right now. Retry.',
  'gtpError': 'We could not load requests. Retry.',
  'onboardingWeCouldNotSaveThatYear': 'We could not save that year. Retry.',
  'hubTodayErrorNext': 'Retry.',
  'hubLearnErrorNext': 'Retry.',
  'hubHSpeakErrorNext': 'Retry.',
  'hubHPlayErrorNext': 'Retry.',
  'hubHPlayEmptyNext': 'Retry.',
  'hubHVillageErrorNext': 'Retry.',
  'hubHVillageEmptyNext': 'Retry.',
  'hubHMeErrorNext': 'Retry.',
  'practiceGameSaveFailedNext': 'Retry. This round is not marked saved.',
  'revRvMeHandleErrorNext': 'Retry.',
  'revRvMeHandleCheckNext': 'Retry. Nothing was saved.',
  'revRvMeHandleSaveNext': 'Retry. Nothing was saved.',
  'revRvMeAboutErrorNext': 'Retry.',
  'revRvTodayChallengesErrorNext': 'Retry.',
  'revRvLearnReviewFailNext': 'Retry.',
  'revRvLearnVocabFailNext': 'Retry.',
  'revRvLearnRecapFailNext': 'Retry.',
  'revRvLearnDownloadsFailNext': 'Retry.',
  'revRvShadowErrorNext': 'Retry.',
  'revRvAudioFollowingFailNext': 'Retry.',
  'revRvAudioScheduledFailNext': 'Retry.',
  'revRvSpeakCoachErrorNext': 'Retry.',
  'revRvSpeakSummaryErrorNext': 'Retry.',
  'revRvSpeakProgressErrorNext': 'Retry.',
  'revRvPlayErrorNext': 'Retry.',
  'revRvContribVerifyFailNext': 'Retry.',
  'revRvContribFailNext': 'Retry.',
  'revChatErrorDo': 'Retry.',
  'revChatActionFailed': 'The server did not accept that. Retry.',
  'cultureHistoryOpenFailed': 'History could not open. Retry.',
  'cultureMannerismsOpenFailed': 'Mannerisms could not open. Retry.',
  'learnF012LoadFailedNext': 'Retry, or skip to start at A1.',
  'wordMatch057UnavailableNext': 'Retry to reload your words.',
  'wordMatch058UnavailableNext': 'Retry to reload your words.',
  'fillBlank059UnavailableNext': 'Retry to reload reviewed cloze items.',
  'pictureWord060UnavailableNext': 'Retry to reload reviewed illustrations.',
  'memoryMap061UnavailableNext': 'Retry to reload your words.',
  'speedChallenge062UnavailableNext': 'Retry to reload your words.',
  'speedRound063UnavailableNext': 'Retry to reload your words.',
  'storyBuilder064UnavailableNext': 'Retry to reload reviewed story items.',
  'grammarDetective065UnavailableNext':
      'Retry to reload reviewed grammar cases.',
  'gamesMasteryMapError':
      'We could not load your mastery map. Finish a scored arcade round and Retry.',
  'liveTranslateInvalidSession':
      'Could not start live translate. The server sent an invalid session. Tap Reconnect and Retry.',
  'liveTranslateConnectionLost':
      'Connection lost. Your network cut out. Tap reconnect to Retry.',
  'liveTranslateSessionFailed':
      'Could not start a live translate session. The server rejected the request. Wait a moment and Retry.',
  'cpErrorBody':
      'Check your connection and Retry. Nothing you typed was lost.',
  'homeErrorBody':
      'That one\'s on us. Your progress is safe, so Retry in a moment.',
  'lessonLoadFailedBody':
      'Check your connection and Retry. Your progress is saved.',
  'profErrorBody':
      'Check your connection and Retry. Nothing you\'ve learned is lost.',
  'subPriceError': 'We couldn\'t load store prices. Retry.',
  'peSaveError':
      'We couldn\'t save. Your changes are still here, so Retry.',
  'peDeleteError': 'We couldn\'t delete your account. Retry.',
  'gcErrorBody': 'Check your connection and Retry.',
  'gmeLoadError':
      'We could not load this guide right now. Pull to refresh or Retry when you are online.',
  'gapActionFailed': 'That did not go through. Retry.',
  'gapLoadError':
      'Approvals could not load. Check your connection and Retry.',
  'onboardingYouReOfflineYourAnswersAre':
      'You\'re offline. Your answers are saved on this phone. Connect, then Retry.',
  'shellFailedToLoadQuizzesPleaseTry': 'Failed to load quizzes. Retry.',
  'shellOfflineNext': 'Connect, then Retry.',
  'hubTodayOfflineNext': 'Connect, then Retry.',
  'hubLearnOfflineNext': 'Connect, then Retry.',
  'magazineLoadFailed':
      'Unable to load cultural magazine. Please check your connection and Retry.',
  'learnF012OfflineNext':
      'Connect, then Retry. You can also skip to start at A1.',
  'marketBargaining068LoadError':
      'We could not load this market round. Check your connection and Retry.',
  'echoKaraoke075Error':
      'We could not load songs for this language yet. Check your connection and Retry.',
};

const _unchangedCoachingAndLater = <String, String>{
  'subGateWrong': "That's not right. Try again.",
  'writingAnswerNotQuite': 'Not quite right. Try again.',
  'hubLearnPathEmptyNext': 'Try again later.',
  'gcPolieBusy': 'Too many @Polie requests. Try again in about a minute.',
};

Map<String, dynamic> _loadArb(String path) {
  return jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;
}

String _generated(AppLocalizationsEn en, String key) {
  return switch (key) {
    'errorOccurred' => en.errorOccurred,
    'gamesGreetingGauntletError' => en.gamesGreetingGauntletError,
    'gamekitFeedbackError' => en.gamekitFeedbackError,
    'pron_unavailable' => en.pron_unavailable,
    'avatarEditorLoadError' => en.avatarEditorLoadError,
    'pgErrorBody' => en.pgErrorBody,
    'lsErrorBody' => en.lsErrorBody,
    'lbErrorBody' => en.lbErrorBody,
    'gcReportFailed' => en.gcReportFailed,
    'gcBlockFailed' => en.gcBlockFailed,
    'rbSendFailed' => en.rbSendFailed,
    'rbBlockFailed' => en.rbBlockFailed,
    'gcErrorServerBody' => en.gcErrorServerBody,
    'gdmError' => en.gdmError,
    'gdmActionFailed' => en.gdmActionFailed,
    'gccError' => en.gccError,
    'gtpError' => en.gtpError,
    'onboardingWeCouldNotSaveThatYear' => en.onboardingWeCouldNotSaveThatYear,
    'hubTodayErrorNext' => en.hubTodayErrorNext,
    'hubLearnErrorNext' => en.hubLearnErrorNext,
    'hubHSpeakErrorNext' => en.hubHSpeakErrorNext,
    'hubHPlayErrorNext' => en.hubHPlayErrorNext,
    'hubHPlayEmptyNext' => en.hubHPlayEmptyNext,
    'hubHVillageErrorNext' => en.hubHVillageErrorNext,
    'hubHVillageEmptyNext' => en.hubHVillageEmptyNext,
    'hubHMeErrorNext' => en.hubHMeErrorNext,
    'practiceGameSaveFailedNext' => en.practiceGameSaveFailedNext,
    'revRvMeHandleErrorNext' => en.revRvMeHandleErrorNext,
    'revRvMeHandleCheckNext' => en.revRvMeHandleCheckNext,
    'revRvMeHandleSaveNext' => en.revRvMeHandleSaveNext,
    'revRvMeAboutErrorNext' => en.revRvMeAboutErrorNext,
    'revRvTodayChallengesErrorNext' => en.revRvTodayChallengesErrorNext,
    'revRvLearnReviewFailNext' => en.revRvLearnReviewFailNext,
    'revRvLearnVocabFailNext' => en.revRvLearnVocabFailNext,
    'revRvLearnRecapFailNext' => en.revRvLearnRecapFailNext,
    'revRvLearnDownloadsFailNext' => en.revRvLearnDownloadsFailNext,
    'revRvShadowErrorNext' => en.revRvShadowErrorNext,
    'revRvAudioFollowingFailNext' => en.revRvAudioFollowingFailNext,
    'revRvAudioScheduledFailNext' => en.revRvAudioScheduledFailNext,
    'revRvSpeakCoachErrorNext' => en.revRvSpeakCoachErrorNext,
    'revRvSpeakSummaryErrorNext' => en.revRvSpeakSummaryErrorNext,
    'revRvSpeakProgressErrorNext' => en.revRvSpeakProgressErrorNext,
    'revRvPlayErrorNext' => en.revRvPlayErrorNext,
    'revRvContribVerifyFailNext' => en.revRvContribVerifyFailNext,
    'revRvContribFailNext' => en.revRvContribFailNext,
    'revChatErrorDo' => en.revChatErrorDo,
    'revChatActionFailed' => en.revChatActionFailed,
    'cultureHistoryOpenFailed' => en.cultureHistoryOpenFailed,
    'cultureMannerismsOpenFailed' => en.cultureMannerismsOpenFailed,
    'learnF012LoadFailedNext' => en.learnF012LoadFailedNext,
    'wordMatch057UnavailableNext' => en.wordMatch057UnavailableNext,
    'wordMatch058UnavailableNext' => en.wordMatch058UnavailableNext,
    'fillBlank059UnavailableNext' => en.fillBlank059UnavailableNext,
    'pictureWord060UnavailableNext' => en.pictureWord060UnavailableNext,
    'memoryMap061UnavailableNext' => en.memoryMap061UnavailableNext,
    'speedChallenge062UnavailableNext' => en.speedChallenge062UnavailableNext,
    'speedRound063UnavailableNext' => en.speedRound063UnavailableNext,
    'storyBuilder064UnavailableNext' => en.storyBuilder064UnavailableNext,
    'grammarDetective065UnavailableNext' =>
      en.grammarDetective065UnavailableNext,
    'gamesMasteryMapError' => en.gamesMasteryMapError,
    'liveTranslateInvalidSession' => en.liveTranslateInvalidSession,
    'liveTranslateConnectionLost' => en.liveTranslateConnectionLost,
    'liveTranslateSessionFailed' => en.liveTranslateSessionFailed,
    'cpErrorBody' => en.cpErrorBody,
    'homeErrorBody' => en.homeErrorBody,
    'lessonLoadFailedBody' => en.lessonLoadFailedBody,
    'profErrorBody' => en.profErrorBody,
    'subPriceError' => en.subPriceError,
    'peSaveError' => en.peSaveError,
    'peDeleteError' => en.peDeleteError,
    'gcErrorBody' => en.gcErrorBody,
    'gmeLoadError' => en.gmeLoadError,
    'gapActionFailed' => en.gapActionFailed,
    'gapLoadError' => en.gapLoadError,
    'onboardingYouReOfflineYourAnswersAre' =>
      en.onboardingYouReOfflineYourAnswersAre,
    'shellFailedToLoadQuizzesPleaseTry' => en.shellFailedToLoadQuizzesPleaseTry,
    'shellOfflineNext' => en.shellOfflineNext,
    'hubTodayOfflineNext' => en.hubTodayOfflineNext,
    'hubLearnOfflineNext' => en.hubLearnOfflineNext,
    'magazineLoadFailed' => en.magazineLoadFailed,
    'learnF012OfflineNext' => en.learnF012OfflineNext,
    'marketBargaining068LoadError' => en.marketBargaining068LoadError,
    'echoKaraoke075Error' => en.echoKaraoke075Error,
    'subGateWrong' => en.subGateWrong,
    'writingAnswerNotQuite' => en.writingAnswerNotQuite,
    'hubLearnPathEmptyNext' => en.hubLearnPathEmptyNext,
    'gcPolieBusy' => en.gcPolieBusy,
    _ => throw ArgumentError.value(key, 'key'),
  };
}

void main() {
  test(
    'English failed-load and failed-action bodies say Retry, not Try again',
    () {
      final arb = _loadArb(_enArb);
      final en = AppLocalizationsEn();

      for (final entry in _retryBodyValues.entries) {
        expect(arb[entry.key], entry.value, reason: 'app_en.arb ${entry.key}');
        expect(
          _generated(en, entry.key),
          entry.value,
          reason: 'AppLocalizationsEn.${entry.key}',
        );
        expect(
          entry.value,
          isNot(contains('Try again')),
          reason: '${entry.key} still says Try again',
        );
      }

      for (final entry in arb.entries) {
        if (entry.key.startsWith('@') || entry.value is! String) continue;
        final key = entry.key;
        final value = entry.value as String;
        if (key.contains('Empty')) continue;
        final isHubOrRevErrorNext =
            (key.startsWith('hub') || key.startsWith('rev')) &&
            (key.endsWith('ErrorNext') ||
                key.endsWith('FailNext') ||
                key == 'revChatErrorDo');
        if (isHubOrRevErrorNext) {
          expect(
            value,
            isNot('Try again.'),
            reason: '$key is still a Try again error next-step',
          );
        }
      }
    },
  );

  test(
    'practice-wrong, AI-unavailable later, and rate-limit copy stay unchanged',
    () {
      final arb = _loadArb(_enArb);
      final en = AppLocalizationsEn();

      for (final entry in _unchangedCoachingAndLater.entries) {
        expect(arb[entry.key], entry.value, reason: 'app_en.arb ${entry.key}');
        expect(
          _generated(en, entry.key),
          entry.value,
          reason: 'AppLocalizationsEn.${entry.key}',
        );
      }
    },
  );
}
