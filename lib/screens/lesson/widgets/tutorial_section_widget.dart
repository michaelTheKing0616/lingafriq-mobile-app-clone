import 'package:lingafriq/widgets/lingai/lingai_characters.dart';
import 'package:lingafriq/widgets/lingai/lingai_character.dart';
import 'lq_kit.dart';
import 'package:lingafriq/theme/lingafriq_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/services/content/curriculum_audio_service.dart';
import 'package:lingafriq/utils/pan_african_design_system.dart';
import 'package:lingafriq/widgets/audio_player_widget.dart';
import 'package:lingafriq/widgets/bidi_text.dart';
import 'package:lingafriq/widgets/pan_african_components.dart';
import 'package:lingafriq/widgets/portrait_video_player.dart';
import '../models/lesson_content.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';

/// LingAI poses used by the presenter, varied per section.
const List<String> kTutorialSpeakers = [
  'assets/images/mascots/mascot_wave.png',
  'assets/images/mascots/mascot_welcome.png',
  'assets/images/mascots/mascot_thumbs_up.png',
  'assets/images/mascots/mascot_idle.png',
];

/// Teach step (lesson-flow pack: character + speech bubble, play button,
/// example, one primary action). The body fills the viewport so short
/// content sits centred rather than floating over empty space.
class TutorialSectionWidget extends ConsumerStatefulWidget {
  final LessonContent content;
  final VoidCallback onContinue;
  final String? vocabAudioLanguage;
  final String? vocabAudioText;

  const TutorialSectionWidget({
    super.key,
    required this.content,
    required this.onContinue,
    this.vocabAudioLanguage,
    this.vocabAudioText,
  });

  @override
  ConsumerState<TutorialSectionWidget> createState() =>
      _TutorialSectionWidgetState();
}

class _TutorialSectionWidgetState extends ConsumerState<TutorialSectionWidget> {
  bool get _hasTts =>
      widget.vocabAudioLanguage != null &&
      (widget.vocabAudioText ?? '').trim().isNotEmpty;

  void _speak({required bool slow}) {
    ref
        .read(curriculumAudioServiceProvider)
        .speakPhrase(
          language: widget.vocabAudioLanguage!,
          text: widget.vocabAudioText!,
          slow: slow,
        );
  }

