import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/navigation/stored_learner_language.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/screens/persona_missions/persona_mission_setup_screen.dart';
import 'package:lingafriq/services/content/persona_mission_service.dart';
import 'package:lingafriq/utils/connectivity_helper.dart';
import 'package:lingafriq/utils/games_prefetch_language.dart';
import 'package:lingafriq/utils/pan_african_design_system.dart';
import 'package:lingafriq/widgets/ai/ai_disclosure.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';

/// Test hook: stored learner language without reading profile or prefs.
typedef PersonaMissionsLanguageLoader = Future<String?> Function();

/// Missions catalog key for a stored or explicit language.
///
/// Maps ISO codes such as `yo` to the slug used in `persona_missions.json`.
/// Missing or blank values stay unlabeled. Does not invent Yoruba.
String? personaMissionsLanguageKey(String? raw) {
  final String? honest = honestLearnerLanguage(raw);
  if (honest == null) return null;
  return learningLanguageSlug(honest);
}

/// Stored learner language for the persona missions hub.
///
/// Reads the profile [learningLanguage], then SharedPreferences
/// `learning_language`. Returns null when none is stored or the stored value
/// is blank. Does not invent Yoruba.
Future<String?> resolvePersonaMissionsStoredLanguage(WidgetRef ref) async {
  final String? profile = honestLearnerLanguage(
    ref.read(userProvider)?.learningLanguage,
  );
  if (profile != null) return profile;

  final SharedPreferences prefs = await SharedPreferences.getInstance();
  return honestLearnerLanguage(prefs.getString('learning_language'));
}

/// Hub for blueprint §42 persona narrative missions.
class PersonaMissionsHubScreen extends ConsumerStatefulWidget {
  const PersonaMissionsHubScreen({
    super.key,
    this.initialLanguage,
    this.loadLanguage,
  });

  /// When opened from Curriculum, use the selected study language.
  final String? initialLanguage;

  /// Test seam. Production uses [resolvePersonaMissionsStoredLanguage].
  final PersonaMissionsLanguageLoader? loadLanguage;

  @override
  ConsumerState<PersonaMissionsHubScreen> createState() =>
      _PersonaMissionsHubScreenState();
}

class _PersonaMissionsHubScreenState
    extends ConsumerState<PersonaMissionsHubScreen> {
  bool _offline = false;
  Future<String?>? _storedLanguageFuture;

  @override
  void initState() {
    super.initState();
    _refreshOffline();
    if (honestLearnerLanguage(widget.initialLanguage) == null) {
      _storedLanguageFuture = _loadStoredLanguage();
    }
  }

  Future<String?> _loadStoredLanguage() {
    final PersonaMissionsLanguageLoader? injected = widget.loadLanguage;
    if (injected != null) return injected();
    return resolvePersonaMissionsStoredLanguage(ref);
  }

  void _retryStoredLanguage() {
    setState(() {
      _storedLanguageFuture = _loadStoredLanguage();
    });
    _refreshOffline();
  }

  Future<void> _refreshOffline() async {
    final online = await ConnectivityHelper.hasConnection();
    if (!mounted) return;
    setState(() => _offline = !online);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = l10nOf(context);
    final String? explicit = honestLearnerLanguage(widget.initialLanguage);
    final String? profile = honestLearnerLanguage(
      ref.watch(userProvider)?.learningLanguage,
    );
    final String? resolvedLanguage = explicit ?? profile;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Persona Missions'),
        backgroundColor: ModernGriotColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          const AiDisclosureBar(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(l10n.persona_ai_disclosure),
            ),
          ),
          if (_offline)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(l10n.homeOfflineTitle),
            ),
          Expanded(
            child: resolvedLanguage != null
                ? _missionsForLanguage(resolvedLanguage)
                : FutureBuilder<String?>(
                    future: _storedLanguageFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState != ConnectionState.done) {
                        return Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const CircularProgressIndicator(),
                              const SizedBox(height: 12),
                              Text(l10n.loading),
                            ],
                          ),
                        );
                      }
                      if (snapshot.hasError) {
                        return _retryPane(
                          message: _offline
                              ? l10n.homeOfflineTitle
                              : l10n.errorOccurred,
                          onRetry: _retryStoredLanguage,
                        );
                      }
                      final String? stored = honestLearnerLanguage(
                        snapshot.data,
                      );
                      if (stored == null) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Text(
                              l10n.commonStateUnavailable,
                              textAlign: TextAlign.center,
                            ),
                          ),
                        );
                      }
                      return _missionsForLanguage(stored);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _missionsForLanguage(String rawLanguage) {
    final String? lang = personaMissionsLanguageKey(rawLanguage);
    if (lang == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            l10nOf(context).commonStateUnavailable,
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    final missionsAsync = ref.watch(personaMissionsForLanguageProvider(lang));
    final l10n = l10nOf(context);

    return missionsAsync.when(
      data: (missions) {
        if (missions.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'No missions for your language yet. Try Yoruba, Hausa, Swahili, or Pidgin.',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: missions.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final m = missions[index];
            return Card(
              elevation: 0,
              color: PanAfricanColors.surfaceLight,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: ModernGriotColors.primary.withValues(alpha: 0.2),
                ),
              ),
              child: ListTile(
                title: Text(
                  m.personaTitle,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  '${m.historicalSetting}\n${m.steps.length} steps · ${m.culturalFocus.join(', ')}',
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => PersonaMissionSetupScreen(mission: m),
                    ),
                  );
                },
              ),
            );
          },
        );
      },
      loading: () => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 12),
            Text(l10n.loading),
          ],
        ),
      ),
      error: (e, _) => _retryPane(
        message: _offline ? l10n.homeOfflineTitle : l10n.persona_error_retry,
        onRetry: () {
          ref.invalidate(personaMissionsForLanguageProvider(lang));
          _refreshOffline();
        },
      ),
    );
  }

  Widget _retryPane({required String message, required VoidCallback onRetry}) {
    final l10n = l10nOf(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            TextButton(onPressed: onRetry, child: Text(l10n.lessonRetry)),
          ],
        ),
      ),
    );
  }
}
