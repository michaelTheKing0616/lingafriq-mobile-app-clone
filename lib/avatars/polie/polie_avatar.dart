import 'package:lingafriq/widgets/lingai/lingai_character.dart';
import 'package:lingafriq/widgets/lingai/lingai_characters.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../director/avatar_director.dart';
import '../cast/cast_stage.dart';
import 'package:lingafriq/design/tokens.g.dart';

/// Polie Avatar Colors - Afro-futurist palette
class PolieAvatarColors {
  static const Color electricTeal = LingAfriqTokens.hexFF00D4AA;
  static const Color goldEmber = LingAfriqTokens.hexFFFFB800;
  static const Color royalAmethyst = LingAfriqTokens.hexFF9B59B6;
  static const Color cosmicBlue = LingAfriqTokens.hexFF3498DB;
  static const Color ancestralGold = LingAfriqTokens.hexFFD4AF37;
  static const Color deepSpace = LingAfriqTokens.hexFF1A1A2E;
  static const Color nebulaPurple = LingAfriqTokens.hexFF6B5B95;

  static const LinearGradient glowGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [electricTeal, cosmicBlue, royalAmethyst],
  );

  static const LinearGradient auraGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [LingAfriqTokens.hex4000D4AA, LingAfriqTokens.hex209B59B6, LingAfriqTokens.hex00000000],
  );
}

/// Polie Avatar Widget - Main AI companion avatar
class PolieAvatar extends StatefulWidget {
  final double size;
  final bool showAura;
  final bool showParticles;
  final bool interactive;
  final VoidCallback? onTap;
  final AvatarController? controller;

  const PolieAvatar({
    super.key,
    this.size = 200,
    this.showAura = false,
    this.showParticles = false,
    this.interactive = true,
    this.onTap,
    this.controller,
  });

  @override
  State<PolieAvatar> createState() => _PolieAvatarState();
}

class _PolieAvatarState extends State<PolieAvatar> {
  AvatarController? _controller;
  bool _isLoaded = false;

  @override
  void initState() {
    super.initState();

    _initializeController();
  }

  Future<void> _initializeController() async {
    if (widget.controller != null) {
      _controller = widget.controller;
    } else {
      _controller = await AvatarEngine().getController(AvatarType.polie);
    }

    if (mounted) {
      setState(() => _isLoaded = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.interactive ? _handleTap : null,
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Flat supporting disc replaces the former aura and particles.
            if (widget.showAura || widget.showParticles)
              Container(
                width: widget.size,
                height: widget.size,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFFFBEAE7),
                ),
              ),

            // Main avatar
            _buildAvatar(),

          ],
        ),
      ),
    );
  }

  Widget _buildAvatar() {
    if (!_isLoaded || _controller == null) {
      return SizedBox(
        width: widget.size,
        height: widget.size,
        child: const LingAiCharacter(pose: LingAiMascotPose.welcome),
      );
    }
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: CastStage(session: _controller!.session),
    );
  }

  void _handleTap() {
    HapticFeedback.lightImpact();
    _controller?.wave();
    widget.onTap?.call();
  }
}

/// Compact Polie avatar for inline use
class PolieAvatarCompact extends StatelessWidget {
  final double size;
  final AvatarController? controller;

  const PolieAvatarCompact({super.key, this.size = 48, this.controller});

  @override
  Widget build(BuildContext context) {
    return PolieAvatar(
      size: size,
      showAura: false,
      showParticles: false,
      interactive: false,
      controller: controller,
    );
  }
}

/// Polie speaking indicator
class PolieSpeakingIndicator extends StatefulWidget {
  final bool isSpeaking;
  final Color color;

  const PolieSpeakingIndicator({
    super.key,
    required this.isSpeaking,
    this.color = const Color(0xFFC7463A),
  });

  @override
  State<PolieSpeakingIndicator> createState() => _PolieSpeakingIndicatorState();
}

class _PolieSpeakingIndicatorState extends State<PolieSpeakingIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    if (widget.isSpeaking) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(PolieSpeakingIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isSpeaking != oldWidget.isSpeaking) {
      if (widget.isSpeaking) {
        _controller.repeat(reverse: true);
      } else {
        _controller.stop();
        _controller.value = 0;
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (index) {
            final delay = index * 0.15;
            final value = ((_controller.value + delay) % 1.0);
            final height = 4 + (value * 12);

            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 2),
              width: 4,
              height: height,
              decoration: BoxDecoration(
                color: widget.color,
                borderRadius: BorderRadius.circular(2),
              ),
            );
          }),
        );
      },
    );
  }
}
