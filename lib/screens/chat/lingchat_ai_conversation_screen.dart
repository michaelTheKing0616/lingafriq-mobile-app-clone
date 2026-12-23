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

/// Honest Retry label for a failed LingChat / Polie language load.
const String kLingChatLanguageRetry = 'Retry';

/// Test hook: stored learner language without reading profile or prefs.
typedef LearnerTargetLanguageLoader = Future<String?> Function();

/// Polie the learner opens from the tab, the menu, and AI chat.
///
/// Mode chips stay on the screen. Chat is one of those chips.
class LearnerPolieScreen extends ConsumerStatefulWidget {
  const LearnerPolieScreen({
    super.key,
    this.initialMode = PolieMode.tutor,
    this.loadLanguage,
  });

  final PolieMode initialMode;
  final LearnerTargetLanguageLoader? loadLanguage;

  @override
  ConsumerState<LearnerPolieScreen> createState() => _LearnerPolieScreenState();
}

class _LearnerPolieScreenState extends ConsumerState<LearnerPolieScreen> {
  late Future<String?> _languageFuture;

  @override
  void initState() {
    super.initState();
    _languageFuture = _loadLanguage();
  }

  Future<String?> _loadLanguage() {
    final LearnerTargetLanguageLoader? injected = widget.loadLanguage;
    if (injected != null) return injected();
    return resolveLearnerTargetLanguage(ref);
  }

  void _retryLanguage() {
    setState(() {
      _languageFuture = _loadLanguage();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String?>(
      future: _languageFuture,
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
          return _LanguageLoadFailed(onRetry: _retryLanguage);
        }
        final String lang = (snapshot.data ?? '').trim();
        if (lang.isEmpty) {
          return const _LanguageUnavailable();
        }
        return FirstUseTipLauncher(
          tipId: FirstUseTipIds.polie,
          child: PolieWorkspaceScreen(
            sourceLanguage: 'English',
            targetLanguage: lang,
            initialMode: widget.initialMode,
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
  const LingChatAiConversationScreen({super.key, this.loadLanguage});

  final LearnerTargetLanguageLoader? loadLanguage;

  @override
  ConsumerState<LingChatAiConversationScreen> createState() =>
      _LingChatAiConversationScreenState();
}

class _LingChatAiConversationScreenState
    extends ConsumerState<LingChatAiConversationScreen> {
  late Future<String?> _languageFuture;
  bool _offline = false;

  @override
  void initState() {
    super.initState();
    _languageFuture = _loadLanguage();
    _refreshOffline();
  }

  Future<String?> _loadLanguage() {
    final LearnerTargetLanguageLoader? injected = widget.loadLanguage;
    if (injected != null) return injected();
    return resolveLearnerTargetLanguage(ref);
  }

  Future<void> _refreshOffline() async {
    final online = await ConnectivityHelper.hasConnection();
    if (!mounted) return;
    setState(() => _offline = !online);
  }

  void _retryLanguage() {
    setState(() {
      _languageFuture = _loadLanguage();
    });
    _refreshOffline();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = l10nOf(context);
    return FutureBuilder<String?>(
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
          return _LanguageLoadFailed(
            message: _offline ? l10n.homeOfflineTitle : l10n.errorOccurred,
            onRetry: _retryLanguage,
          );
        }
        final String lang = (snapshot.data ?? '').trim();
        if (lang.isEmpty) {
          return const _LanguageUnavailable();
        }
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
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(l10n.homeOfflineTitle),
                ),
              ),
            Expanded(
              child: PolieWorkspaceScreen(
                sourceLanguage: 'English',
                targetLanguage: lang,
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

class _LanguageUnavailable extends StatelessWidget {
  const _LanguageUnavailable();

  @override
  Widget build(BuildContext context) {
    final l10n = l10nOf(context);
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(l10n.commonStateUnavailable, textAlign: TextAlign.center),
        ),
      ),
    );
  }
}

class _LanguageLoadFailed extends StatelessWidget {
  const _LanguageLoadFailed({required this.onRetry, this.message});

  final VoidCallback onRetry;
  final String? message;

  @override
  Widget build(BuildContext context) {
    final l10n = l10nOf(context);
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(message ?? l10n.errorOccurred, textAlign: TextAlign.center),
              TextButton(
                onPressed: onRetry,
                child: const Text(kLingChatLanguageRetry),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Stored learner target language for LingChat and Learner Polie.
///
/// Reads the profile [learningLanguage], then SharedPreferences
/// `learning_language`. Returns null when none is stored or the stored value
/// is blank. Does not invent Yoruba.
Future<String?> resolveLearnerTargetLanguage(WidgetRef ref) async {
  final String userLang = (ref.read(userProvider)?.learningLanguage ?? '')
      .trim();
  if (userLang.isNotEmpty) {
    return polieLabelForStoredLearnerLanguage(userLang);
  }

  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final String stored = (prefs.getString('learning_language') ?? '').trim();
  if (stored.isEmpty) return null;
  return polieLabelForStoredLearnerLanguage(stored);
}

/// Display label for a stored learner language. Known ISO codes and slugs map
/// to the Polie display name. Unknown stored values stay as stored.
String polieLabelForStoredLearnerLanguage(String stored) {
  final String trimmed = stored.trim();
  final String? slug = learningLanguageSlug(trimmed);
  if (slug != null && kGamesHubLanguageSlugs.contains(slug)) {
    return displayTitleForGamesHubSlug(slug);
  }
  return trimmed;
}
