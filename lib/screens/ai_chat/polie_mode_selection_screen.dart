import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/providers/ai_chat_provider_groq.dart';
import 'package:lingafriq/providers/tab_scaffold_provider.dart';
import 'package:lingafriq/screens/ai_chat/ai_chat_language_setup_screen.dart';
import 'package:lingafriq/theme/lingafriq_fonts.dart';
import 'package:lingafriq/widgets/ai/ai_disclosure.dart';
import 'package:lingafriq/widgets/animations/smooth_transitions.dart';
import 'package:lingafriq/widgets/error_boundary.dart';
import 'package:lingafriq/widgets/lingai/lingai_characters.dart';

Widget _polieLeadingControl(
  BuildContext context,
  WidgetRef ref,
  Color textPrimary,
  VoidCallback? onBack,
) {
  final canPop = Navigator.of(context).canPop();
  if (canPop || onBack != null) {
    return Semantics(
      label: 'Back',
      button: true,
      child: IconButton(
        icon: Icon(Icons.arrow_back_rounded, color: textPrimary),
        onPressed: () {
          HapticFeedback.lightImpact();
          if (onBack != null) {
            onBack();
          } else {
            Navigator.of(context).maybePop();
          }
        },
      ),
    );
  }
  return Semantics(
    label: 'Open navigation menu',
    button: true,
    child: IconButton(
      icon: Icon(Icons.menu_rounded, color: textPrimary),
      onPressed: () {
        HapticFeedback.lightImpact();
        ref.read(scaffoldKeyProvider).currentState?.openDrawer();
      },
    ),
  );
}

/// LingAI mode picker — unified calm surface with all 6 modes including
/// Conversation.
class PolieModeSelectionScreen extends ConsumerWidget {
  final VoidCallback? onBack;

  const PolieModeSelectionScreen({super.key, this.onBack});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ErrorBoundary(
      errorMessage: 'LingAI could not load. Please try again.',
      onRetry: () {},
      child: _buildContent(context, ref),
    );
  }

  Widget _buildContent(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final modes = <_ModeCardData>[
      const _ModeCardData(
        title: 'Conversation',
        description: 'Chat freely with LingAI in your chosen languages.',
        icon: Icons.forum_outlined,
        mode: PolieMode.conversation,
      ),
      const _ModeCardData(
        title: 'Translation',
        description: 'Translate phrases with cultural notes and tone.',
        icon: Icons.translate_rounded,
        mode: PolieMode.translation,
      ),
      const _ModeCardData(
        title: 'Tutor',
        description: 'Guided lessons with examples and practice checks.',
        icon: Icons.menu_book_rounded,
        mode: PolieMode.tutor,
      ),
      const _ModeCardData(
        title: 'Roleplay',
        description: 'Practice real scenes with local cast characters.',
        icon: Icons.record_voice_over_rounded,
        mode: PolieMode.roleplay,
      ),
      const _ModeCardData(
        title: 'Vocabulary',
        description: 'Build recall and save learned words to your dictionary.',
        icon: Icons.style_outlined,
        mode: PolieMode.vocab,
      ),
      const _ModeCardData(
        title: 'Review',
        description: 'Practice due cards and check honest progress insights.',
        icon: Icons.replay_rounded,
        mode: PolieMode.review,
      ),
    ];

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        backgroundColor: cs.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: _polieLeadingControl(context, ref, cs.onSurface, onBack),
        title: Text(
          'LingAI',
          style: TextStyle(
            fontFamily: LingAfriqFonts.display,
            fontWeight: FontWeight.w700,
            color: cs.onSurface,
          ),
        ),
        actions: [AiDisclosureInfoButton(color: cs.onSurfaceVariant)],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cs.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: cs.outlineVariant),
              ),
              child: Row(
                children: [
                  const LingAiGuideAvatar(size: 48),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Choose a mode',
                          style: TextStyle(
                            fontFamily: LingAfriqFonts.display,
                            fontWeight: FontWeight.w700,
                            fontSize: 17,
                            color: cs.onSurface,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Practice speaking, translating, reading, and reviewing with LingAI.',
                          style: LingAfriqFonts.roleStyle(
                            color: cs.onSurfaceVariant,
                            fontSize: 13.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            for (final data in modes) ...[
              _ModeTile(
                data: data,
                onTap: () => _navigateToMode(context, ref, data.mode),
              ),
              const SizedBox(height: 10),
            ],
          ],
        ),
      ),
    );
  }

  void _navigateToMode(BuildContext context, WidgetRef ref, PolieMode mode) {
    HapticFeedback.selectionClick();
    Navigator.push(
      context,
      SmoothPageRoute(
        child: AiChatLanguageSetupScreen(initialMode: mode),
      ),
    );
  }
}

class _ModeTile extends StatelessWidget {
  const _ModeTile({required this.data, required this.onTap});
  final _ModeCardData data;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: cs.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: cs.outlineVariant),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: cs.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(data.icon, color: cs.onPrimaryContainer, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data.title,
                      style: TextStyle(
                        fontFamily: LingAfriqFonts.display,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                        color: cs.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      data.description,
                      style: LingAfriqFonts.roleStyle(
                        color: cs.onSurfaceVariant,
                        fontSize: 13.5,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: cs.onSurfaceVariant,
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModeCardData {
  final String title;
  final String description;
  final IconData icon;
  final PolieMode mode;

  const _ModeCardData({
    required this.title,
    required this.description,
    required this.icon,
    required this.mode,
  });
}
