import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lingafriq/models/curriculum_model.dart';
import 'package:lingafriq/screens/ai_chat/polie_workspace_screen.dart';
import 'package:lingafriq/features/ai_chat/providers/groq_chat_models.dart' show PolieMode;
import 'package:lingafriq/screens/games/tone_trainer_game.dart';
import 'package:lingafriq/screens/lesson/widgets/lq_kit.dart';
import 'package:lingafriq/screens/magazine/culture_magazine_screen_enhanced.dart';
import 'package:lingafriq/services/content/curriculum_audio_service.dart';
import 'package:lingafriq/widgets/lingai/lingai_characters.dart';
import 'package:lingafriq/widgets/portrait_video_player.dart';

/// Engaging stage bodies for the ten-stage authentic lesson flow
/// (lesson engagement plan, items 1-5). White canvas, red / orange / gold.

/// Scenic painting for a language, falling back to the Yoruba scene.
String lqScenicAsset(String language) {
  const known = {
    'afrikaans',
    'amharic',
    'hausa',
    'igbo',
    'lingala',
    'shona',
    'somali',
    'swahili',
    'twi',
    'wolof',
    'xhosa',
    'yoruba',
    'zulu',
  };
  final k = language.trim().toLowerCase();
  return known.contains(k)
      ? 'assets/images/lang_$k.png'
      : 'assets/images/lang_yoruba.png';
}

/// Plays a phrase with the curriculum audio service (best effort).
Future<void> lqSpeak(
  WidgetRef ref,
  String language,
  String text, {
  bool slow = false,
}) async {
  if (text.trim().isEmpty) return;
  try {
    await ref
        .read(curriculumAudioServiceProvider)
        .speakPhrase(language: language, text: text, slow: slow);
  } catch (_) {}
}

String _cap(String s) =>
    s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

/// Rounded scenic banner with an optional caption.
class LqScenicBanner extends StatelessWidget {
  const LqScenicBanner({
    super.key,
    required this.language,
    this.height = 132,
    this.caption,
  });
  final String language;
  final double height;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              lqScenicAsset(language),
              fit: BoxFit.cover,
              alignment: Alignment.center,
              excludeFromSemantics: true,
              errorBuilder: (_, __, ___) =>
                  const ColoredBox(color: LqColors.warmTint),
            ),
            if (caption != null)
              Positioned(
                left: 12,
                bottom: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: LqColors.canvas,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: LqColors.border, width: 1.5),
                  ),
                  child: Text(
                    caption!,
                    style: lqText(13, weight: FontWeight.w800),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class LqSectionTitle extends StatelessWidget {
  const LqSectionTitle(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(text, style: lqText(20, weight: FontWeight.w800)),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child, this.fill, this.border, this.padding});
  final Widget child;
  final Color? fill;
  final Color? border;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: fill ?? LqColors.canvas,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: border ?? LqColors.border, width: 1.5),
      ),
      child: child,
    );
  }
}

