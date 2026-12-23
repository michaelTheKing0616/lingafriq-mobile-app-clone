import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:file_picker/file_picker.dart';
import 'package:just_audio/just_audio.dart';
import 'package:lingafriq/config/api_contract.dart';
import 'package:lingafriq/utils/games_prefetch_language.dart';
import 'package:lingafriq/utils/pan_african_design_system.dart';
import 'package:lingafriq/widgets/pan_african_components.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'dart:io';
import 'package:lingafriq/utils/modern_griot_design_system.dart';

const List<String> kVoiceContributionLanguages = <String>[
  'yoruba',
  'hausa',
  'igbo',
  'swahili',
  'zulu',
  'afrikaans',
  'nigerian_pidgin',
  'pidgin',
];

/// Stored contribution id only. Missing or blank ids are not treated as created.
String? storedVoiceContributionId(dynamic data) {
  if (data is! Map) return null;
  final map = Map<String, dynamic>.from(data);
  final nested = map['data'] ?? map['contribution'];
  final item = nested is Map ? Map<String, dynamic>.from(nested) : map;
  final id =
      item['id'] ??
      item['_id'] ??
      item['contribution_id'] ??
      item['contributionId'];
  if (id == null) return null;
  final value = id.toString().trim();
  if (value.isEmpty) return null;
  return value;
}

/// Prompt rows from a stored payload. Null means the payload is malformed.
List<Map<String, dynamic>>? parseStoredVoicePrompts(dynamic data) {
  if (data is! Map) return null;
  final map = Map<String, dynamic>.from(data);
  final raw =
      map['prompts'] ?? (map['data'] is Map ? map['data']['prompts'] : null);
  if (raw is! List) return null;
  final prompts = <Map<String, dynamic>>[];
  for (final row in raw) {
    if (row is! Map) continue;
    final prompt = Map<String, dynamic>.from(row);
    final text = prompt['text']?.toString().trim() ?? '';
    if (text.isEmpty) continue;
    prompts.add(prompt);
  }
  return prompts;
}

String? normalizeVoiceContributionLanguage(String? raw) {
  final slug = learningLanguageSlug(raw);
  if (slug == null || slug.isEmpty) return null;
  if (slug == 'pidgin' || slug == 'pcm' || slug == 'nigerian_pidgin') {
    return kVoiceContributionLanguages.contains('nigerian_pidgin')
        ? 'nigerian_pidgin'
        : 'pidgin';
  }
  if (kVoiceContributionLanguages.contains(slug)) return slug;
  final lower = raw?.trim().toLowerCase();
  if (lower != null && kVoiceContributionLanguages.contains(lower)) {
    return lower;
  }
  return null;
}

String? _languageFromOnboardingJson(String? raw) {
  if (raw == null || raw.trim().isEmpty) return null;
  try {
    final decoded = jsonDecode(raw);
    if (decoded is! Map) return null;
    final map = Map<String, dynamic>.from(decoded);
    return normalizeVoiceContributionLanguage(
      map['learning_language']?.toString() ??
          map['selectedLanguage']?.toString(),
    );
  } catch (_) {
    return null;
  }
}

/// Reads the stored learner language. Throws when local storage cannot be read.
Future<String?> resolveStoredVoiceLearnerLanguage({
  String? profileLanguage,
}) async {
  final fromProfile = normalizeVoiceContributionLanguage(profileLanguage);
  if (fromProfile != null) return fromProfile;

  final prefs = await SharedPreferences.getInstance();
  final fromPrefs = normalizeVoiceContributionLanguage(
    prefs.getString('learning_language'),
  );
  if (fromPrefs != null) return fromPrefs;
  return _languageFromOnboardingJson(prefs.getString('onboarding_data'));
}

String voiceContributionPromptsUrl() =>
    ApiContract.url('/api/voice/contributions/prompts');

String voiceContributionSubmitUrl() =>
    ApiContract.url(ApiContract.socialAudio.voiceContributions);

String voiceContributionStatsUrl(String userId) =>
    ApiContract.url('/api/voice/contributions/stats/$userId');

/// Voice Contribution Screen
/// Allows native speakers to volunteer their voices for African languages
class VoiceContributionScreen extends HookConsumerWidget {
  const VoiceContributionScreen({super.key});

