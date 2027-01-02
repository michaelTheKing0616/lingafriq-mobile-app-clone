import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:lingafriq/data/polie_translate_language_options.dart';
import 'package:lingafriq/features/polie_workspace/build_host/polie_workspace_host_runtime.dart';
import 'package:lingafriq/features/polie_workspace/polie_workspace_mode_surface.dart';
import 'package:lingafriq/features/polie_workspace/polie_workspace_screen_widget.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/providers/ai_chat_provider_groq.dart';
import 'package:lingafriq/screens/ai_chat/polie_workspace_shared.dart';
import 'package:lingafriq/theme/lingafriq_fonts.dart';
import 'package:lingafriq/widgets/ai/ai_disclosure.dart';
import 'package:lingafriq/widgets/lingai/lingai_characters.dart';
import 'package:lingafriq/widgets/polie/polie_components.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lingafriq/screens/voice/realtime_voice_chat_screen.dart';

IconData _iconForLingAiMode(PolieMode mode) {
  return switch (mode) {
    PolieMode.translation => Icons.translate_rounded,
    PolieMode.tutor => Icons.menu_book_rounded,
    PolieMode.roleplay => Icons.record_voice_over_rounded,
    PolieMode.vocab => Icons.style_outlined,
    PolieMode.review => Icons.replay_rounded,
    PolieMode.conversation => Icons.forum_outlined,
    PolieMode.pronunciation => Icons.mic_none_rounded,
    PolieMode.grammar => Icons.rule_rounded,
  };
}

