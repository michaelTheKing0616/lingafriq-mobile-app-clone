import 'dart:async';

import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:lingafriq/design/components/ling_button.dart';
import 'package:lingafriq/design/components/ling_state.dart';
import 'package:lingafriq/design/text/diacritic_keyboard.dart'
    show DiacriticLanguageLayout, DiacriticLayouts;
import 'package:lingafriq/design/tokens.g.dart';
import 'package:lingafriq/design/typography.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/services/writing_feedback_service.dart';
import 'package:lingafriq/utils/media_url_resolver.dart';
import 'package:lingafriq/utils/structured_logger.dart';
import 'package:lingafriq/widgets/diacritic_keyboard_bar.dart';

/// Plays a resolved clip URL. Throws when the clip cannot play.
typedef WritingAudioPlayer = Future<void> Function(String url);

const BorderRadius _radius = BorderRadius.all(
  Radius.circular(LingAfriqTokens.radiusmd),
);

/// One-tap keys built from the bundled orthography rows. The JSON layouts
/// for [DiacriticKeyboardBar] are not shipped with the app.
final DiacriticKeyboardLayouts writingKeyboardLayouts =
    DiacriticKeyboardLayouts(<String, DiacriticKeyboardLayout>{
      for (final DiacriticLanguageLayout row
          in DiacriticLayouts.byLanguage.values)
        row.languageId: DiacriticKeyboardLayout(
          letters: row.variants.toList(),
          marks: const <DiacriticKeyboardMark>[],
        ),
    });

/// Diacritic keys for the answer field. Hidden when the language has none.
class WritingKeyboardBar extends StatelessWidget {
  const WritingKeyboardBar({
    required this.language,
    required this.focusNode,
    required this.controller,
    super.key,
  });

  final String language;
  final FocusNode focusNode;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final String code = writingLanguageCode(language);
    if (writingKeyboardLayouts.forLanguage(code) == null) {
      return const SizedBox.shrink();
    }
    return TextFieldTapRegion(
      child: Semantics(
        container: true,
        label: l10nOf(context).learnF018Keys,
        child: DiacriticKeyboardBar(
          languageId: code,
          focusNode: focusNode,
          controller: controller,
          layouts: writingKeyboardLayouts,
        ),
      ),
    );
  }
}

/// Result of comparing an answer with a reviewed one.
class WritingMatch {
  const WritingMatch({
    required this.isCorrect,
    required this.message,
    this.reviewedAnswer,
    this.audioUrl,
  });

  final bool isCorrect;
  final String message;
  final String? reviewedAnswer;
  final String? audioUrl;
}

/// Feedback under the answer field. Shows no numeric score.
class WritingFeedbackPanel extends StatefulWidget {
  const WritingFeedbackPanel({
    this.onAskTutor,
    this.match,
    this.review,
    this.isChecking = false,
    this.playAudio,
    super.key,
  });

  final WritingMatch? match;
  final WritingReview? review;
  final bool isChecking;

  /// Null while AI feedback is not released.
  final VoidCallback? onAskTutor;
  final WritingAudioPlayer? playAudio;

  @override
  State<WritingFeedbackPanel> createState() => _WritingFeedbackPanelState();
}

class _WritingFeedbackPanelState extends State<WritingFeedbackPanel> {
  AudioPlayer? _player;
  String? _failedUrl;

  @override
  void dispose() {
    unawaited(_player?.dispose());
    super.dispose();
  }

  Future<void> _playClip(String url) async {
    final AudioPlayer player = _player ??= AudioPlayer();
    await player.stop();
    await player.setUrl(url);
    // play() completes only when the clip ends.
    unawaited(
      player.play().catchError((Object error) {
        logger.warn('Writing clip stopped: $error');
        if (mounted) setState(() => _failedUrl = url);
      }),
    );
  }

