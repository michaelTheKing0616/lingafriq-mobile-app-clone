import 'package:lingafriq/widgets/lingai/lingai_characters.dart';
import 'package:lingafriq/widgets/lingai/lingai_character.dart';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../director/avatar_director.dart';
import '../cast/cast_stage.dart';
import '../personality_system.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/design/tokens.g.dart';

/// Onboarding Avatar Widget - Animated guide for onboarding steps
///
/// Loads a Rive avatar if .riv assets exist; otherwise renders a polished
/// character portrait fallback with layered gradients, glow, and themed icons.
/// The entrance animation fires unconditionally so the widget is never invisible.
class OnboardingAvatarWidget extends StatefulWidget {
  final OnboardingStep step;
  final double size;
  final bool showDialogue;

  /// Name and title under the avatar; off where the avatar is clipped art.
  final bool showCaption;
  final String? dialogue;
  final bool animate;
  final VoidCallback? onDialogueComplete;

  const OnboardingAvatarWidget({
    super.key,
    required this.step,
    this.size = 180,
    this.showDialogue = false,
    this.showCaption = true,
    this.dialogue,
    this.animate = true,
    this.onDialogueComplete,
  });

  @override
  State<OnboardingAvatarWidget> createState() => _OnboardingAvatarWidgetState();
}