  static const Key retryKey = ValueKey<String>('voice-contrib-retry');
  static const Key emptyKey = ValueKey<String>('voice-contrib-empty');
  static const Key errorKey = ValueKey<String>('voice-contrib-error');
  static const Key statsRetryKey = ValueKey<String>(
    'voice-contrib-stats-retry',
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedLanguage = useState<String?>(null);
    final languageReady = useState(false);
    final languageUnavailable = useState(false);
    final languageReloadToken = useState(0);
    final selectedCategory = useState('words');
    final prompts = useState<List<Map<String, dynamic>>>([]);
    final selectedPrompt = useState<Map<String, dynamic>?>(null);
    final audioFile = useState<File?>(null);
    final isSubmitting = useState(false);
    final userStats = useState<Map<String, dynamic>?>(null);
    final statsFailed = useState(false);
    final isLoading = useState(true);
    final promptsFailed = useState(false);
    final previewPlayer = useMemoized(AudioPlayer.new);

    final isDark = Theme.of(context).brightness == Brightness.dark;

    final languages = kVoiceContributionLanguages;
    final categories = [
      {'value': 'words', 'label': 'Words', 'icon': Icons.text_fields},
      {'value': 'phrases', 'label': 'Phrases', 'icon': Icons.chat_bubble},
      {'value': 'sentences', 'label': 'Sentences', 'icon': Icons.subject},
      {'value': 'greetings', 'label': 'Greetings', 'icon': Icons.waving_hand},
      {'value': 'proverbs', 'label': 'Proverbs', 'icon': Icons.lightbulb_outline_rounded},
      {'value': 'questions', 'label': 'Questions', 'icon': Icons.help},
      {'value': 'numbers', 'label': 'Numbers', 'icon': Icons.numbers},
      {'value': 'corrections', 'label': 'Corrections', 'icon': Icons.edit},
    ];

    Future<void> loadPrompts() async {
      final language = selectedLanguage.value;
      if (language == null || language.isEmpty) {
        prompts.value = [];
        promptsFailed.value = false;
        isLoading.value = false;
        return;
      }

      isLoading.value = true;
      promptsFailed.value = false;
      try {
        final user = ref.read(userProvider);
        if (user == null) {
          prompts.value = [];
          promptsFailed.value = true;
          return;
        }

        final response = await ApiService.get(
          voiceContributionPromptsUrl(),
          queryParameters: {
            'language': language,
            'category': selectedCategory.value,
            'count': 10,
          },
        );

        final status = response.statusCode ?? 0;
        if (status < 200 || status >= 300) {
          prompts.value = [];
          promptsFailed.value = true;
          return;
        }

        final parsed = parseStoredVoicePrompts(response.data);
        if (parsed == null) {
          prompts.value = [];
          promptsFailed.value = true;
          return;
        }
        prompts.value = parsed;
        promptsFailed.value = false;
      } catch (_) {
        prompts.value = [];
        promptsFailed.value = true;
      } finally {
        isLoading.value = false;
      }
    }

    Future<void> loadUserStats() async {
      statsFailed.value = false;
      try {
        final user = ref.read(userProvider);
        if (user == null) {
          userStats.value = null;
          return;
        }

        final userId = user.id.toString();

        final response = await ApiService.get(
          voiceContributionStatsUrl(userId),
        );

        final status = response.statusCode ?? 0;
        if (status < 200 || status >= 300 || response.data is! Map) {
          userStats.value = null;
          statsFailed.value = true;
          return;
        }
        userStats.value = Map<String, dynamic>.from(response.data as Map);
        statsFailed.value = false;
      } catch (_) {
        userStats.value = null;
        statsFailed.value = true;
      }
    }

    Future<void> pickAudioFile() async {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.audio,
        allowMultiple: false,
      );

      if (result != null && result.files.single.path != null) {
        audioFile.value = File(result.files.single.path!);
      }
    }