Widget polieWorkspaceBuildHostScaffold(
  PolieWorkspaceHostRuntime host,
  ModeTheme modeTheme,
) {
  final l10n = l10nOf(host.context);
  final cs = Theme.of(host.context).colorScheme;
  final reduceMotion = MediaQuery.disableAnimationsOf(host.context);
  return PopScope(
    onPopInvokedWithResult: (bool didPop, Object? result) {
      if (didPop) {
        unawaited(host.flushConversationTracking());
      }
    },
    child: PolieHarvestScope(
      controller: host.harvest,
      child: Scaffold(
        backgroundColor: modeTheme.background,
        appBar: AppBar(
          backgroundColor: modeTheme.background,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          toolbarHeight: 48,
          titleSpacing: 0,
          leading: BackButton(
            color: modeTheme.title,
            onPressed: () {
              FocusManager.instance.primaryFocus?.unfocus();
              Navigator.of(host.context).maybePop();
            },
          ),
          title: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const LingAiGuideAvatar(size: 32),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  host.screen.conversationOnly ? 'LingAI Chat' : 'LingAI',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: LingAfriqFonts.display,
                    fontWeight: FontWeight.w700,
                    color: modeTheme.title,
                    fontSize: host.isCompactTopBar ? 18 : 20,
                  ),
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              tooltip: 'Voice chat with LingAI',
              icon: const Icon(Icons.record_voice_over_outlined),
              onPressed: () {
                Navigator.of(host.context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => RealtimeVoiceChatScreen(
                      language: host.targetLanguage,
                      partner: 'tutor',
                    ),
                  ),
                );
              },
            ),
            InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: host.isBusy.value
                  ? null
                  : () => _pickTargetLanguage(host, cs),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 34, maxWidth: 112),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: modeTheme.border),
                    color: modeTheme.card,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          host.targetLanguage,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: LingAfriqFonts.roleStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: modeTheme.title,
                          ),
                        ),
                      ),
                      const SizedBox(width: 2),
                      Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 16,
                        color: modeTheme.body,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            PopupMenuButton<String>(
              icon: Icon(Icons.more_vert_rounded, color: modeTheme.body),
              tooltip: 'More options',
              onSelected: (String value) async {
                if (value == 'progress') {
                  host.openHarvestedProgress();
                } else if (value == 'insights') {
                  host.openCoachInsights();
                } else if (value == 'surprise') {
                  await _openPolieMode(
                    host,
                    surprisePolieModeOnSurface(Random()),
                  );
                } else if (value == 'settings') {
                  Navigator.of(host.context).pushNamed('settings');
                } else if (value == 'profile') {
                  Navigator.of(host.context).pushNamed('progress');
                }
              },
              itemBuilder: (context) => [
                if (polieProgressDashboardForMode(host.activeMode.value) !=
                    null)
                  PopupMenuItem(
                    value: 'progress',
                    child: Text(l10n.shellProgress),
                  ),
                if (host.activeMode.value != PolieMode.conversation)
                  PopupMenuItem(
                    value: 'insights',
                    child: Text(l10n.hubHSpeakCoach),
                  ),
                PopupMenuItem(
                  value: 'surprise',
                  child: Text(l10n.polieSurpriseMe),
                ),
                const PopupMenuItem(value: 'settings', child: Text('Settings')),
                const PopupMenuItem(value: 'profile', child: Text('Profile')),
              ],
            ),
          ],
        ),
        bottomNavigationBar: const SafeArea(
          top: false,
          child: AiDisclosureBar(),
        ),
        body: Column(
          children: [
            if (!host.screen.conversationOnly)
              Container(
                padding: const EdgeInsets.fromLTRB(12, 0, 0, 0),
                decoration: BoxDecoration(
                  color: modeTheme.background,
                  border: Border(
                    bottom: BorderSide(color: modeTheme.border, width: 0.5),
                  ),
                ),
                child: PolieModeSwitcherRail<PolieMode>(
                  selected: host.activeMode.value,
                  items: <PolieModeSwitcherItem<PolieMode>>[
                    ...PolieWorkspaceScreen.modeItems.map(
                      (e) => PolieModeSwitcherItem<PolieMode>(
                        value: e.mode,
                        icon: e.icon,
                        iconData: _iconForLingAiMode(e.mode),
                        label: e.label,
                      ),
                    ),
                    PolieModeSwitcherItem<PolieMode>(
                      value: PolieMode.conversation,
                      icon: '',
                      iconData: Icons.forum_outlined,
                      label: l10n.onboardingConversation,
                    ),
                  ],
                  onChanged: (PolieMode mode) async {
                    await _openPolieMode(host, mode);
                  },
                ),
              ),
            Expanded(
              child: AnimatedSwitcher(
                duration: reduceMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 200),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: child,
                ),
                child: polieWorkspaceModeSurface(
                  key: ValueKey(host.activeMode.value),
                  context: host.context,
                  mode: host.activeMode.value,
                  theme: modeTheme,
                  isBusy: host.isBusy.value,
                  modeError: host.modeError.value,
                  // translation
                  translationInput: host.translationInput,
                  translationOutput: host.translationOutput.value,
                  translationTone: host.translationTone,
                  autoTranslate: host.autoTranslate,
                  translationTrayOpen: host.translationTrayOpen,
                  translationHistoryQuery: host.translationHistoryQuery,
                  translationHistory: host.translationHistory.value,
                  onRunTranslation: host.runTranslation,
                  onSearchHistory: () async => host.loadTranslationHistory(),
                  onOpenTranslationHistory: host.openTranslationHistorySheet,
                  translationSourceLang: host.translationSourceLang,
                  translationTargetLang: host.translationTargetLang,
                  onTranslationLanguagesChanged:
                      host.syncTranslationLanguagesToChat,
                  // tutor
                  tutorLesson: host.tutorLesson.value,
                  tutorFeedback: host.tutorFeedback.value,
                  tutorDifficulty: host.tutorDifficulty,
                  tutorFlipped: host.tutorFlipped,
                  tutorInput: host.tutorInput,
                  onLoadTutorLesson: host.loadTutorLesson,
                  onCheckTutorAnswer: host.checkTutorAnswer,
                  onSaveTutorCard: host.saveCurrentTutorCard,
                  onOpenTutorSavedCards: host.openTutorSavedCards,
                  tutorIsCurrentSaved: host.tutorIsCurrentSaved,
                  // roleplay
                  roleplayDifficulty: host.roleplayDifficulty,
                  roleplayScene: host.roleplayScene,
                  roleplayMessages: host.roleplayMessages.value,
                  roleplayInput: host.roleplayInput,
                  onSendRoleplay: host.sendRoleplayTurn,
                  // conversation
                  conversationMessages: host.conversationMessages.value,
                  conversationInput: host.conversationInput,
                  conversationIncludeEnglishTranslations:
                      host.conversationIncludeEnglishTranslations,
                  conversationResponseStyle: host.conversationResponseStyle,
                  languageRatio: host.languageRatio.value,
                  onSendConversation: host.sendConversation,
                  onSpeakText: host.speakText,
                  conversationStreamingActive:
                      host.conversationStreamingActive.value,
                  conversationStreamingTarget:
                      host.conversationStreamingTarget.value,
                  conversationVoiceListening: host.voiceListening.value,
                  onToggleConversationVoiceInput:
                      host.toggleConversationVoiceInput,
                  onStartConversationVoiceInput:
                      host.startConversationHoldToTalk,
                  onStopConversationVoiceInput:
                      host.stopConversationHoldToTalk,
                  tutorVoiceListening: host.voiceListening.value,
                  onToggleTutorVoiceInput: host.toggleTutorVoiceInput,
                  // vocab
                  vocabCard: host.vocabCard.value,
                  vocabReveal: host.vocabReveal,
                  vocabSetName: host.vocabSetName,
                  vocabDifficultyTarget: host.vocabDifficultyTarget,
                  vocabDeckCount: host.vocabDeckCount.value,
                  vocabSrsChoice: host.vocabSrsChoice.value,
                  onLoadVocabCard: host.loadVocabCard,
                  onScoreSrs: host.scoreSrs,
                  // review
                  reviewPayload: host.reviewPayload.value,
                  reviewPeriod: host.reviewPeriod,
                  onLoadReview: host.loadReview,
                  introDismissed: host.modeIntroDismissed.value,
                  onDismissIntro: (modeName) async {
                    final prefs = await SharedPreferences.getInstance();
                    await prefs.setBool(
                      'polie_mode_intro_${modeName}_dismissed',
                      true,
                    );
                    host.modeIntroDismissed.value = {
                      ...host.modeIntroDismissed.value,
                      modeName,
                    };
                  },
                  tutorStreakBannerText: host.buildStreakBannerText(),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

Future<void> _pickTargetLanguage(
  PolieWorkspaceHostRuntime host,
  ColorScheme cs,
) async {
  final selected = await showModalBottomSheet<String>(
    context: host.context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: cs.surfaceContainerLowest,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetCtx) {
      final options =
          kPolieTranslateLanguageOptions
              .where((o) => o.displayName != 'Auto Detect')
              .toList()
            ..sort((a, b) => a.displayName.compareTo(b.displayName));
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: ListView(
            shrinkWrap: true,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: Text(
                  'Learning language',
                  style: TextStyle(
                    fontFamily: LingAfriqFonts.display,
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                    color: cs.onSurface,
                  ),
                ),
              ),
              for (final o in options)
                ListTile(
                  dense: true,
                  title: Text(
                    o.displayName,
                    style: TextStyle(color: cs.onSurface),
                  ),
                  trailing: o.displayName == host.targetLanguage
                      ? Icon(Icons.check_rounded, color: cs.primary)
                      : null,
                  onTap: () => Navigator.of(sheetCtx).pop(o.displayName),
                ),
            ],
          ),
        ),
      );
    },
  );
  if (selected != null && selected != host.targetLanguage) {
    host.activeTargetLanguage.value = selected;
    try {
      await host.chat.setModeAndLanguage(
        mode: host.activeMode.value,
        targetLanguage: selected,
      );
    } catch (e) {
      debugPrint('[LingAI] setModeAndLanguage failed: $e');
    }
  }
}

Future<void> _openPolieMode(
  PolieWorkspaceHostRuntime host,
  PolieMode mode,
) async {
  await host.setMode(mode);
  if (mode == PolieMode.tutor && host.tutorLesson.value == null) {
    await host.loadTutorLesson();
  }
  if (mode == PolieMode.vocab && host.vocabCard.value == null) {
    await host.loadVocabCard();
  }
  if (mode == PolieMode.review && host.reviewPayload.value == null) {
    await host.loadReview();
  }
}