class _OnboardingAvatarWidgetState extends State<OnboardingAvatarWidget>
    with TickerProviderStateMixin {
  AvatarController? _controller;
  late AnimationController _entranceController;
  late AnimationController _floatController;
  late AnimationController _pulseController;
  bool _hasRiveArtboard = false;

  @override
  void initState() {
    super.initState();

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    );

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );

    _loadAvatar();
  }

  bool get _reduceMotion =>
      MediaQuery.maybeOf(context)?.disableAnimations ?? false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Honour the OS reduce-motion setting: idle loops stay still.
    if (_reduceMotion) {
      _floatController.stop();
      _pulseController.stop();
      _floatController.value = 0.5;
      _pulseController.value = 0;
    } else if (!_floatController.isAnimating) {
      _floatController.repeat(reverse: true);
      _pulseController.repeat(reverse: true);
    }
  }

  Future<void> _loadAvatar() async {
    try {
      _controller = await AvatarEngine().getOnboardingAvatar(widget.step);
      if (mounted) {
        setState(() => _hasRiveArtboard = _controller != null);
        if (!_reduceMotion) {
          widget.step == OnboardingStep.complete
              ? _controller?.celebrate()
              : _controller?.wave();
        }
        if (widget.showDialogue && widget.dialogue != null) {
          Future.delayed(const Duration(milliseconds: 500), () {
            if (mounted) _controller?.startSpeaking(text: widget.dialogue);
          });
        }
      }
    } catch (_) {
      // Rive load failed — fallback renders automatically
    }

    // CRITICAL: Always fire entrance animation so widget is never invisible
    if (mounted && widget.animate) {
      _reduceMotion
          ? _entranceController.value = 1
          : _entranceController.forward();
    }
  }

  @override
  void didUpdateWidget(OnboardingAvatarWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.step != widget.step) {
      _entranceController.reset();
      _loadAvatar();
    }
    if (oldWidget.dialogue != widget.dialogue && widget.dialogue != null) {
      _controller?.startSpeaking(text: widget.dialogue);
    }
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _floatController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final info = OnboardingAvatarInfo.getForStep(context, widget.step);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Avatar with floating animation
        AnimatedBuilder(
          animation: _floatController,
          builder: (context, child) {
            final offset = 5.0 * _floatController.value;
            return Transform.translate(
              offset: Offset(0, -offset),
              child: child,
            );
          },
          child: _buildAvatar(info),
        ),

        if (widget.showCaption) ...[
          const SizedBox(height: 16),

          // Character name
          Text(
            info.name,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: info.primaryColor,
            ),
          ).animate().fadeIn(delay: 300.ms),

          // Title
          Text(
            info.title,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
              fontStyle: FontStyle.italic,
            ),
          ).animate().fadeIn(delay: 400.ms),
        ],

        // Dialogue box
        if (widget.showDialogue && widget.dialogue != null) ...[
          const SizedBox(height: 20),
          _buildDialogueBox(info),
        ],
      ],
    );
  }

  // ─── Avatar (Rive or Fallback) ────────────────────────────────────────
  Widget _buildAvatar(OnboardingAvatarInfo info) {
    return SlideTransition(
      position: Tween<Offset>(begin: const Offset(0, 0.5), end: Offset.zero)
          .animate(
            CurvedAnimation(
              parent: _entranceController,
              curve: Curves.elasticOut,
            ),
          ),
      child: FadeTransition(
        opacity: _entranceController,
        child: SizedBox(
          width: widget.size,
          height: widget.size,
          child: _hasRiveArtboard
              ? _buildRiveAvatar(info)
              : _buildCharacterPortrait(info),
        ),
      ),
    );
  }

  Widget _buildRiveAvatar(OnboardingAvatarInfo info) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: info.primaryColor.withValues(alpha: 0.3),
            blurRadius: 20,
            spreadRadius: 5,
          ),
        ],
      ),
      child: CastStage(session: _controller!.session),
    );
  }

  /// Rich character portrait — multi-layer design:
  ///   1. Outer pulsing glow ring
  ///   2. Decorative dashed orbit
  ///   3. Gradient-filled circle
  ///   4. Character still at centre
  ///   5. Themed icon badge in bottom-right
  Widget _buildCharacterPortrait(OnboardingAvatarInfo info) {
    final innerSize = widget.size * 0.78;
    final badgeSize = widget.size * 0.28;

    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        final pulse = 0.92 + 0.08 * _pulseController.value;
        return Transform.scale(scale: pulse, child: child);
      },
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Outer glow ring
          Container(
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  info.primaryColor.withValues(alpha: 0.25),
                  info.primaryColor.withValues(alpha: 0.08),
                  Colors.transparent,
                ],
                stops: const [0.6, 0.85, 1.0],
              ),
            ),
          ),

          // Decorative ring
          CustomPaint(
            size: Size(widget.size * 0.92, widget.size * 0.92),
            painter: _OrbitRingPainter(
              color: info.primaryColor.withValues(alpha: 0.3),
              dotCount: 12,
            ),
          ),

          // Main circle with gradient
          Container(
            width: innerSize,
            height: innerSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  info.primaryColor,
                  info.secondaryColor,
                  info.secondaryColor.withValues(alpha: 0.85),
                ],
                stops: const [0.0, 0.6, 1.0],
              ),
              border: Border.all(
                color: Theme.of(
                  context,
                ).colorScheme.onPrimary.withValues(alpha: 0.35),
                width: 2.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: info.primaryColor.withValues(alpha: 0.45),
                  blurRadius: 24,
                  spreadRadius: 2,
                ),
                BoxShadow(
                  color: info.secondaryColor.withValues(alpha: 0.2),
                  blurRadius: 40,
                  spreadRadius: 8,
                ),
              ],
            ),
            // The character's own still, never an emoji stand-in.
            child: Center(
              child: LingAiCharacter(
                pose: LingAiMascotPose.welcome,
                width: innerSize,
                height: innerSize,
                decorative: true,
                errorBuilder: (_, _, _) =>
                    Center(child: Icon(info.icon, size: innerSize * 0.42)),
              ),
            ),
          ),

          // Inner highlight (top-left shine)
          Positioned(
            top: widget.size * 0.14,
            left: widget.size * 0.18,
            child: Container(
              width: innerSize * 0.22,
              height: innerSize * 0.15,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(100),
                gradient: LinearGradient(
                  colors: [
                    Theme.of(
                      context,
                    ).colorScheme.onPrimary.withValues(alpha: 0.45),
                    Theme.of(
                      context,
                    ).colorScheme.onPrimary.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),

          // Icon badge (bottom-right)
          Positioned(
            bottom: widget.size * 0.02,
            right: widget.size * 0.06,
            child: Container(
              width: badgeSize,
              height: badgeSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Theme.of(context).colorScheme.surface,
                border: Border.all(
                  color: info.primaryColor.withValues(alpha: 0.5),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.15),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(
                info.icon,
                size: badgeSize * 0.55,
                color: info.primaryColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Dialogue Box ─────────────────────────────────────────────────────
  Widget _buildDialogueBox(OnboardingAvatarInfo info) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 300),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: info.primaryColor.withValues(alpha: 0.3),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          _TypewriterText(
            text: widget.dialogue!,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[800],
              height: 1.5,
            ),
            onComplete: widget.onDialogueComplete,
          ),
        ],
      ),
    ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.2, end: 0);
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// Decorative orbit-ring painter
// ═══════════════════════════════════════════════════════════════════════════
class _OrbitRingPainter extends CustomPainter {
  final Color color;
  final int dotCount;

  _OrbitRingPainter({required this.color, this.dotCount = 12});

  @override
  void paint(Canvas canvas, Size size) {
    final centre = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Dashed ring
    final ringPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawCircle(centre, radius, ringPaint);

    // Small dots around the ring
    final dotPaint = Paint()..color = color;
    for (var i = 0; i < dotCount; i++) {
      final angle = (2 * pi * i) / dotCount;
      final dx = centre.dx + radius * cos(angle);
      final dy = centre.dy + radius * sin(angle);
      canvas.drawCircle(Offset(dx, dy), 2.5, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ═══════════════════════════════════════════════════════════════════════════
// Typewriter text animation
// ═══════════════════════════════════════════════════════════════════════════
class _TypewriterText extends StatefulWidget {
  final String text;
  final TextStyle? style;
  final VoidCallback? onComplete;

  const _TypewriterText({required this.text, this.style, this.onComplete});

  @override
  State<_TypewriterText> createState() => _TypewriterTextState();
}

class _TypewriterTextState extends State<_TypewriterText> {
  String _displayedText = '';
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _startTyping();
  }

  @override
  void didUpdateWidget(_TypewriterText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) {
      _displayedText = '';
      _currentIndex = 0;
      _startTyping();
    }
  }

  void _startTyping() {
    Future.doWhile(() async {
      if (_currentIndex >= widget.text.length) {
        widget.onComplete?.call();
        return false;
      }
      await Future.delayed(const Duration(milliseconds: 30));
      if (mounted) {
        setState(() {
          _displayedText = widget.text.substring(0, _currentIndex + 1);
          _currentIndex++;
        });
      }
      return mounted && _currentIndex < widget.text.length;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      _displayedText,
      style: widget.style,
      textAlign: TextAlign.center,
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// Onboarding avatar info — per-step character data
// ═══════════════════════════════════════════════════════════════════════════
class OnboardingAvatarInfo {
  final OnboardingStep step;
  final String name;
  final String title;
  final Color primaryColor;
  final Color secondaryColor;
  final IconData icon;

  /// Rich emoji representing the character visually
  final String characterEmoji;
  final List<String> defaultDialogues;

  const OnboardingAvatarInfo({
    required this.step,
    required this.name,
    required this.title,
    required this.primaryColor,
    required this.secondaryColor,
    required this.icon,
    required this.characterEmoji,
    this.defaultDialogues = const [],
  });

  static Map<OnboardingStep, OnboardingAvatarInfo> _info(BuildContext context) => {
    OnboardingStep.welcome: OnboardingAvatarInfo(
      step: OnboardingStep.welcome,
      name: l10nOf(context).onboardingPaLingafriq,
      title: l10nOf(context).onboardingVillageElder,
      primaryColor: LingAfriqTokens.hexFFD4AF37,
      secondaryColor: LingAfriqTokens.hexFFA67C00,
      icon: Icons.elderly,
      characterEmoji: '👴🏿',
      defaultDialogues: [
        l10nOf(context).onboardingWelcomeYoungOneToOurVillage,
        l10nOf(context).onboardingIAmPaLingafriqGuardianOf,
        l10nOf(context).onboardingYourJourneyToConnectWithYour,
      ],
    ),
    OnboardingStep.languageSelection: OnboardingAvatarInfo(
      step: OnboardingStep.languageSelection,
      name: 'Adisa',
      title: l10nOf(context).onboardingTheWeaver,
      primaryColor: LingAfriqTokens.hexFF00D4AA,
      secondaryColor: LingAfriqTokens.hexFF00A88A,
      icon: Icons.language,
      characterEmoji: '🧑🏿‍🎨',
      defaultDialogues: [
        l10nOf(context).onboardingIAmAdisaWeaverOfWords,
        l10nOf(context).onboardingEachLanguageIsAThreadIn,
        l10nOf(context).onboardingWhichThreadShallWeWeaveInto,
      ],
    ),
    OnboardingStep.goals: OnboardingAvatarInfo(
      step: OnboardingStep.goals,
      name: 'Zuri',
      title: l10nOf(context).onboardingThePathfinder,
      primaryColor: LingAfriqTokens.hexFF9B59B6,
      secondaryColor: LingAfriqTokens.hexFF7D3C98,
      icon: Icons.explore,
      characterEmoji: '🧭',
      defaultDialogues: [
        l10nOf(context).onboardingGreetingsTravelerIAmZuriYour,
        l10nOf(context).onboardingEveryGreatJourneyNeedsADestination,
        l10nOf(context).onboardingWhatBringsYouToLearnThis,
      ],
    ),
    OnboardingStep.schedule: OnboardingAvatarInfo(
      step: OnboardingStep.schedule,
      name: 'Kofi',
      title: l10nOf(context).onboardingTheTimekeeper,
      primaryColor: LingAfriqTokens.hexFF3498DB,
      secondaryColor: LingAfriqTokens.hexFF2980B9,
      icon: Icons.schedule,
      characterEmoji: '⏳',
      defaultDialogues: [
        l10nOf(context).onboardingIAmKofiKeeperOfTime,
        l10nOf(context).onboardingConsistencyIsTheHeartbeatOfLearning,
        l10nOf(context).onboardingHowMuchTimeCanYouDedicate,
      ],
    ),
    OnboardingStep.story: OnboardingAvatarInfo(
      step: OnboardingStep.story,
      name: 'Amara',
      title: l10nOf(context).onboardingTheGriot,
      primaryColor: LingAfriqTokens.hexFFE74C3C,
      secondaryColor: LingAfriqTokens.hexFFC0392B,
      icon: Icons.auto_stories,
      characterEmoji: '📖',
      defaultDialogues: [
        l10nOf(context).onboardingAhANewStudentIAm,
        l10nOf(context).onboardingLetMeTellYouTheStory,
        l10nOf(context).onboardingForInEveryWordLiesThe,
      ],
    ),
    OnboardingStep.learningStyle: OnboardingAvatarInfo(
      step: OnboardingStep.learningStyle,
      name: 'Nuru',
      title: l10nOf(context).onboardingTheRhythmMaster,
      primaryColor: LingAfriqTokens.hexFFFF6B35,
      secondaryColor: LingAfriqTokens.hexFFE85D26,
      icon: Icons.music_note_rounded,
      characterEmoji: '🥁',
      defaultDialogues: [
        l10nOf(context).onboardingLanguageIsMusicTraveler,
        l10nOf(context).onboardingEachSoulDancesDifferentlyToThe,
        l10nOf(context).onboardingHowDoesYourSpiritBestReceive,
      ],
    ),
    OnboardingStep.profile: OnboardingAvatarInfo(
      step: OnboardingStep.profile,
      name: l10nOf(context).onboardingPaLingafriq,
      title: l10nOf(context).onboardingVillageElder,
      primaryColor: LingAfriqTokens.hexFFD4AF37,
      secondaryColor: LingAfriqTokens.hexFFA67C00,
      icon: Icons.person_add_rounded,
      characterEmoji: '🪪',
      defaultDialogues: [
        l10nOf(context).onboardingNowItIsTimeForYour,
        l10nOf(context).onboardingEveryVillagerMustHaveAName,
        l10nOf(context).onboardingChooseWiselyItWillBeKnown,
      ],
    ),
    OnboardingStep.complete: OnboardingAvatarInfo(
      step: OnboardingStep.complete,
      name: l10nOf(context).onboardingPaLingafriq,
      title: l10nOf(context).onboardingVillageElder,
      primaryColor: LingAfriqTokens.hexFFD4AF37,
      secondaryColor: LingAfriqTokens.hexFFA67C00,
      icon: Icons.celebration,
      characterEmoji: '🎉',
      defaultDialogues: [
        'You are now part of our village!',
        l10nOf(context).onboardingMayYourJourneyBeFilledWith,
        l10nOf(context).onboardingTheAncestorsSmileUponYourDedication,
      ],
    ),
  };

  static OnboardingAvatarInfo getForStep(BuildContext context, OnboardingStep step) {
    return _info(context)[step]!;
  }

  String getRandomDialogue() {
    if (defaultDialogues.isEmpty) return '';
    final index =
        DateTime.now().millisecondsSinceEpoch % defaultDialogues.length;
    return defaultDialogues[index];
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// Onboarding avatar sequence controller
// ═══════════════════════════════════════════════════════════════════════════
class OnboardingAvatarSequence {
  final List<OnboardingStep> steps;
  int _currentIndex = 0;

  OnboardingAvatarSequence({
    this.steps = const [
      OnboardingStep.welcome,
      OnboardingStep.languageSelection,
      OnboardingStep.goals,
      OnboardingStep.schedule,
      OnboardingStep.story,
      OnboardingStep.complete,
    ],
  });

  OnboardingStep get currentStep => steps[_currentIndex];
  bool get isFirst => _currentIndex == 0;
  bool get isLast => _currentIndex == steps.length - 1;
  int get currentIndex => _currentIndex;
  int get totalSteps => steps.length;

  void next() {
    if (!isLast) _currentIndex++;
  }

  void previous() {
    if (!isFirst) _currentIndex--;
  }

  void goTo(int index) {
    if (index >= 0 && index < steps.length) _currentIndex = index;
  }

  void reset() => _currentIndex = 0;
}
