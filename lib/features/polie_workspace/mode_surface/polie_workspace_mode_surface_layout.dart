import 'package:flutter/material.dart';
import 'package:lingafriq/features/polie_workspace/polie_workspace_providers.dart';
import 'package:lingafriq/screens/ai_chat/polie_workspace_shared.dart';
import 'package:lingafriq/theme/lingafriq_fonts.dart';
import 'package:lingafriq/widgets/lingai/lingai_upgrade_widgets.dart';

class PolieModeSurfaceLayout {
  PolieModeSurfaceLayout(this.context, this.theme, this.mode);
  final BuildContext context;
  final ModeTheme theme;
  final PolieMode mode;
  late final double screenWidth = MediaQuery.sizeOf(context).width;
  late final bool isPhone = screenWidth < 700;
  late final bool isTinyPhone = screenWidth < 390;
  late final double basePad = isTinyPhone ? 12.0 : 16.0;
  late final TextStyle bodyStyle = LingAfriqFonts.roleStyle(
    color: theme.body,
    fontSize: 14,
  );
  late final TextStyle monoStyle = LingAfriqFonts.roleStyle(
    color: theme.title,
    fontSize: 13.5,
  );

  Widget card(Widget child, {Color? color}) => Container(
    decoration: BoxDecoration(
      color: color ?? LingAiPalette.cardBg(context),
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: LingAiPalette.hairline(context)),
    ),
    child: child,
  );

  Widget errorBanner(String? modeError) {
    if (modeError == null) return const SizedBox.shrink();
    final cs = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cs.errorContainer,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cs.error.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.error_outline_rounded,
            color: cs.onErrorContainer,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              modeError,
              style: LingAfriqFonts.roleStyle(
                color: cs.onErrorContainer,
                fontSize: 13.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Developer-style mode intro banners are retired in the LingAI redesign.
  static const modeDescriptions = <PolieMode, String>{};

  static const modeIcons = <PolieMode, String>{
    PolieMode.translation: '',
    PolieMode.tutor: '',
    PolieMode.roleplay: '',
    PolieMode.conversation: '',
    PolieMode.vocab: '',
    PolieMode.review: '',
  };

  Widget introBanner({
    required Set<String> introDismissed,
    required void Function(String) onDismissIntro,
  }) => const SizedBox.shrink();
}
