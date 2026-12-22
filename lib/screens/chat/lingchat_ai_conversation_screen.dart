import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/providers/ai_chat_provider_groq.dart' show PolieMode;
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/screens/ai_chat/polie_workspace_screen.dart';
import 'package:lingafriq/utils/connectivity_helper.dart';
import 'package:lingafriq/utils/games_prefetch_language.dart';
import 'package:lingafriq/widgets/ai/ai_disclosure.dart';
import 'package:lingafriq/widgets/first_use_tip.dart';

/// Polie the learner opens from the tab, the menu, and AI chat.
///
/// Mode chips stay on the screen. Chat is one of those chips.
class LearnerPolieScreen extends ConsumerWidget {
  const LearnerPolieScreen({
    super.key,
    this.initialMode = PolieMode.tutor,
  });

  final PolieMode initialMode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FutureBuilder<String>(
      future: resolveLearnerTargetLanguage(ref),
      builder: (context, snapshot) {
        final l10n = l10nOf(context);
        if (snapshot.connectionState != ConnectionState.done) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 12),
                  Text(l10n.loading),
                ],
              ),
            ),
          );
        }
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(l10n.errorOccurred, textAlign: TextAlign.center),
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute<void>(
                            builder: (_) => LearnerPolieScreen(
                              initialMode: initialMode,
                            ),
                          ),
                        );
                      },
                      child: Text(l10n.tryAgain),
                    ),
                  ],
                ),
              ),
            ),
          );
        }
        final lang = (snapshot.data ?? 'Yoruba').trim();
        return FirstUseTipLauncher(
          tipId: FirstUseTipIds.polie,
          child: PolieWorkspaceScreen(
            sourceLanguage: 'English',
            targetLanguage: lang.isEmpty ? 'Yoruba' : lang,
            initialMode: initialMode,
          ),
        );
      },
    );
  }
}

/// Dedicated, private AI conversation surface for the Ling Chat product area.
///
/// Opens the consolidated Polie engine. This is the same tutor, not a second
/// chat model. Other routes still land here, so the screen stays registered.
class LingChatAiConversationScreen extends ConsumerStatefulWidget {
  const LingChatAiConversationScreen({super.key});

  @override
  ConsumerState<LingChatAiConversationScreen> createState() =>
      _LingChatAiConversationScreenState();
}

class _LingChatAiConversationScreenState
    extends ConsumerState<LingChatAiConversationScreen> {
  late Future<String> _languageFuture;
  bool _offline = false;

  @override
  void initState() {
    super.initState();
    _languageFuture = resolveLearnerTargetLanguage(ref);
    _refreshOffline();
  }

  Future<void> _refreshOffline() async {
    final online = await ConnectivityHelper.hasConnection();
    if (!mounted) return;
    setState(() => _offline = !online);
  }

  void _retryLanguage() {
    setState(() {
      _languageFuture = resolveLearnerTargetLanguage(ref);
    });
    _refreshOffline();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = l10nOf(context);
    return FutureBuilder<String>(
      future: _languageFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 12),
                  Text(l10n.loading),
                ],
              ),
            ),
          );
        }
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _offline ? l10n.homeOfflineTitle : l10n.errorOccurred,
                      textAlign: TextAlign.center,
                    ),
                    TextButton(
                      onPressed: _retryLanguage,
                      child: Text(l10n.tryAgain),
                    ),
                  ],
                ),
              ),
            ),
          );
        }
        final lang = (snapshot.data ?? 'Yoruba').trim();
        return Column(
          children: [
            const AiDisclosureBar(),
            Material(
              color: Theme.of(context).colorScheme.surface,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(l10n.gcPolieTitle),
                  ),
                ),
              ),
            ),
            if (_offline)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(l10n.homeOfflineTitle),
                ),
              ),
            Expanded(
              child: PolieWorkspaceScreen(
                sourceLanguage: 'English',
                targetLanguage: lang.isEmpty ? 'Yoruba' : lang,
                initialMode: PolieMode.conversation,
                conversationOnly: true,
              ),
            ),
          ],
        );
      },
    );
  }
}

Future<String> resolveLearnerTargetLanguage(WidgetRef ref) async {
  final user = ref.read(userProvider);
  final userLang = (user?.learningLanguage ?? '').trim();
  if (userLang.isNotEmpty) return userLang;

  final prefs = await SharedPreferences.getInstance();
  final slug = resolveGamesHubLanguageSync(prefs, fallback: 'yoruba');
  return displayTitleForGamesHubSlug(slug);
}
