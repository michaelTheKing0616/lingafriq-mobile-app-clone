import 'package:lingafriq/widgets/lingai/lingai_characters.dart';
import 'package:lingafriq/widgets/lingai/lingai_character.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../director/avatar_director.dart';
import '../cast/cast_stage.dart';
import '../personality_system.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/design/tokens.g.dart';

/// Onboarding Avatar Widget - Animated guide for onboarding steps
///
/// Renders the shared LingAI character, including while its session loads.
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
      _floatController.value = 0.5;
    } else if (!_floatController.isAnimating) {
      _floatController.repeat(reverse: true);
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
    // Flat version of the full circle behind LingAI; no glow.
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: info.primaryColor.withValues(alpha: 0.3),
      ),
      child: CastStage(session: _controller!.session),
    );
  }

  /// LingAI portrait on a flat, warm disc while the session loads.
  Widget _buildCharacterPortrait(OnboardingAvatarInfo info) {
    final innerSize = widget.size * 0.78;
    final badgeSize = widget.size * 0.28;

    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: innerSize,
          height: innerSize,
          padding: EdgeInsets.all(innerSize * 0.05),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFFFBEAE7),
            border: Border.all(color: const Color(0xFFE8D5CF)),
          ),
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
        Positioned(
          bottom: widget.size * 0.02,
          right: widget.size * 0.06,
          child: Container(
            width: badgeSize,
            height: badgeSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Theme.of(context).colorScheme.surface,
              border: Border.all(color: const Color(0xFFC7463A), width: 1.5),
            ),
            child: Icon(
              info.icon,
              size: badgeSize * 0.55,
              color: const Color(0xFFAD3328),
            ),
          ),
        ),
      ],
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
