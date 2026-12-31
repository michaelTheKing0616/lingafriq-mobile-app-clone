import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:lingafriq/widgets/lingai/lingai_character.dart';

import '../a11y/avatar_semantics.dart';
import 'cast_session.dart';

/// Compatibility wrapper for cast sessions; all artwork comes from LingAI.
class CastStage extends StatefulWidget {
  const CastStage({
    super.key,
    required this.session,
    this.artboard = 'Character',
    this.onTap,
    this.useStill = true,
  });

  final CastSession session;
  final String artboard;
  final VoidCallback? onTap;
  final bool useStill;

  /// Presets with a bundled still at `assets/images/cast_still_<preset>.png`.
  static const stillPresets = [
    'PaLingAfriq',
    'Adisa',
    'Zuri',
    'Learner',
    'Kofi',
    'Amara',
  ];

  @override
  State<CastStage> createState() => _CastStageState();
}

class _CastStageState extends State<CastStage> {
  @override
  void initState() {
    super.initState();
    widget.session.addListener(_onSession);
    widget.session.onTapped = widget.onTap;
  }

  void _onSession() {
    if (!mounted) return;
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() {});
      });
      return;
    }
    setState(() {});
  }

  @override
  void didUpdateWidget(CastStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.session != widget.session ||
        oldWidget.onTap != widget.onTap) {
      oldWidget.session.onTapped = null;
      oldWidget.session.removeListener(_onSession);
      widget.session.addListener(_onSession);
      widget.session.onTapped = widget.onTap;
    }
  }

  @override
  void dispose() {
    widget.session.removeListener(_onSession);
    widget.session.onTapped = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pose = widget.session.pose;
    Widget child = LingAiCharacter.forState(
      activity: widget.session.gesture == 'wave' ? 'waving' : pose.activity,
      expression: pose.expression,
      decorative: true,
      reducedMotion: pose.reducedMotion,
      speechLevel: pose.jawOpen,
      gestureSerial: widget.session.gestureSerial,
    );
    if (widget.onTap != null) {
      child = GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: child,
      );
    }
    return AvatarCastSemantics(session: widget.session, child: child);
  }
}

/// Character chip drawn at 32, 48, or 64 px.
class CastChip extends StatelessWidget {
  const CastChip({super.key, required this.session, required this.size})
    : assert(size == 32 || size == 48 || size == 64);

  final CastSession session;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CastStage(session: session, artboard: 'CharacterChip'),
    );
  }
}
