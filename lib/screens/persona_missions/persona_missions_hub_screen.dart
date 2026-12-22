import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/services/content/persona_mission_service.dart';
import 'package:lingafriq/services/curriculum_service.dart';
import 'package:lingafriq/screens/persona_missions/persona_mission_setup_screen.dart';
import 'package:lingafriq/utils/connectivity_helper.dart';
import 'package:lingafriq/utils/pan_african_design_system.dart';
import 'package:lingafriq/widgets/ai/ai_disclosure.dart';

/// Hub for blueprint §42 persona narrative missions.
class PersonaMissionsHubScreen extends ConsumerStatefulWidget {
  const PersonaMissionsHubScreen({super.key, this.initialLanguage});

  /// When opened from Curriculum, use the selected study language.
  final String? initialLanguage;

  @override
  ConsumerState<PersonaMissionsHubScreen> createState() =>
      _PersonaMissionsHubScreenState();
}

class _PersonaMissionsHubScreenState
    extends ConsumerState<PersonaMissionsHubScreen> {
  bool _offline = false;

  @override
  void initState() {
    super.initState();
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
    final user = ref.watch(userProvider);
    final rawLang =
        widget.initialLanguage ?? user?.learningLanguage ?? 'yoruba';
    final lang = CurriculumService.normalizeLanguageKey(rawLang);
    final missionsAsync = ref.watch(personaMissionsForLanguageProvider(lang));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Persona Missions'),
        backgroundColor: PanAfricanColors.primary,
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
            child: missionsAsync.when(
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
                          color: PanAfricanColors.primary.withValues(alpha: 0.2),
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
                              builder: (_) =>
                                  PersonaMissionSetupScreen(mission: m),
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
              error: (e, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _offline ? l10n.homeOfflineTitle : l10n.persona_error_retry,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: () {
                          ref.invalidate(
                            personaMissionsForLanguageProvider(lang),
                          );
                          _refreshOffline();
                        },
                        child: Text(l10n.tryAgain),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