    Future<void> previewAudio() async {
      final file = audioFile.value;
      if (file == null) return;
      try {
        await previewPlayer.setFilePath(file.path);
        await previewPlayer.play();
      } catch (e) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not play preview: ${e.toString()}')),
        );
      }
    }

    Future<void> submitContribution() async {
      if (selectedPrompt.value == null || audioFile.value == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please select a prompt and record audio'),
          ),
        );
        return;
      }
      final language = selectedLanguage.value;
      if (language == null || language.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please choose a language')),
        );
        return;
      }

      isSubmitting.value = true;
      try {
        final user = ref.read(userProvider);
        if (user == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Please log in to submit a contribution'),
            ),
          );
          return;
        }

        final response = await ApiService.uploadFile(
          voiceContributionSubmitUrl(),
          audioFile.value!.path,
          additionalData: {
            'promptId': selectedPrompt.value!['id'],
            'language': language,
            'category': selectedCategory.value,
            'promptText': selectedPrompt.value!['text'],
            'promptTranslation': selectedPrompt.value!['translation'] ?? '',
          },
          fileFieldName: 'audio',
        );

        final status = response.statusCode ?? 0;
        final createdId = storedVoiceContributionId(response.data);
        if (status >= 200 && status < 300 && createdId != null) {
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Thank you for your contribution! 🎉'),
              backgroundColor: context.panSuccess,
            ),
          );

          selectedPrompt.value = null;
          audioFile.value = null;
          loadPrompts();
          loadUserStats();
        } else if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to submit contribution')),
          );
        }
      } catch (e) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to submit: ${e.toString()}')),
        );
      } finally {
        isSubmitting.value = false;
      }
    }

    useEffect(() {
      return previewPlayer.dispose;
    }, [previewPlayer]);

    useEffect(() {
      languageReady.value = false;
      languageUnavailable.value = false;
      () async {
        try {
          selectedLanguage.value = await resolveStoredVoiceLearnerLanguage(
            profileLanguage: ref.read(userProvider)?.learningLanguage,
          );
          languageReady.value = true;
        } catch (_) {
          selectedLanguage.value = null;
          languageUnavailable.value = true;
          languageReady.value = true;
        }
      }();
      return null;
    }, [languageReloadToken.value]);

    useEffect(
      () {
        if (!languageReady.value || languageUnavailable.value) {
          return null;
        }
        loadPrompts();
        loadUserStats();
        return null;
      },
      [
        languageReady.value,
        languageUnavailable.value,
        selectedLanguage.value,
        selectedCategory.value,
      ],
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Voice Contributions'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          if (userStats.value != null)
            IconButton(
              icon: const Icon(Icons.star),
              tooltip: 'Your Stats',
              onPressed: () {
                _showStatsDialog(context, userStats.value!);
              },
            ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: isDark
              ? PanAfricanGradients.darkSurface
              : const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    PanAfricanColors.surfaceLight,
                    PanAfricanColors.surfaceContainerLight,
                  ],
                ),
        ),
        child: SafeArea(
          child: languageUnavailable.value
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Unavailable',
                        style: PanAfricanTypography.titleMedium(context),
                      ),
                      SizedBox(height: PanAfricanSpacing.sm),
                      TextButton(
                        key: retryKey,
                        onPressed: () {
                          languageReloadToken.value =
                              languageReloadToken.value + 1;
                        },
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : !languageReady.value
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  padding: EdgeInsets.all(PanAfricanSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      PanAfricanCard(
                        hasGlow: true,
                        glowColor: context.panSecondary,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.mic,
                                  color: context.panSecondary,
                                  size: 32.sp,
                                ),
                                SizedBox(width: PanAfricanSpacing.sm),
                                Expanded(
                                  child: Text(
                                    'Contribute Your Voice',
                                    style: PanAfricanTypography.titleLarge(
                                      context,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: PanAfricanSpacing.sm),
                            Text(
                              'Help us build authentic African language voices! Record culturally-accurate words, phrases, and sentences with correct accents and tones. Your contributions help train our AI and preserve linguistic heritage.',
                              style: PanAfricanTypography.bodyMedium(context),
                            ),
                            SizedBox(height: PanAfricanSpacing.sm),
                            Row(
                              children: [
                                PanAfricanBadge(
                                  label: 'Earn Rewards',
                                  icon: Icons.stars,
                                  color: context.panSecondary,
                                ),
                                SizedBox(width: PanAfricanSpacing.sm),
                                const PanAfricanBadge(
                                  label: 'Preserve Heritage',
                                  icon: Icons.public,
                                  color: ModernGriotColors.primary,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: PanAfricanSpacing.lg),

                      if (statsFailed.value)
                        PanAfricanCard(
                          child: Column(
                            children: [
                              Text(
                                'Could not load contribution stats',
                                style: PanAfricanTypography.bodyMedium(context),
                              ),
                              TextButton(
                                key: statsRetryKey,
                                onPressed: loadUserStats,
                                child: const Text('Retry'),
                              ),
                            ],
                          ),
                        ),
                      if (statsFailed.value)
                        SizedBox(height: PanAfricanSpacing.lg),

                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              key: ValueKey<String?>(selectedLanguage.value),
                              initialValue: selectedLanguage.value,
                              hint: const Text('Select language'),
                              decoration: InputDecoration(
                                labelText: 'Language',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(
                                    PanAfricanRadius.md,
                                  ),
                                ),
                                filled: true,
                                fillColor: isDark
                                    ? PanAfricanColors.surfaceContainerDark
                                    : PanAfricanColors.surfaceContainerLight,
                              ),
                              items: languages.map((lang) {
                                return DropdownMenuItem(
                                  value: lang,
                                  child: Text(lang.toUpperCase()),
                                );
                              }).toList(),
                              onChanged: (value) {
                                if (value != null) {
                                  selectedLanguage.value = value;
                                  selectedPrompt.value = null;
                                  audioFile.value = null;
                                }
                              },
                            ),
                          ),
                          SizedBox(width: PanAfricanSpacing.md),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: selectedCategory.value,
                              decoration: InputDecoration(
                                labelText: 'Category',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(
                                    PanAfricanRadius.md,
                                  ),
                                ),
                                filled: true,
                                fillColor: isDark
                                    ? PanAfricanColors.surfaceContainerDark
                                    : PanAfricanColors.surfaceContainerLight,
                              ),
                              items: categories.map((cat) {
                                return DropdownMenuItem<String>(
                                  value: cat['value'] as String,
                                  child: Row(
                                    children: [
                                      Icon(
                                        cat['icon'] as IconData,
                                        size: 18.sp,
                                      ),
                                      SizedBox(width: PanAfricanSpacing.xs),
                                      Text(cat['label'] as String),
                                    ],
                                  ),
                                );
                              }).toList(),
                              onChanged: (value) {
                                if (value != null) {
                                  selectedCategory.value = value;
                                  selectedPrompt.value = null;
                                  audioFile.value = null;
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: PanAfricanSpacing.lg),

                      Text(
                        'Select a Prompt',
                        style: PanAfricanTypography.titleMedium(context),
                      ),
                      SizedBox(height: PanAfricanSpacing.sm),

                      if (selectedLanguage.value == null)
                        PanAfricanCard(
                          child: Center(
                            child: Text(
                              'Choose a language to load prompts',
                              style: PanAfricanTypography.bodyLarge(context),
                            ),
                          ),
                        )
                      else if (isLoading.value)
                        const Center(child: CircularProgressIndicator())
                      else if (promptsFailed.value)
                        PanAfricanCard(
                          key: errorKey,
                          child: Center(
                            child: Column(
                              children: [
                                Text(
                                  'Could not load prompts',
                                  style: PanAfricanTypography.bodyLarge(
                                    context,
                                  ),
                                ),
                                TextButton(
                                  key: retryKey,
                                  onPressed: loadPrompts,
                                  child: const Text('Retry'),
                                ),
                              ],
                            ),
                          ),
                        )
                      else if (prompts.value.isEmpty)
                        PanAfricanCard(
                          key: emptyKey,
                          child: Center(
                            child: Column(
                              children: [
                                Icon(
                                  Icons.record_voice_over,
                                  size: 48.sp,
                                  color: PanAfricanColors.neutralMedium,
                                ),
                                SizedBox(height: PanAfricanSpacing.sm),
                                Text(
                                  'No prompts available',
                                  style: PanAfricanTypography.bodyLarge(
                                    context,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        ...prompts.value.map((prompt) {
                          final isSelected =
                              selectedPrompt.value?['id'] == prompt['id'];
                          final instructions = prompt['instructions']
                              ?.toString()
                              .trim();
                          final translation = prompt['translation']?.toString();
                          return PanAfricanCard(
                            margin: EdgeInsets.only(
                              bottom: PanAfricanSpacing.sm,
                            ),
                            hasGradientBorder: isSelected,
                            onTap: () {
                              selectedPrompt.value = prompt;
                              HapticFeedback.mediumImpact();
                            },
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            prompt['text']?.toString() ?? '',
                                            style:
                                                PanAfricanTypography.titleMedium(
                                                  context,
                                                ),
                                          ),
                                          if (translation != null &&
                                              translation
                                                  .trim()
                                                  .isNotEmpty) ...[
                                            SizedBox(
                                              height: PanAfricanSpacing.xs,
                                            ),
                                            Text(
                                              translation,
                                              style:
                                                  PanAfricanTypography.bodySmall(
                                                    context,
                                                  ),
                                            ),
                                          ],
                                          if (instructions != null &&
                                              instructions.isNotEmpty) ...[
                                            SizedBox(
                                              height: PanAfricanSpacing.xs,
                                            ),
                                            Container(
                                              padding: EdgeInsets.all(
                                                PanAfricanSpacing.xs,
                                              ),
                                              decoration: BoxDecoration(
                                                color: context.panInfo
                                                    .withValues(alpha: 0.1),
                                                borderRadius:
                                                    BorderRadius.circular(
                                                      PanAfricanRadius.sm,
                                                    ),
                                              ),
                                              child: Row(
                                                children: [
                                                  Icon(
                                                    Icons.info_outline,
                                                    size: 14.sp,
                                                    color: context.panInfo,
                                                  ),
                                                  SizedBox(
                                                    width:
                                                        PanAfricanSpacing.xxs,
                                                  ),
                                                  Expanded(
                                                    child: Text(
                                                      instructions,
                                                      style:
                                                          PanAfricanTypography.labelSmall(
                                                            context,
                                                          ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                    if (isSelected)
                                      const Icon(
                                        Icons.check_circle,
                                        color: ModernGriotColors.primary,
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ).animate().fadeIn(duration: 200.ms);
                        }),

                      SizedBox(height: PanAfricanSpacing.lg),

                      if (selectedPrompt.value != null) ...[
                        PanAfricanCard(
                          backgroundColor: audioFile.value != null
                              ? context.panSuccess.withValues(alpha: 0.1)
                              : null,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Record or Upload Audio',
                                style: PanAfricanTypography.titleMedium(
                                  context,
                                ),
                              ),
                              SizedBox(height: PanAfricanSpacing.sm),
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: pickAudioFile,
                                      icon: Icon(
                                        audioFile.value != null
                                            ? Icons.check
                                            : Icons.upload,
                                      ),
                                      label: Text(
                                        audioFile.value != null
                                            ? 'Change Audio File'
                                            : 'Select Audio File',
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: PanAfricanSpacing.sm),
                                  if (audioFile.value != null)
                                    Expanded(
                                      child: ElevatedButton.icon(
                                        onPressed: previewAudio,
                                        icon: const Icon(Icons.play_arrow),
                                        label: const Text('Preview'),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              ModernGriotColors.primary,
                                          foregroundColor: Theme.of(
                                            context,
                                          ).colorScheme.onPrimary,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              if (audioFile.value != null) ...[
                                SizedBox(height: PanAfricanSpacing.sm),
                                Text(
                                  'Selected: ${audioFile.value!.path.split('/').last}',
                                  style: PanAfricanTypography.bodySmall(
                                    context,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        SizedBox(height: PanAfricanSpacing.lg),

                        PanAfricanButton(
                          label: isSubmitting.value
                              ? 'Submitting...'
                              : 'Submit Contribution',
                          icon: Icons.send,
                          onPressed: isSubmitting.value
                              ? null
                              : submitContribution,
                          hasGradient: true,
                        ),
                      ],
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  void _showStatsDialog(BuildContext context, Map<String, dynamic> stats) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Your Contribution Stats'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (stats['totals'] != null) ...[
                Text(
                  'Total Approved: ${stats['totals']['approved']}',
                  style: PanAfricanTypography.bodyLarge(context),
                ),
                Text(
                  'Total Pending: ${stats['totals']['pending']}',
                  style: PanAfricanTypography.bodyMedium(context),
                ),
              ],
              if (stats['contributorLevel'] != null) ...[
                SizedBox(height: PanAfricanSpacing.md),
                Text(
                  'Level: ${stats['contributorLevel']['level']} ${stats['contributorLevel']['badge']}',
                  style: PanAfricanTypography.titleMedium(context),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