  Future<void> _listen(String url) async {
    setState(() => _failedUrl = null);
    try {
      await (widget.playAudio ?? _playClip)(url);
    } on Object catch (error) {
      logger.warn('Writing clip failed: $error');
      if (mounted) setState(() => _failedUrl = url);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = l10nOf(context);
    final Brightness brightness = Theme.of(context).brightness;
    final LingPalette palette = LingPalette.of(brightness);
    final bool dark = brightness == Brightness.dark;
    final WritingMatch? match = widget.match;
    final WritingReview? review = widget.review;

    final List<Widget> children = <Widget>[];
    if (match != null) {
      children.add(
        _heading(
          match.isCorrect ? Icons.check_circle_outline : Icons.edit_outlined,
          match.message,
          !match.isCorrect
              ? palette.onSurface
              : dark
              ? LingAfriqTokens.roleDarkSuccess
              : LingAfriqTokens.roleLightSuccess,
          palette,
        ),
      );
      final String? answer = match.reviewedAnswer;
      if (answer != null) {
        children.add(_labelled(l10n.learnF018ReviewedAnswer, answer, palette));
      }
      final String? url = resolveMediaUrl(match.audioUrl);
      if (url != null && !match.isCorrect) {
        children.add(_listenButton(url, l10n, palette));
      }
      final VoidCallback? ask = widget.onAskTutor;
      if (!match.isCorrect && review == null && ask != null) {
        children.add(
          Text(
            l10n.learnF018SendNotice,
            style: lingBody(palette.onSurfaceVariant),
          ),
        );
        children.add(_askButton(l10n.learnF018AskTutor, ask, l10n));
      }
    }
    if (review != null) {
      children.addAll(_review(review, l10n, palette, dark));
    }

    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        key: const Key('writing-feedback'),
        width: double.infinity,
        padding: const EdgeInsets.all(LingAfriqTokens.spacing16),
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: _radius,
          border: Border.all(
            color: palette.onSurfaceVariant,
            width: LingAfriqTokens.strokehairline,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: LingAfriqTokens.spacing12,
          children: children,
        ),
      ),
    );
  }

  List<Widget> _review(
    WritingReview review,
    AppLocalizations l10n,
    LingPalette palette,
    bool dark,
  ) {
    final WritingFailure? failure = review.failure;
    if (failure != null) {
      final (IconData icon, String text) = switch (failure) {
        WritingFailure.notReleased => (
          Icons.info_outline,
          l10n.learnF018NotReleased,
        ),
        WritingFailure.unavailable => (
          Icons.error_outline,
          l10n.learnF018Unavailable,
        ),
        WritingFailure.offline => (
          Icons.wifi_off_outlined,
          l10n.learnF018Offline,
        ),
        WritingFailure.limit => (Icons.schedule, l10n.learnF018Limit),
        WritingFailure.tooLong => (
          Icons.short_text,
          l10n.learnF018TooLong(writingFeedbackMaxLength),
        ),
      };
      final VoidCallback? ask = widget.onAskTutor;
      final bool canRetry =
          failure == WritingFailure.unavailable ||
          failure == WritingFailure.offline;
      return <Widget>[
        _heading(
          icon,
          text,
          failure == WritingFailure.notReleased
              ? palette.onSurface
              : dark
              ? LingAfriqTokens.roleDarkDanger
              : LingAfriqTokens.roleLightDanger,
          palette,
        ),
        if (canRetry && ask != null)
          _askButton(l10n.learnF018CheckAgain, ask, l10n),
      ];
    }

    return <Widget>[
      Text(l10n.learnF018AiLabel, style: lingBody(palette.onSurfaceVariant)),
      if (review.hasNoChanges)
        _heading(
          Icons.check_circle_outline,
          l10n.learnF018NoChanges,
          palette.onSurface,
          palette,
        ),
      if (review.suggestion != null || review.explanation != null)
        _note(
          WritingNote(
            suggestion: review.suggestion,
            explanation: review.explanation,
            category: review.category,
          ),
          l10n,
          palette,
          dark,
        ),
      for (final WritingNote note in review.notes)
        _note(note, l10n, palette, dark),
    ];
  }

  Widget _note(
    WritingNote note,
    AppLocalizations l10n,
    LingPalette palette,
    bool dark,
  ) {
    final String? category = switch (note.category) {
      WritingCategory.tone => l10n.learnF018CatTone,
      WritingCategory.diacritic => l10n.learnF018CatDiacritic,
      WritingCategory.grammar => l10n.learnF018CatGrammar,
      WritingCategory.register => l10n.learnF018CatRegister,
      null => null,
    };
    if (note.isUncertain) {
      final Color fill = dark
          ? LingAfriqTokens.roleDarkWarning
          : LingAfriqTokens.roleLightWarning;
      final Color ink = dark
          ? LingAfriqTokens.roleDarkOnWarning
          : LingAfriqTokens.roleLightOnWarning;
      final String? url = resolveMediaUrl(note.audioUrl);
      return Container(
        padding: const EdgeInsets.all(LingAfriqTokens.spacing12),
        decoration: BoxDecoration(color: fill, borderRadius: _radius),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: LingAfriqTokens.spacing8,
          children: <Widget>[
            if (note.original != null)
              Text(
                note.original!,
                style: LingAfriqType.target.copyWith(color: ink),
              ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(Icons.help_outline, color: ink),
                const SizedBox(width: LingAfriqTokens.spacing8),
                Expanded(
                  child: Text(
                    note.isAboutTone
                        ? l10n.learnF018ToneUnclear
                        : l10n.learnF018Unsure,
                    style: lingBody(ink).copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            if (url == null)
              Text(l10n.learnF018AskSpeaker, style: lingBody(ink))
            else
              _listenButton(url, l10n, palette, ink: ink),
          ],
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: LingAfriqTokens.spacing8,
      children: <Widget>[
        if (category != null)
          Text(
            category,
            style: lingBody(
              palette.onSurface,
            ).copyWith(fontWeight: FontWeight.w700),
          ),
        if (note.original != null)
          _labelled(l10n.learnF018YouWrote, note.original!, palette),
        if (note.suggestion != null)
          _labelled(l10n.learnF018Suggested, note.suggestion!, palette),
        if (note.explanation != null)
          Text(note.explanation!, style: lingBody(palette.onSurface)),
      ],
    );
  }

  Widget _heading(IconData icon, String text, Color tint, LingPalette palette) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(icon, color: tint),
        const SizedBox(width: LingAfriqTokens.spacing8),
        Expanded(
          child: Text(
            text,
            style: lingBody(
              palette.onSurface,
            ).copyWith(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }

  Widget _labelled(String label, String value, LingPalette palette) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(label, style: lingBody(palette.onSurfaceVariant)),
        Text(
          value,
          style: LingAfriqType.target.copyWith(color: palette.onSurface),
        ),
      ],
    );
  }

  Widget _listenButton(
    String url,
    AppLocalizations l10n,
    LingPalette palette, {
    Color? ink,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: LingAfriqTokens.spacing8,
      children: <Widget>[
        LingButton(
          label: l10n.learnF018Listen,
          unavailableLabel: l10n.commonStateUnavailable,
          role: LingButtonRole.quiet,
          onPressed: () => _listen(url),
        ),
        if (_failedUrl == url)
          Text(
            l10n.learnF018ListenFailed,
            style: lingBody(ink ?? palette.onSurface),
          ),
      ],
    );
  }

  Widget _askButton(String label, VoidCallback ask, AppLocalizations l10n) {
    return LingButton(
      label: label,
      unavailableLabel: l10n.learnF018Checking,
      role: LingButtonRole.quiet,
      forcedState: widget.isChecking ? LingForcedState.loading : null,
      onPressed: ask,
    );
  }
}