/// Small round speaker button.
class _Speak extends ConsumerWidget {
  const _Speak({
    required this.language,
    required this.text,
    this.slow = false,
    this.size = 40,
  });
  final String language;
  final String text;
  final bool slow;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Semantics(
      button: true,
      label: slow ? 'Listen slowly' : 'Listen',
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => lqSpeak(ref, language, text, slow: slow),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: slow ? LqColors.canvas : LqColors.accent,
            border: Border.all(color: LqColors.accent, width: 1.5),
          ),
          child: slow
              ? Center(
                  child: Text(
                    '0.75x',
                    style: lqText(
                      size * 0.26,
                      weight: FontWeight.w800,
                      color: LqColors.accent,
                    ),
                  ),
                )
              : Icon(
                  Icons.volume_up_rounded,
                  color: Colors.white,
                  size: size * 0.55,
                ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- stage 1

/// Lesson opening: mascot greeting, goal, key phrases with audio and the
/// list of stages in this lesson.
class AuthenticOpeningStage extends ConsumerWidget {
  const AuthenticOpeningStage({
    super.key,
    required this.lesson,
    required this.language,
    required this.stageNames,
  });
  final CurriculumLesson lesson;
  final String language;
  final List<String> stageNames;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vocab = lesson.vocabObjects
        .where((v) => v.word.trim().isNotEmpty)
        .take(4)
        .toList();
    final goal = (lesson.objective ?? '').trim().isNotEmpty
        ? lesson.objective!.trim()
        : lesson.title;
    final hello = vocab.isNotEmpty ? '${vocab.first.word}!' : 'Hello!';
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            const LingAiMascot(pose: LingAiMascotPose.wave, size: 104),
            const SizedBox(width: 10),
            Expanded(
              child: Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: LqColors.canvas,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(18),
                    topRight: Radius.circular(18),
                    bottomRight: Radius.circular(18),
                    bottomLeft: Radius.circular(4),
                  ),
                  border: Border.all(color: LqColors.border, width: 1.5),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(hello, style: lqText(20, weight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text(
                      'Today we will practice: $goal.',
                      style: lqText(15, color: LqColors.muted, height: 1.35),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        if (vocab.isNotEmpty) ...[
          const LqSectionTitle('Key phrases'),
          const SizedBox(height: 10),
          SizedBox(
            height: 118,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: vocab.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (_, i) {
                final v = vocab[i];
                return Container(
                  width: 168,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: LqColors.canvas,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: LqColors.border, width: 1.5),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        v.word,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: lqText(18, weight: FontWeight.w800),
                      ),
                      Text(
                        v.meaning,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: lqText(13, color: LqColors.muted),
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          _Speak(language: language, text: v.word, size: 36),
                          const SizedBox(width: 8),
                          _Speak(
                            language: language,
                            text: v.word,
                            slow: true,
                            size: 36,
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 20),
        ],
        LqSectionTitle(
          'In this lesson',
          trailing: LqPill(
            text: '${stageNames.length} steps',
            color: LqColors.warmTint,
          ),
        ),
        const SizedBox(height: 10),
        _Card(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          child: Column(
            children: [
              for (var i = 0; i < stageNames.length; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  child: Row(
                    children: [
                      Container(
                        width: 30,
                        height: 30,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i == 0 ? LqColors.accent : LqColors.canvas,
                          border: Border.all(
                            color: i == 0 ? LqColors.accent : LqColors.border,
                            width: 2,
                          ),
                        ),
                        child: Text(
                          '${i + 1}',
                          style: lqText(
                            13,
                            weight: FontWeight.w800,
                            color: i == 0 ? Colors.white : LqColors.muted,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          stageNames[i],
                          style: lqText(
                            15,
                            weight: i == 0 ? FontWeight.w800 : FontWeight.w600,
                            color: i == 0 ? LqColors.ink : LqColors.muted,
                          ),
                        ),
                      ),
                      if (i == 0)
                        const LqPill(
                          text: 'Start here',
                          color: LqColors.accentTint,
                          ink: LqColors.accent,
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}


/// Optional, skippable context-scene lesson video (16:9) built on the shared
/// [PortraitPlayerPage]. In widget tests a still preview card is shown instead
/// so tests never start the network video player.
class ContextSceneVideo extends StatelessWidget {
  const ContextSceneVideo({
    super.key,
    required this.videoUrl,
    required this.language,
    this.onSkip,
  });

  final String videoUrl;
  final String language;
  final VoidCallback? onSkip;

  static bool get _inWidgetTest =>
      WidgetsBinding.instance.runtimeType.toString().contains(
        'TestWidgetsFlutterBinding',
      );

  @override
  Widget build(BuildContext context) {
    final player = _inWidgetTest
        ? Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                lqScenicAsset(language),
                fit: BoxFit.cover,
                excludeFromSemantics: true,
              ),
              const ColoredBox(color: Color(0x33000000)),
              const Center(
                child: Icon(
                  Icons.play_circle_fill_rounded,
                  size: 64,
                  color: Colors.white,
                ),
              ),
            ],
          )
        : PortraitPlayerPage(videoUrl: videoUrl);
    return Column(
      key: const Key('context-scene-video'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Watch the scene',
                style: lqText(16, weight: FontWeight.w800),
              ),
            ),
            if (onSkip != null)
              TextButton(
                key: const Key('context-scene-video-skip'),
                onPressed: onSkip,
                child: Text(
                  'Skip video',
                  style: lqText(14, weight: FontWeight.w800, color: LqColors.accent),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        Semantics(
          label: 'Lesson video',
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: AspectRatio(aspectRatio: 16 / 9, child: player),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------- stage 2

/// Context scene: the lesson dialogue as chat bubbles between two cast
/// characters, with audio per line, tap-to-translate and Play all.
class AuthenticDialogueStage extends ConsumerStatefulWidget {
  const AuthenticDialogueStage({
    super.key,
    required this.lesson,
    required this.language,
  });
  final CurriculumLesson lesson;
  final String language;

  @override
  ConsumerState<AuthenticDialogueStage> createState() =>
      _AuthenticDialogueStageState();
}

class _AuthenticDialogueStageState
    extends ConsumerState<AuthenticDialogueStage> {
  final Set<int> _shown = {};
  bool _showAll = false;
  bool _playing = false;
  bool _videoSkipped = false;

  List<Map<String, String>> get _lines =>
      (widget.lesson.dialogue?.script ?? const <Map<String, String>>[])
          .where((l) => (l['text'] ?? '').trim().isNotEmpty)
          .toList();

  Future<void> _playAll() async {
    setState(() => _playing = true);
    for (final l in _lines) {
      if (!mounted) return;
      await lqSpeak(ref, widget.language, l['text'] ?? '');
    }
    if (mounted) setState(() => _playing = false);
  }

  @override
  Widget build(BuildContext context) {
    final lines = _lines;
    final d = widget.lesson.dialogue;
    final speakers = <String>[];
    for (final l in lines) {
      final s = (l['speaker'] ?? 'A').trim();
      if (!speakers.contains(s)) speakers.add(s);
    }
    const cast = [
      'assets/images/cast_still_Amara.png',
      'assets/images/cast_still_Kofi.png',
      'assets/images/cast_still_Zuri.png',
    ];
    final scene = (d?.scene ?? '').trim();
    final videoUrl = (widget.lesson.videoUrl ?? '').trim();
    final showVideo = videoUrl.isNotEmpty && !_videoSkipped;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        if (showVideo) ...[
          ContextSceneVideo(
            videoUrl: videoUrl,
            language: widget.language,
            onSkip: () => setState(() => _videoSkipped = true),
          ),
          const SizedBox(height: 14),
        ],
        if (!showVideo)
        LqScenicBanner(
          language: widget.language,
          caption: scene.isEmpty ? 'Listen to the scene' : scene,
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: Text(
                (d?.notes ?? '').trim().isNotEmpty
                    ? d!.notes!.trim()
                    : 'Tap a bubble to see its translation.',
                style: lqText(14, color: LqColors.muted),
              ),
            ),
            const SizedBox(width: 8),
            LqTactile(
              expand: false,
              radius: 999,
              onTap: _playing ? null : _playAll,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.play_arrow_rounded,
                    color: LqColors.accent,
                    size: 20,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Play all',
                    style: lqText(
                      14,
                      weight: FontWeight.w800,
                      color: LqColors.accent,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: TextButton.icon(
            onPressed: () => setState(() => _showAll = !_showAll),
            icon: const Icon(Icons.translate_rounded, size: 18),
            label: Text(_showAll ? 'Hide translations' : 'Show translations'),
            style: TextButton.styleFrom(foregroundColor: LqColors.accent),
          ),
        ),
        for (var i = 0; i < lines.length; i++)
          Builder(
            builder: (_) {
              final l = lines[i];
              final sp = (l['speaker'] ?? 'A').trim();
              final idx = math.max(0, speakers.indexOf(sp));
              final mine = idx.isOdd;
              final tr = (l['translation'] ?? '').trim();
              final show = _showAll || _shown.contains(i);
              final avatar = Image.asset(
                cast[idx % cast.length],
                width: 44,
                height: 56,
                fit: BoxFit.contain,
                excludeFromSemantics: true,
              );
              final bubble = Flexible(
                child: GestureDetector(
                  onTap: tr.isEmpty
                      ? null
                      : () => setState(() {
                          if (!_shown.remove(i)) _shown.add(i);
                        }),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
                    decoration: BoxDecoration(
                      color: mine ? LqColors.accentTint : LqColors.canvas,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: mine ? LqColors.accent : LqColors.border,
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Flexible(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                sp.length <= 2 ? 'Speaker $sp' : sp,
                                style: lqText(
                                  12,
                                  weight: FontWeight.w700,
                                  color: LqColors.muted,
                                ),
                              ),
                              Text(
                                l['text'] ?? '',
                                style: lqText(18, weight: FontWeight.w800),
                              ),
                              if (tr.isNotEmpty && show)
                                Padding(
                                  padding: const EdgeInsets.only(top: 2),
                                  child: Text(
                                    tr,
                                    style: lqText(14, color: LqColors.muted),
                                  ),
                                )
                              else if (tr.isNotEmpty)
                                Text(
                                  'Tap to translate',
                                  style: lqText(
                                    12,
                                    weight: FontWeight.w700,
                                    color: LqColors.accent,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        _Speak(
                          language: widget.language,
                          text: l['text'] ?? '',
                          size: 34,
                        ),
                      ],
                    ),
                  ),
                ),
              );
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  mainAxisAlignment: mine
                      ? MainAxisAlignment.end
                      : MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: mine
                      ? [bubble, const SizedBox(width: 8), avatar]
                      : [avatar, const SizedBox(width: 8), bubble],
                ),
              );
            },
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------- stage 3

/// Vocabulary: one large flashcard at a time, then a match-the-meaning check.
class AuthenticVocabStage extends ConsumerStatefulWidget {
  const AuthenticVocabStage({
    super.key,
    required this.vocab,
    required this.language,
    this.onNeedsContinue,
  });
  final List<CurriculumVocab> vocab;
  final String language;

  /// Tells the lesson shell whether its bottom Continue should show. The
  /// flashcards carry their own "Next word", so Continue only appears once
  /// the matching check is showing (or there is nothing left to do).
  final ValueChanged<bool>? onNeedsContinue;

  @override
  ConsumerState<AuthenticVocabStage> createState() =>
      _AuthenticVocabStageState();
}

class _AuthenticVocabStageState extends ConsumerState<AuthenticVocabStage> {
  int _i = 0;
  bool _matching = false;
  String? _pickedWord;
  final Set<String> _matched = {};
  String? _wrong;
  int _mistakes = 0;

  List<CurriculumVocab> get _v =>
      widget.vocab.where((v) => v.word.trim().isNotEmpty).toList();

  @override
  Widget build(BuildContext context) {
    final v = _v;
    final matching = _matching && v.length >= 2;
    final needsContinue = matching || v.length < 2;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onNeedsContinue?.call(needsContinue);
    });
    if (matching) return _matchView(v);
    final card = v[_i];
    final last = _i == v.length - 1;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'New words',
                  style: lqText(20, weight: FontWeight.w800),
                ),
              ),
              LqPill(
                text: '${_i + 1} of ${v.length}',
                color: LqColors.warmTint,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: LayoutBuilder(
              builder: (context, box) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: box.maxHeight),
                  child: IntrinsicHeight(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
          GestureDetector(
              onHorizontalDragEnd: (d) {
                final vx = d.primaryVelocity ?? 0;
                if (vx < -100 && !last) setState(() => _i++);
                if (vx > 100 && _i > 0) setState(() => _i--);
              },
              child: Align(
                alignment: Alignment.topCenter,
                child: Container(
                key: ValueKey('vocab-card-$_i'),
                decoration: BoxDecoration(
                  color: LqColors.canvas,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: LqColors.border, width: 2),
                  boxShadow: const [
                    BoxShadow(color: Color(0xFFD1D5DB), offset: Offset(0, 4)),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AspectRatio(
                      aspectRatio: 16 / 9,
                      child: Image.asset(
                        lqScenicAsset(widget.language),
                        fit: BoxFit.cover,
                        excludeFromSemantics: true,
                      ),
                    ),
                    Flexible(
                      fit: FlexFit.loose,
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 22, 16, 24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if ((card.pos ?? '').trim().isNotEmpty) ...[
                                LqPill(text: card.pos!.trim()),
                                const SizedBox(height: 8),
                              ],
                              Text(
                                card.word,
                                textAlign: TextAlign.center,
                                style: lqText(36, weight: FontWeight.w800),
                              ),
                              if ((card.pronunciation ?? '')
                                  .trim()
                                  .isNotEmpty)
                                Text(
                                  card.pronunciation!.trim(),
                                  style: lqText(15, color: LqColors.muted),
                                ),
                              const SizedBox(height: 6),
                              Text(
                                card.meaning,
                                textAlign: TextAlign.center,
                                style: lqText(
                                  20,
                                  weight: FontWeight.w600,
                                  color: LqColors.accent,
                                ),
                              ),
                              if ((card.example ?? '').trim().isNotEmpty) ...[
                                const SizedBox(height: 12),
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: LqColors.goldTint,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    card.example!.trim(),
                                    textAlign: TextAlign.center,
                                    style: lqText(15),
                                  ),
                                ),
                              ],
                              const SizedBox(height: 18),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  LqAudioButton(
                                    size: 60,
                                    onTap: () => lqSpeak(
                                      ref,
                                      widget.language,
                                      card.word,
                                    ),
                                  ),
                                  const SizedBox(width: 18),
                                  LqAudioButton(
                                    size: 60,
                                    slow: true,
                                    onTap: () => lqSpeak(
                                      ref,
                                      widget.language,
                                      card.word,
                                      slow: true,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                  ),
                ),
              ),
          ),
          const Spacer(),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            decoration: BoxDecoration(
              color: LqColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: LqColors.border, width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const LingAiMascot(
                      pose: LingAiMascotPose.pointRight,
                      size: 72,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          last
                              ? 'Last word! Listen once more, then match the meanings.'
                              : 'Listen, say it aloud, then go to the next word.',
                          style: lqText(14, weight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ],
                ),
                const Divider(height: 16, color: LqColors.border),
                Text(
                  'Words in this lesson',
                  style: lqText(13, weight: FontWeight.w800, color: LqColors.muted),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (var k = 0; k < v.length; k++)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: k == _i
                              ? LqColors.accentTint
                              : (k < _i ? LqColors.goldTint : LqColors.canvas),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: k == _i
                                ? LqColors.accent
                                : (k < _i ? LqColors.gold : LqColors.border),
                            width: 1.5,
                          ),
                        ),
                        child: Text(
                          v[k].word,
                          style: lqText(
                            14,
                            weight: FontWeight.w700,
                            color: k == _i ? LqColors.accent : LqColors.ink,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              if (_i > 0) ...[
                Expanded(
                  child: LqButton(
                    label: 'Back',
                    outlined: true,
                    onPressed: () => setState(() => _i--),
                  ),
                ),
                const SizedBox(width: 12),
              ],
              if (!(last && v.length < 2))
              Expanded(
                flex: 2,
                child: LqButton(
                  label: last ? 'Match the meanings' : 'Next word',
                  icon: Icons.arrow_forward_rounded,
                  onPressed: last
                      ? (v.length >= 2
                            ? () => setState(() => _matching = true)
                            : null)
                      : () => setState(() => _i++),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _matchView(List<CurriculumVocab> v) {
    final pairs = v.take(4).toList();
    final meanings = [...pairs]
      ..sort((a, b) => b.meaning.compareTo(a.meaning));
    final done = _matched.length == pairs.length;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
        Text(
          'Match the word to its meaning',
          style: lqText(20, weight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        Text(
          done
              ? (_mistakes == 0
                    ? 'Perfect match! Tap Continue.'
                    : 'All matched! Tap Continue.')
              : 'Tap a word, then tap its meaning.',
          style: lqText(14, color: LqColors.muted),
        ),
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                children: [
                  for (final p in pairs)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: LqTactile(
                        state: _matched.contains(p.word)
                            ? LqTileState.correct
                            : (_wrong == p.word
                                  ? LqTileState.wrong
                                  : LqTileState.idle),
                        selected: _pickedWord == p.word,
                        onTap: _matched.contains(p.word)
                            ? null
                            : () {
                                lqSpeak(ref, widget.language, p.word);
                                setState(() {
                                  _pickedWord = p.word;
                                  _wrong = null;
                                });
                              },
                        child: Text(
                          p.word,
                          textAlign: TextAlign.center,
                          style: lqText(17, weight: FontWeight.w800),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                children: [
                  for (final m in meanings)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: LqTactile(
                        state: _matched.contains(m.word)
                            ? LqTileState.correct
                            : LqTileState.idle,
                        onTap: _matched.contains(m.word) || _pickedWord == null
                            ? null
                            : () => setState(() {
                                if (m.word == _pickedWord) {
                                  _matched.add(m.word);
                                } else {
                                  _wrong = _pickedWord;
                                  _mistakes++;
                                }
                                _pickedWord = null;
                              }),
                        child: Text(
                          m.meaning,
                          textAlign: TextAlign.center,
                          style: lqText(16, weight: FontWeight.w700),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: AspectRatio(
                      aspectRatio: 16 / 5,
                      child: Image.asset(
                        lqScenicAsset(widget.language),
                        fit: BoxFit.cover,
                        excludeFromSemantics: true,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            LingAiMascot(
              pose: done
                  ? LingAiMascotPose.thumbsUp
                  : LingAiMascotPose.pointRight,
              size: 104,
            ),
            const SizedBox(width: 8),
            Text(
              '${_matched.length} of ${pairs.length} matched',
              style: lqText(16, weight: FontWeight.w800),
            ),
          ],
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: done ? LqColors.goldTint : LqColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: done ? LqColors.gold : LqColors.border,
                        width: 1.5,
                      ),
                    ),
                    child: Text(
                      done
                          ? 'You matched every word. These words come back later in the lesson.'
                          : 'Listen to each word when you tap it, then find its meaning on the right.',
                      textAlign: TextAlign.center,
                      style: lqText(15, weight: FontWeight.w700),
                    ),
                  ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- stage 4

/// Pronunciation lab: big word, audio, a "say it" button and a result line.
class AuthenticPronunciationStage extends ConsumerStatefulWidget {
  const AuthenticPronunciationStage({
    super.key,
    required this.vocab,
    required this.language,
  });
  final List<CurriculumVocab> vocab;
  final String language;

  @override
  ConsumerState<AuthenticPronunciationStage> createState() =>
      _AuthenticPronunciationStageState();
}

class _AuthenticPronunciationStageState
    extends ConsumerState<AuthenticPronunciationStage> {
  int _i = 0;
  final Set<int> _said = {};

  @override
  Widget build(BuildContext context) {
    final v = widget.vocab.where((w) => w.word.trim().isNotEmpty).toList();
    final card = v[_i];
    final said = _said.contains(_i);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      children: [
        Row(
          children: [
            const Expanded(child: LqSectionTitle('Pronunciation lab')),
            LqPill(text: '${_i + 1} of ${v.length}', color: LqColors.warmTint),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            LingAiMascot(
              pose: said
                  ? LingAiMascotPose.thumbsUp
                  : LingAiMascotPose.determined,
              size: 96,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: LqColors.border, width: 1.5),
                ),
                child: Text(
                  'Listen, then repeat after LingAI.',
                  style: lqText(15, weight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _Card(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 22),
          child: Column(
            children: [
              Text(
                card.word,
                textAlign: TextAlign.center,
                style: lqText(34, weight: FontWeight.w800),
              ),
              if ((card.pronunciation ?? '').trim().isNotEmpty)
                Text(
                  card.pronunciation!.trim(),
                  style: lqText(15, color: LqColors.muted),
                ),
              const SizedBox(height: 4),
              Text(
                card.meaning,
                style: lqText(17, weight: FontWeight.w600, color: LqColors.accent),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  LqAudioButton(
                    size: 64,
                    onTap: () => lqSpeak(ref, widget.language, card.word),
                  ),
                  const SizedBox(width: 18),
                  LqAudioButton(
                    size: 64,
                    slow: true,
                    onTap: () =>
                        lqSpeak(ref, widget.language, card.word, slow: true),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Center(
          child: Semantics(
            button: true,
            label: 'I said it',
            child: GestureDetector(
              onTap: () => setState(() => _said.add(_i)),
              child: Column(
                children: [
                  Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: said ? LqColors.gold : LqColors.accent,
                      boxShadow: [
                        BoxShadow(
                          color: said ? LqColors.goldLip : LqColors.accentLip,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Icon(
                      said ? Icons.check_rounded : Icons.mic_rounded,
                      color: said ? LqColors.ink : Colors.white,
                      size: 36,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    said ? 'Said it' : 'Tap after you say it',
                    style: lqText(13, weight: FontWeight.w700, color: LqColors.muted),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        if (said)
          _Card(
            fill: LqColors.goldTint,
            border: LqColors.gold,
            child: Row(
              children: [
                const Icon(Icons.record_voice_over_rounded, color: LqColors.ink),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Great practice! Say it once more, slowly.',
                    style: lqText(15, weight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            TextButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ToneTrainerGame(
                    language: widget.language,
                    onBack: () => Navigator.pop(context),
                  ),
                ),
              ),
              icon: const Icon(Icons.graphic_eq, size: 18),
              label: const Text('Tone Trainer'),
              style: TextButton.styleFrom(foregroundColor: LqColors.accent),
            ),
            if (_i < v.length - 1)
              TextButton(
                onPressed: () => setState(() => _i++),
                style: TextButton.styleFrom(foregroundColor: LqColors.accent),
                child: const Text('Next word'),
              ),
          ],
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------- stage 5

/// Grammar pattern: highlighted example plus build-the-sentence checks.
class AuthenticGrammarStage extends StatefulWidget {
  const AuthenticGrammarStage({
    super.key,
    required this.lesson,
    required this.language,
    this.onNeedsContinue,
  });
  final CurriculumLesson lesson;
  final String language;

  /// Continue shows only after every build-the-sentence check is answered.
  final ValueChanged<bool>? onNeedsContinue;

  @override
  State<AuthenticGrammarStage> createState() => _AuthenticGrammarStageState();
}

class _AuthenticGrammarStageState extends State<AuthenticGrammarStage> {
  final Map<int, List<String>> _built = {};
  final Map<int, bool?> _result = {};

  @override
  Widget build(BuildContext context) {
    final notes = (widget.lesson.grammar ?? const <String>[])
        .where((g) => g.trim().isNotEmpty)
        .toList();
    var examples = widget.lesson.vocabObjects
        .where((v) => v.word.trim().split(RegExp(r'\s+')).length >= 2)
        .take(2)
        .toList();
    if (examples.isEmpty) {
      examples = widget.lesson.vocabObjects
          .where(
            (v) =>
                (v.example ?? '').trim().split(RegExp(r'\s+')).length >= 2,
          )
          .take(2)
          .map(
            (v) => CurriculumVocab(
              word: v.example!.trim(),
              meaning: '${v.word} — ${v.meaning}',
            ),
          )
          .toList();
    }
    final pattern = notes.isNotEmpty
        ? notes.first.split(RegExp(r'[\s,:]+')).firstWhere(
            (w) => w.length > 1,
            orElse: () => '',
          )
        : '';
    final checks = examples.length;
    final answered =
        checks == 0 || [for (var i = 0; i < checks; i++) i].every((i) => _result[i] != null);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onNeedsContinue?.call(answered);
    });
    int? pending;
    for (var i = 0; i < checks; i++) {
      if (_result[i] == null) {
        pending = i;
        break;
      }
    }
    bool ready = false;
    if (pending != null) {
      final n = examples[pending].word
          .trim()
          .split(RegExp(r'\s+'))
          .where((w) => w.replaceAll(RegExp(r'[.,!?]'), '').isNotEmpty)
          .length;
      ready = (_built[pending] ?? const <String>[]).length == n;
    }
    final body = ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      children: [
        const LqSectionTitle('Grammar pattern'),
        const SizedBox(height: 10),
        for (final n in notes)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _Card(
              fill: LqColors.surface,
              child: Text(n, style: lqText(15, height: 1.4)),
            ),
          ),
        if (examples.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text('See the pattern', style: lqText(16, weight: FontWeight.w800)),
          const SizedBox(height: 8),
          for (final e in examples.take(1))
            _Card(
              fill: LqColors.goldTint,
              border: LqColors.gold,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 6,
                    children: [
                      for (final w in e.word.split(RegExp(r'\s+')))
                        Text(
                          w,
                          style: lqText(
                            22,
                            weight: FontWeight.w800,
                            color:
                                pattern.isNotEmpty &&
                                    w.toLowerCase().contains(
                                      pattern.toLowerCase(),
                                    )
                                ? LqColors.warm
                                : LqColors.ink,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(e.meaning, style: lqText(15, color: LqColors.muted)),
                ],
              ),
            ),
          const SizedBox(height: 10),
          Text(
            'Build the sentence',
            style: lqText(16, weight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < examples.length; i++) _buildCheck(i, examples[i]),
        ] else if (widget.lesson.vocabObjects.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text('Words in this pattern', style: lqText(16, weight: FontWeight.w800)),
          const SizedBox(height: 8),
          for (final v in widget.lesson.vocabObjects.take(4))
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _Card(
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        v.word,
                        style: lqText(
                          18,
                          weight: FontWeight.w800,
                          color:
                              pattern.isNotEmpty &&
                                  v.word.toLowerCase().contains(
                                    pattern.toLowerCase(),
                                  )
                              ? LqColors.warm
                              : LqColors.ink,
                        ),
                      ),
                    ),
                    Text(v.meaning, style: lqText(15, color: LqColors.muted)),
                  ],
                ),
              ),
            ),
        ],
      ],
    );
    return Column(
      children: [
        Expanded(child: body),
        if (pending != null)
          Container(
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: LqColors.border)),
            ),
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: LqButton(
                label: 'Check',
                onPressed: ready ? () => _checkOne(pending!) : null,
              ),
            ),
          ),
      ],
    );
  }

  void _checkOne(int i) {
    final target = examplesFor(i);
    final built = _built[i] ?? const <String>[];
    setState(
      () => _result[i] =
          built.join(' ').toLowerCase() == target.join(' ').toLowerCase(),
    );
  }

  List<String> examplesFor(int i) => _targets[i] ?? const <String>[];
  final Map<int, List<String>> _targets = {};

  Widget _buildCheck(int i, CurriculumVocab e) {
    final target = e.word
        .trim()
        .split(RegExp(r'\s+'))
        .map((w) => w.replaceAll(RegExp(r'[.,!?]'), ''))
        .where((w) => w.isNotEmpty)
        .toList();
    final bank = [...target]
      ..sort((a, b) => b.toLowerCase().compareTo(a.toLowerCase()));
    if (bank.join(' ') == target.join(' ') && bank.length > 1) {
      final f = bank.removeAt(0);
      bank.add(f);
    }
    _targets[i] = target;
    final built = _built[i] ?? const <String>[];
    final res = _result[i];
    final used = <int>{};
    for (final b in built) {
      for (var k = 0; k < bank.length; k++) {
        if (bank[k] == b && !used.contains(k)) {
          used.add(k);
          break;
        }
      }
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: _Card(
        border: res == null
            ? null
            : (res ? LqColors.goldLip : LqColors.accent),
        fill: res == null
            ? null
            : (res ? LqColors.goldTint : LqColors.accentTint),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '“${e.meaning}”',
              style: lqText(15, weight: FontWeight.w700, color: LqColors.muted),
            ),
            const SizedBox(height: 6),
            Container(
              constraints: const BoxConstraints(minHeight: 40),
              padding: const EdgeInsets.only(bottom: 6),
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: LqColors.muted, width: 2),
                ),
              ),
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (var k = 0; k < built.length; k++)
                    LqChip(
                      text: built[k],
                      onTap: res == true
                          ? null
                          : () => setState(() {
                              _built[i] = [...built]..removeAt(k);
                              _result[i] = null;
                            }),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                for (var k = 0; k < bank.length; k++)
                  LqChip(
                    text: bank[k],
                    used: used.contains(k),
                    onTap: used.contains(k) || res == true
                        ? null
                        : () => setState(() {
                            _built[i] = [...built, bank[k]];
                            _result[i] = null;
                          }),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            if (res != null)
              Row(
                children: [
                  Icon(
                    res ? Icons.check_circle_rounded : Icons.cancel_rounded,
                    color: res ? LqColors.goldLip : LqColors.accent,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      res
                          ? 'Nice work!'
                          : 'Not quite. Correct order: ${target.join(' ')}',
                      style: lqText(15, weight: FontWeight.w800),
                    ),
                  ),
                  if (!res)
                    TextButton(
                      onPressed: () => setState(() {
                        _built[i] = [];
                        _result[i] = null;
                      }),
                      child: const Text('Try again'),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- stage 7

/// AI conversation: LingAI in character, with a clear role line.
class AuthenticAiStage extends StatelessWidget {
  const AuthenticAiStage({
    super.key,
    required this.lesson,
    required this.language,
  });
  final CurriculumLesson lesson;
  final String language;

  @override
  Widget build(BuildContext context) {
    final persona = (lesson.polieRoleplayPersona ?? '').trim();
    final scene = (lesson.polieRoleplayPrompt ?? lesson.objective ?? lesson.title)
        .trim();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      children: [
        const LqSectionTitle('AI conversation'),
        const SizedBox(height: 12),
        const Center(
          child: LingAiMascot(pose: LingAiMascotPose.welcome, size: 150),
        ),
        const SizedBox(height: 8),
        Text(
          'Practice with LingAI in character',
          textAlign: TextAlign.center,
          style: lqText(20, weight: FontWeight.w800),
        ),
        const SizedBox(height: 14),
        _Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.theater_comedy_outlined, color: LqColors.warm),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      persona.isEmpty
                          ? 'LingAI plays someone you meet'
                          : 'LingAI plays: $persona',
                      style: lqText(15, weight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Your goal: ${_cap(scene)}',
                style: lqText(15, color: LqColors.muted, height: 1.35),
              ),
              const SizedBox(height: 8),
              Text(
                'Reply in ${_cap(language)}. LingAI answers and gently corrects you.',
                style: lqText(14, color: LqColors.muted, height: 1.35),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        LqButton(
          label: 'Start conversation',
          icon: Icons.forum_outlined,
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => PolieWorkspaceScreen(
                sourceLanguage: 'English',
                targetLanguage: language,
                initialMode: PolieMode.roleplay,
                initialRoleplayScene:
                    lesson.polieRoleplayPrompt ?? lesson.objective,
                conversationOnly: false,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------- stage 8

/// Culture: scenic header, the note and one "Did you know?" question.
class AuthenticCultureStage extends StatefulWidget {
  const AuthenticCultureStage({
    super.key,
    required this.note,
    required this.language,
    this.vocab = const [],
  });
  final String note;
  final String language;
  final List<CurriculumVocab> vocab;

  @override
  State<AuthenticCultureStage> createState() => _AuthenticCultureStageState();
}

class _AuthenticCultureStageState extends State<AuthenticCultureStage> {
  String? _picked;

  @override
  Widget build(BuildContext context) {
    final note = widget.note.trim();
    final words = widget.vocab.where((v) => v.word.trim().isNotEmpty).toList();
    final mentioned = words.where((v) => note.contains(v.word.trim())).toList();
    final canAsk = words.length >= 2;
    final answer = mentioned.isNotEmpty
        ? mentioned.first.word
        : (words.isNotEmpty ? words.first.word : '');
    final question = mentioned.isNotEmpty
        ? 'Which phrase from this lesson appears in the note?'
        : 'Which of these phrases did you learn in this lesson?';
    final options = canAsk
        ? ([answer, ...words.where((v) => v.word != answer).take(2).map((v) => v.word)]
            ..sort((a, b) => a.compareTo(b)))
        : <String>[];
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      children: [
        LqScenicBanner(
          language: widget.language,
          height: 150,
          caption: 'Culture',
        ),
        const SizedBox(height: 14),
        const LqSectionTitle('Cultural intelligence'),
        const SizedBox(height: 10),
        _Card(child: Text(note, style: lqText(16, height: 1.45))),
        if (canAsk) ...[
          const SizedBox(height: 14),
          _Card(
            fill: LqColors.warmTint,
            border: LqColors.warm,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Did you know?',
                  style: lqText(13, weight: FontWeight.w800, color: LqColors.warm),
                ),
                const SizedBox(height: 4),
                Text(
                  question,
                  style: lqText(16, weight: FontWeight.w800),
                ),
                const SizedBox(height: 10),
                for (final o in options)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: LqTactile(
                      state: _picked == null
                          ? LqTileState.idle
                          : (o == answer
                                ? LqTileState.correct
                                : (_picked == o
                                      ? LqTileState.wrong
                                      : LqTileState.muted)),
                      onTap: _picked == null
                          ? () => setState(() => _picked = o)
                          : null,
                      child: Text(o, style: lqText(16, weight: FontWeight.w700)),
                    ),
                  ),
                if (_picked != null)
                  Text(
                    _picked == answer
                        ? 'Nice work!'
                        : 'Not quite. The answer is “$answer”.',
                    style: lqText(15, weight: FontWeight.w800),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 8),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => CultureMagazineScreenEnhanced(
                  initialFilterLanguage: widget.language,
                ),
              ),
            ),
            icon: const Icon(Icons.menu_book_outlined, size: 18),
            label: const Text('Read in Culture Magazine'),
            style: TextButton.styleFrom(foregroundColor: LqColors.accent),
          ),
        ),
      ],
    );
  }
}