  @override
  Widget build(BuildContext context) {
    final l = l10nOf(context);
    final c = widget.content;
    final hasAudio = (c.audioUrl ?? '').isNotEmpty;
    final hasVideo = (c.videoUrl ?? '').isNotEmpty;
    final hasImage = (c.imageUrl ?? '').isNotEmpty;
    final text = (c.text ?? '').trim();

    return Column(
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, box) {
              final gap =
                  MediaQuery.textScalerOf(context).scale(10) > 13
                      ? 4.0
                      : box.maxHeight < 420
                      ? 12.0
                      : 20.0;
              final scale = MediaQuery.textScalerOf(context).scale(1);
              // Large text makes the phrase and example taller, so the
              // presenter gives up height and they stay fully visible.
              final speakerH = scale > 1.3
                  ? (box.maxHeight * 0.24).clamp(72.0, 112.0)
                  : (box.maxHeight * 0.30).clamp(110.0, 240.0);
              final speaker =
                  kTutorialSpeakers[c.sectionId.abs() %
                      kTutorialSpeakers.length];
              // Roomy screens: the speaker stage grows to fill the height
              // between the chip and the example, so nothing floats over
              // blank space. Tight or large-text screens scroll instead.
              final roomy =
                  !hasVideo &&
                  !hasImage &&
                  box.maxHeight >= 340 &&
                  text.length <= 160 &&
                  MediaQuery.textScalerOf(context).scale(10) <= 13;
              if (roomy) {
                return Padding(
                  padding: EdgeInsets.fromLTRB(16.w, gap, 16.w, 0),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 560),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _Eyebrow(label: l.lessonNewPhrase),
                          SizedBox(height: gap),
                          Expanded(
                            child: _Stage(
                              key: const Key('tutorial-stage'),
                              builder: (h) => _PhraseBubble(
                                key: const Key('tutorial-phrase'),
                                speaker: speaker,
                                speakerHeight: h,
                                stacked: true,
                                phrase: c.title,
                                onPlay: _hasTts
                                    ? () => _speak(slow: false)
                                    : null,
                                onPlaySlow: _hasTts
                                    ? () => _speak(slow: true)
                                    : null,
                              ),
                            ),
                          ),
                          if (hasAudio) ...[
                            SizedBox(height: gap),
                            Semantics(
                              label: l.lessonTutorialAudio,
                              child: PanAfricanCard(
                                padding: EdgeInsets.all(12.w),
                                child: AudioPlayerWidget(audioUrl: c.audioUrl!),
                              ),
                            ),
                          ],
                          if (text.isNotEmpty) ...[
                            SizedBox(height: gap),
                            _ExampleCard(
                              key: const Key('tutorial-example'),
                              label: l.lessonExampleLabel,
                              text: text,
                            ),
                          ],
                          SizedBox(height: gap / 2),
                        ],
                      ),
                    ),
                  ),
                );
              }
              return SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: scale > 1.3 ? 2 : gap),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: (box.maxHeight - gap * 2).clamp(0, 1e9),
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 560),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (scale > 1.3 && !hasVideo && !hasImage)
                      Builder(
                        builder: (context) {
                          final topSpeaker =
                              kTutorialSpeakers[c.sectionId.abs() %
                                  kTutorialSpeakers.length];
                          return Row(
                            children: [
                              Expanded(
                                child: _Eyebrow(label: l.lessonNewPhrase),
                              ),
                              const SizedBox(width: 8),
                              ExcludeSemantics(
                  child: LingAiCharacter(
                    key: const Key('tutorial-speaker'),
                    pose: LingAiMascotPose.values.firstWhere(
                      (p) => p.assetPath == topSpeaker,
                      orElse: () => LingAiMascotPose.welcome,
                    ),
                    width: speakerH >= 96 ? 96 : 68,
                    height: speakerH >= 96 ? 96 : 68,
                    decorative: true,
                  ),
                ),
                            ],
                          );
                        },
                      )
                    else
                      _Eyebrow(label: l.lessonNewPhrase),
                          SizedBox(height: gap),
                          if (hasVideo)
                            Semantics(
                              label: l.lessonTutorialVideo,
                              child: PanAfricanCard(
                                padding: EdgeInsets.zero,
                                child: ClipRRect(
                                  borderRadius: PanAfricanRadius.lgBR,
                                  child: PortraitPlayerPage(
                                    videoUrl: c.videoUrl!,
                                  ),
                                ),
                              ),
                            )
                          else if (hasImage)
                            ClipRRect(
                              borderRadius: PanAfricanRadius.lgBR,
                              child: CachedNetworkImage(
                                imageUrl: c.imageUrl!,
                                height: speakerH,
                                fit: BoxFit.cover,
                                placeholder: (_, __) => _speakerScene(speakerH),
                                errorWidget: (_, __, ___) =>
                                    _speakerScene(speakerH),
                              ),
                            ),
                          _PhraseBubble(
                            key: const Key('tutorial-phrase'),
                            speaker: scale > 1.3 || hasVideo || hasImage
                                ? null
                                : kTutorialSpeakers[c.sectionId.abs() %
                                      kTutorialSpeakers.length],
                            speakerHeight: speakerH,
                            // Large text leaves too little width for a
                            // side-by-side presenter, which then gets
                            // squeezed and clipped; stack it instead.
                            stacked:
                                MediaQuery.textScalerOf(context).scale(10) >
                                13,
                            phrase: c.title,
                            onPlay: _hasTts ? () => _speak(slow: false) : null,
                            onPlaySlow: _hasTts
                                ? () => _speak(slow: true)
                                : null,
                          ),
                          if (hasAudio) ...[
                            SizedBox(height: gap),
                            Semantics(
                              label: l.lessonTutorialAudio,
                              child: PanAfricanCard(
                                padding: EdgeInsets.all(12.w),
                                child: AudioPlayerWidget(audioUrl: c.audioUrl!),
                              ),
                            ),
                          ],
                          if (text.isNotEmpty) ...[
                            SizedBox(height: gap),
                            _ExampleCard(
                              key: const Key('tutorial-example'),
                              label: l.lessonExampleLabel,
                              text: text,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: MediaQuery.textScalerOf(context).scale(10) > 13
                ? const EdgeInsets.fromLTRB(16, 6, 16, 8)
                : EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 16.w),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Semantics(
                  label: l.lessonContinueNext,
                  button: true,
                  child: PanAfricanButton(
                    width: double.infinity,
                    onPressed: widget.onContinue,
                    label: l.continueButton,
                    // arrow_forward_rounded sets matchTextDirection, so
                    // Flutter already points it left in RTL.
                    icon: Icons.arrow_forward_rounded,
                    // White on the deep brand green clears 4.5:1 in both
                    // themes; colorScheme.onPrimary can resolve dark.
                    backgroundColor: ModernGriotColors.primary,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _speakerScene(double h) =>
      Container(height: h, color: PanAfricanColors.secondaryContainer);
}

class _Eyebrow extends StatelessWidget {
  const _Eyebrow({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.w),
          decoration: BoxDecoration(
            color: PanAfricanColors.tertiaryContainer,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.lightbulb_outline_rounded,
                size: 16,
                color: PanAfricanColors.onTertiaryContainer,
              ),
              SizedBox(width: 6.w),
              Text(
                label.toUpperCase(),
                style: PanAfricanTypography.labelMedium(context).copyWith(
                  color: PanAfricanColors.onTertiaryContainer,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A presenter (cast still) beside a speech bubble holding the phrase and
/// its play buttons.
/// Soft tinted backdrop (the cast art carries its own ground shadow); hands its child the speaker
/// height that fits the space it was given.
class _Stage extends StatelessWidget {
  const _Stage({super.key, required this.builder});
  final Widget Function(double speakerHeight) builder;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(PanAfricanRadius.lg),
        // Flat framed stage on the white canvas (no gradient).
        color: dark ? null : LqColors.surface,
        border: Border.all(color: LqColors.border, width: 1.5),
      ),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      child: LayoutBuilder(
        builder: (context, box) => Stack(
          alignment: Alignment.center,
          children: [
            // scaleDown only bites on unusually short stages (large text
            // in a small window); normally the scene renders 1:1.
            // Top-aligned so the phrase card starts near the top of the
            // stage instead of leaving a large empty band above it. When
            // the phrase and presenter are taller than a short stage,
            // scaleDown shrinks them so the presenter is never clipped.
            SizedBox.expand(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.topCenter,
                child: SizedBox(
                  width: box.maxWidth,
                  child: builder((box.maxHeight * 0.92).clamp(110.0, 360.0)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PhraseBubble extends StatelessWidget {
  const _PhraseBubble({
    super.key,
    required this.speaker,
    required this.speakerHeight,
    this.stacked = false,
    required this.phrase,
    this.onPlay,
    this.onPlaySlow,
  });

  final String? speaker;
  final double speakerHeight;
  final bool stacked;
  final String phrase;
  final VoidCallback? onPlay;
  final VoidCallback? onPlaySlow;

  @override
  Widget build(BuildContext context) {
    final l = l10nOf(context);
    final large = stacked && MediaQuery.textScalerOf(context).scale(10) > 13;
    final title = BidiText(
      phrase,
      style: PanAfricanTypography.headlineSmall(context).copyWith(
        fontWeight: FontWeight.w800,
        fontSize: large ? 20 : null,
        height: large ? 1.15 : null,
      ),
    );
    final bubble = Container(
      padding: large
          ? const EdgeInsets.symmetric(horizontal: 10, vertical: 6)
          : EdgeInsets.all(MediaQuery.sizeOf(context).width >= 600 ? 16 : 12),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? PanAfricanColors.cardDark
            : PanAfricanColors.cardLight,
        borderRadius: BorderRadius.circular(PanAfricanRadius.lg),
        border: Border.all(color: PanAfricanColors.borderLight, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          title,
          if (onPlay != null) ...[
            SizedBox(height: large ? 4 : 12.w),
            Wrap(
              spacing: 8,
              runSpacing: large ? 4 : 8,
              children: [
                _PlayButton(
                  key: const Key('tutorial-play'),
                  icon: Icons.volume_up_rounded,
                  label: l.lessonListen,
                  onTap: onPlay!,
                  filled: true,
                ),
                _PlayButton(
                  key: const Key('tutorial-play-slow'),
                  icon: Icons.slow_motion_video_rounded,
                  label: l.lessonListenSlowly,
                  onTap: onPlaySlow!,
                  filled: false,
                ),
              ],
            ),
          ],
        ],
      ),
    );
    if (speaker == null || large) return bubble;
    if (stacked) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth.isFinite
              ? constraints.maxWidth
              : speakerHeight;
          final artSize = [speakerHeight * 0.56, width * 0.62, 210.0]
              .reduce((a, b) => a < b ? a : b);
          return ConstrainedBox(
            constraints: BoxConstraints(minHeight: speakerHeight),
            child: Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: bubble,
                  ),
                  const SizedBox(height: 12),
                  ExcludeSemantics(
                    child: LingAiCharacter(
                      key: const Key('tutorial-speaker'),
                      pose: LingAiMascotPose.values.firstWhere(
                        (p) => p.assetPath == speaker,
                        orElse: () => LingAiMascotPose.welcome,
                      ),
                      width: artSize,
                      height: artSize,
                      decorative: true,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
    final speakerW = constraints.maxWidth.isFinite
        ? (speakerHeight * 0.80).clamp(0.0, constraints.maxWidth * 0.40)
        : speakerHeight * 0.50;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        ExcludeSemantics(
          child: SizedBox(
            width: speakerW.toDouble(),
            height: speakerHeight,
            child: LingAiCharacter(
              key: const Key('tutorial-speaker'),
              pose: LingAiMascotPose.values.firstWhere(
                (p) => p.assetPath == speaker,
                orElse: () => LingAiMascotPose.welcome,
              ),
              alignment: Alignment.bottomCenter,
              decorative: true,
            ),
          ),
        ),
        SizedBox(width: 4.w),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: speakerHeight * 0.25),
            child: bubble,
          ),
        ),
      ],
    );
      },
    );
  }
}

class _PlayButton extends StatelessWidget {
  const _PlayButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    required this.filled,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final style = ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size(48, 48)),
tapTargetSize: MediaQuery.textScalerOf(context).scale(10) > 13 ? MaterialTapTargetSize.shrinkWrap : null,
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      textStyle: WidgetStatePropertyAll(
        (Theme.of(context).textTheme.labelLarge ?? const TextStyle()).copyWith(
          fontFamily: LingAfriqFonts.text,
          fontFamilyFallback: LingAfriqFonts.fallback,
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      ),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      ),
    );
    return filled
        ? FilledButton.icon(
            style: style.merge(
              FilledButton.styleFrom(
                backgroundColor: LqColors.accent,
                foregroundColor: Colors.white,
              ),
            ),
            onPressed: onTap,
            icon: Icon(icon),
            label: Text(label),
          )
        : OutlinedButton.icon(
            style: style,
            onPressed: onTap,
            icon: Icon(icon),
            label: Text(label),
          );
  }
}

class _ExampleCard extends StatelessWidget {
  const _ExampleCard({super.key, required this.label, required this.text});
  final String label;
  final String text;

  @override
  Widget build(BuildContext context) {
    final large = MediaQuery.textScalerOf(context).scale(10) > 13;
    return Container(
      padding: large ? const EdgeInsets.symmetric(horizontal: 10, vertical: 6) : EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: PanAfricanColors.secondaryContainer,
        borderRadius: BorderRadius.circular(PanAfricanRadius.lg),
        border: const BorderDirectional(
          start: BorderSide(color: PanAfricanColors.secondaryDark, width: 4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: PanAfricanTypography.labelLarge(context).copyWith(
              color: PanAfricanColors.onSecondaryContainer,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: large ? 2 : 6.w),
          BidiText(
            text,
            style: PanAfricanTypography.bodyLarge(
              context,
            ).copyWith(height: large ? 1.2 : 1.5, color: PanAfricanColors.neutralDarkest),
          ),
        ],
      ),
    );
  }
}
