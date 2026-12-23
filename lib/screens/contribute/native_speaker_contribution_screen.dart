import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/config/api_contract.dart';
import 'package:lingafriq/design/components/ling_button.dart';
import 'package:lingafriq/design/components/ling_state.dart';
import 'package:lingafriq/design/states/empty_state.dart';
import 'package:lingafriq/design/states/error_state.dart';
import 'package:lingafriq/design/states/offline_state.dart';
import 'package:lingafriq/design/tokens.g.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:lingafriq/utils/games_prefetch_language.dart';
import 'package:lingafriq/utils/transport_error_policy.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/voice/audio_recording_service.dart';
import '../../widgets/voice/pronunciation_feedback_widget.dart';
import '../../providers/user_provider.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';

/// Recording Prompt Model
class RecordingPrompt {
  final String id;
  final String text;
  final String translation;
  final String instructions;
  final String category;
  final String language;

  RecordingPrompt({
    required this.id,
    required this.text,
    required this.translation,
    required this.instructions,
    required this.category,
    required this.language,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'text': text,
    'translation': translation,
    'instructions': instructions,
    'category': category,
    'language': language,
  };

  factory RecordingPrompt.fromJson(Map<String, dynamic> json) =>
      RecordingPrompt(
        id: json['id']?.toString() ?? '',
        text: json['text']?.toString() ?? '',
        translation: json['translation']?.toString() ?? '',
        instructions: json['instructions']?.toString() ?? '',
        category: json['category']?.toString() ?? '',
        language: json['language']?.toString() ?? '',
      );
}

/// Stored contribution id only. Missing or blank ids are not treated as created.
String? storedNativeContributionId(dynamic data) {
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
List<RecordingPrompt>? parseStoredRecordingPrompts(dynamic data) {
  if (data is! Map) return null;
  final map = Map<String, dynamic>.from(data);
  final raw =
      map['prompts'] ??
      (map['data'] is Map ? (map['data'] as Map)['prompts'] : null);
  if (raw is! List) return null;
  final prompts = <RecordingPrompt>[];
  for (final row in raw) {
    if (row is! Map) continue;
    final prompt = RecordingPrompt.fromJson(Map<String, dynamic>.from(row));
    if (prompt.text.trim().isEmpty) continue;
    prompts.add(prompt);
  }
  return prompts;
}

const List<String> kNativeContributionLanguages = <String>[
  'Yoruba',
  'Swahili',
  'Hausa',
  'Igbo',
  'Zulu',
  'Amharic',
  'Twi',
  'Shona',
];

String? normalizeNativeContributionLanguage(String? raw) {
  final slug = learningLanguageSlug(raw);
  if (slug == null || slug.isEmpty) return null;
  for (final language in kNativeContributionLanguages) {
    if (language.toLowerCase() == slug) return language;
  }
  final lower = raw?.trim().toLowerCase();
  if (lower == null || lower.isEmpty) return null;
  for (final language in kNativeContributionLanguages) {
    if (language.toLowerCase() == lower) return language;
  }
  return null;
}

String? _nativeLanguageFromOnboardingJson(String? raw) {
  if (raw == null || raw.trim().isEmpty) return null;
  try {
    final decoded = jsonDecode(raw);
    if (decoded is! Map) return null;
    final map = Map<String, dynamic>.from(decoded);
    return normalizeNativeContributionLanguage(
      map['learning_language']?.toString() ??
          map['selectedLanguage']?.toString(),
    );
  } catch (_) {
    return null;
  }
}

/// Reads the stored learner language. Throws when local storage cannot be read.
Future<String?> resolveStoredNativeLearnerLanguage({
  String? profileLanguage,
}) async {
  final fromProfile = normalizeNativeContributionLanguage(profileLanguage);
  if (fromProfile != null) return fromProfile;

  final prefs = await SharedPreferences.getInstance();
  final fromPrefs = normalizeNativeContributionLanguage(
    prefs.getString('learning_language'),
  );
  if (fromPrefs != null) return fromPrefs;
  return _nativeLanguageFromOnboardingJson(prefs.getString('onboarding_data'));
}

String nativeContributionPromptsUrl() =>
    ApiContract.url('/api/voice/contributions/prompts');

String nativeContributionSubmitUrl() =>
    ApiContract.url(ApiContract.socialAudio.voiceContributions);

/// What a contribution load returned. [ready] is the only status with prompts.
enum ContributionListStatus { loading, ready, empty, error, offline }

/// Prompts for a native speaker to record. An error carries none.
class ContributionView {
  const ContributionView._(this.status, this.prompts);

  const ContributionView.ready(List<RecordingPrompt> prompts)
    : this._(ContributionListStatus.ready, prompts);

  const ContributionView.empty()
    : this._(ContributionListStatus.empty, const <RecordingPrompt>[]);

  const ContributionView.error()
    : this._(ContributionListStatus.error, const <RecordingPrompt>[]);

  const ContributionView.offline()
    : this._(ContributionListStatus.offline, const <RecordingPrompt>[]);

  final ContributionListStatus status;
  final List<RecordingPrompt> prompts;
}

/// Native Speaker Contribution Screen
///
/// Allows native speakers to contribute recordings for:
/// - Vocabulary pronunciation
/// - Sentence examples
/// - Correction phrases
/// - Cultural expressions
///
/// Live loads read stored prompts. The default constructor stays empty.
/// All contributions help improve the app's voice features.
class NativeSpeakerContributionScreen extends ConsumerStatefulWidget {
  const NativeSpeakerContributionScreen({super.key, this.load}) : live = false;

  const NativeSpeakerContributionScreen.live({super.key})
    : load = null,
      live = true;

  /// App route `/village/contribute`. The map key drops the leading slash.
  static const String routePath = '/village/contribute';

  static const String routeKey = 'village/contribute';

  static const Key emptyKey = ValueKey<String>('contribute-empty');

  static const Key errorKey = ValueKey<String>('contribute-error');

  static const Key offlineKey = ValueKey<String>('contribute-offline');

  static const Key listKey = ValueKey<String>('contribute-list');

  final Future<ContributionView> Function()? load;

  /// Reads stored prompts. With no loader and [live] false, the page is empty.
  final bool live;

  @override
  ConsumerState<NativeSpeakerContributionScreen> createState() =>
      _NativeSpeakerContributionScreenState();
}

class _NativeSpeakerContributionScreenState
    extends ConsumerState<NativeSpeakerContributionScreen> {
  final AudioRecordingService _recorder = AudioRecordingService();

  String? _selectedLanguage;
  bool _languageUnavailable = false;
  bool _needsLanguageChoice = false;
  String _selectedCategory = 'words';
  int _currentPromptIndex = 0;
  bool _isRecording = false;
  String? _lastRecordingPath;
  bool _hasConsented = false;
  int _recordingsCompleted = 0;
  bool _isLoadingPrompts = false;
  String? _loadError;
  ContributionListStatus _queueStatus = ContributionListStatus.loading;
  int _generation = 0;

  List<RecordingPrompt> _prompts = [];

  final List<String> _supportedLanguages = kNativeContributionLanguages;

  // Categories for recording
  final Map<String, String> _categories = {
    'words': 'Single Words',
    'phrases': 'Short Phrases',
    'sentences': 'Full Sentences',
    'corrections': 'Correction Phrases',
    'greetings': 'Greetings & Politeness',
    'proverbs': 'Proverbs & Sayings',
    'numbers': 'Numbers & Counting',
    'questions': 'Questions',
  };

  RecordingPrompt? get _currentPrompt => _currentPromptIndex < _prompts.length
      ? _prompts[_currentPromptIndex]
      : null;

  @override
  void initState() {
    super.initState();
    if (widget.load == null && !widget.live) {
      _queueStatus = ContributionListStatus.empty;
      _prompts = <RecordingPrompt>[];
      return;
    }
    _schedule(_generation);
  }

  @override
  void didUpdateWidget(NativeSpeakerContributionScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (identical(oldWidget.load, widget.load) &&
        oldWidget.live == widget.live) {
      return;
    }
    _prompts = <RecordingPrompt>[];
    _generation += 1;
    if (widget.load == null && !widget.live) {
      _queueStatus = ContributionListStatus.empty;
      return;
    }
    _queueStatus = ContributionListStatus.loading;
    _schedule(_generation);
  }

  void _schedule(int generation) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || generation != _generation) return;
      _loadFromSource(generation);
    });
  }

  Future<void> _loadFromSource(int generation) async {
    if (widget.load == null) {
      await _prepareLiveLanguageAndLoad(generation);
      return;
    }
    try {
      final ContributionView view = await widget.load!();
      if (!mounted || generation != _generation) return;
      setState(() => _applyQueue(view));
    } catch (_) {
      if (!mounted || generation != _generation) return;
      setState(() {
        _prompts = <RecordingPrompt>[];
        _queueStatus = ContributionListStatus.error;
        _isLoadingPrompts = false;
        _loadError = null;
      });
    }
  }

  void _applyQueue(ContributionView view) {
    final List<RecordingPrompt> prompts = view.prompts
        .where((RecordingPrompt prompt) => prompt.text.trim().isNotEmpty)
        .toList(growable: false);
    if (view.status == ContributionListStatus.ready && prompts.isNotEmpty) {
      _queueStatus = ContributionListStatus.ready;
      _prompts = prompts;
      _isLoadingPrompts = false;
      _loadError = null;
      _recorder.requestPermission();
      return;
    }
    _prompts = <RecordingPrompt>[];
    _isLoadingPrompts = false;
    _loadError = null;
    if (view.status == ContributionListStatus.offline) {
      _queueStatus = ContributionListStatus.offline;
    } else if (view.status == ContributionListStatus.error ||
        view.status == ContributionListStatus.loading) {
      _queueStatus = ContributionListStatus.error;
    } else {
      _queueStatus = ContributionListStatus.empty;
    }
  }

  void _retryQueue() {
    setState(() {
      _prompts = <RecordingPrompt>[];
      _queueStatus = ContributionListStatus.loading;
      _isLoadingPrompts = true;
      _loadError = null;
      _languageUnavailable = false;
      _needsLanguageChoice = false;
      _generation += 1;
    });
    _schedule(_generation);
  }

  Future<void> _prepareLiveLanguageAndLoad(int generation) async {
    try {
      if (_selectedLanguage == null) {
        final stored = await resolveStoredNativeLearnerLanguage(
          profileLanguage: ref.read(userProvider)?.learningLanguage,
        );
        if (!mounted || generation != _generation) return;
        if (stored == null) {
          setState(() {
            _languageUnavailable = false;
            _needsLanguageChoice = true;
            _selectedLanguage = null;
            _prompts = <RecordingPrompt>[];
            _isLoadingPrompts = false;
            _queueStatus = ContributionListStatus.empty;
          });
          return;
        }
        setState(() {
          _selectedLanguage = stored;
          _languageUnavailable = false;
          _needsLanguageChoice = false;
        });
      }
      await _loadPrompts();
    } catch (_) {
      if (!mounted || generation != _generation) return;
      setState(() {
        _languageUnavailable = true;
        _needsLanguageChoice = false;
        _prompts = <RecordingPrompt>[];
        _isLoadingPrompts = false;
        _queueStatus = ContributionListStatus.error;
      });
    }
  }

  void _backToVillage() {
    final NavigatorState nav = Navigator.of(context);
    nav.popUntil((Route<dynamic> route) {
      final String? name = route.settings.name;
      return name == '/village' || name == '/village/map' || route.isFirst;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.load != null && _queueStatus == ContributionListStatus.ready) {
      return _loadedPromptList(context);
    }
    if (_needsLanguageChoice || _languageUnavailable) {
      return _queueStateScaffold(context);
    }
    if (_queueStatus != ContributionListStatus.ready) {
      return _queueStateScaffold(context);
    }
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Contribute Your Voice'),
        backgroundColor: isDark
            ? LingAfriqTokens.hexFF1F3527
            : Theme.of(context).colorScheme.surface,
        foregroundColor: isDark
            ? Theme.of(context).colorScheme.onSurface
            : Theme.of(context).colorScheme.onSurface,
        elevation: 0,
        actions: [
          if (_recordingsCompleted > 0)
            Padding(
              padding: EdgeInsets.only(right: 8.w),
              child: Chip(
                label: Text('$_recordingsCompleted recorded'),
                backgroundColor: Colors.green.shade100,
              ),
            ),
        ],
      ),
      body: _hasConsented
          ? _buildContributionInterface(isDark)
          : _buildConsentScreen(isDark),
    );
  }

  Widget _queueStateScaffold(BuildContext context) {
    final AppLocalizations l10n = l10nOf(context);
    final LingPalette palette = LingPalette.of(Theme.of(context).brightness);
    final Widget body = _languageUnavailable
        ? LingErrorState(
            key: NativeSpeakerContributionScreen.errorKey,
            whatHappened: l10n.revRvContribFailWhat,
            why: l10n.revRvContribFailWhy,
            whatToDo: l10n.revRvContribFailNext,
            actionLabel: l10n.commonActionTryAgain,
            unavailableLabel: l10n.commonStateUnavailable,
            onAction: _retryQueue,
          )
        : _needsLanguageChoice
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                'Choose a language to load prompts',
                style: lingBody(palette.onSurface),
                softWrap: true,
                overflow: TextOverflow.visible,
              ),
              const SizedBox(height: LingAfriqTokens.spacing16),
              DropdownButtonFormField<String>(
                key: const ValueKey<String>('contribute-language-choice'),
                initialValue: _selectedLanguage,
                hint: const Text('Select language'),
                items: _supportedLanguages
                    .map(
                      (String lang) => DropdownMenuItem<String>(
                        value: lang,
                        child: Text(lang),
                      ),
                    )
                    .toList(),
                onChanged: (String? value) {
                  if (value == null) return;
                  setState(() {
                    _selectedLanguage = value;
                    _needsLanguageChoice = false;
                    _queueStatus = ContributionListStatus.loading;
                    _generation += 1;
                  });
                  _schedule(_generation);
                },
              ),
              const SizedBox(height: LingAfriqTokens.spacing16),
              LingButton(
                label: l10n.hubHVillageBack,
                unavailableLabel: l10n.commonStateUnavailable,
                onPressed: _backToVillage,
              ),
            ],
          )
        : switch (_queueStatus) {
            ContributionListStatus.loading => Text(
              l10n.loading,
              style: lingBody(palette.onSurface),
              softWrap: true,
              overflow: TextOverflow.visible,
            ),
            ContributionListStatus.empty => LingEmptyState(
              key: NativeSpeakerContributionScreen.emptyKey,
              title: l10n.revRvContribTitle,
              whatHappened: l10n.revRvContribEmptyWhat,
              why: l10n.revRvContribEmptyWhy,
              whatToDo: l10n.revRvContribEmptyNext,
              actionLabel: l10n.hubHVillageBack,
              unavailableLabel: l10n.commonStateUnavailable,
              onAction: _backToVillage,
            ),
            ContributionListStatus.error => LingErrorState(
              key: NativeSpeakerContributionScreen.errorKey,
              whatHappened: l10n.revRvContribFailWhat,
              why: l10n.revRvContribFailWhy,
              whatToDo: l10n.revRvContribFailNext,
              actionLabel: l10n.commonActionTryAgain,
              unavailableLabel: l10n.commonStateUnavailable,
              onAction: _retryQueue,
            ),
            ContributionListStatus.offline => LingOfflineState(
              key: NativeSpeakerContributionScreen.offlineKey,
              whatHappened: l10n.shellOfflineWhat,
              why: l10n.revRvContribOfflineWhy,
              whatToDo: l10n.shellOfflineNext,
              queuedActions: 0,
              actionLabel: l10n.commonActionTryAgain,
              unavailableLabel: l10n.commonStateUnavailable,
              onAction: _retryQueue,
            ),
            ContributionListStatus.ready => const SizedBox.shrink(),
          };
    return Scaffold(
      backgroundColor: palette.surface,
      body: SafeArea(
        child: Semantics(
          container: true,
          label: l10n.revRvContribTitle,
          child: ListView(
            padding: const EdgeInsets.all(LingAfriqTokens.spacing16),
            children: <Widget>[
              Text(
                l10n.revRvContribTitle,
                style: lingBody(palette.onSurface),
                softWrap: true,
                overflow: TextOverflow.visible,
              ),
              const SizedBox(height: LingAfriqTokens.spacing16),
              body,
            ],
          ),
        ),
      ),
    );
  }

  Widget _loadedPromptList(BuildContext context) {
    final AppLocalizations l10n = l10nOf(context);
    final LingPalette palette = LingPalette.of(Theme.of(context).brightness);
    return Scaffold(
      backgroundColor: palette.surface,
      body: SafeArea(
        child: ListView(
          key: NativeSpeakerContributionScreen.listKey,
          padding: const EdgeInsets.all(LingAfriqTokens.spacing16),
          children: <Widget>[
            Text(
              l10n.revRvContribTitle,
              style: lingBody(palette.onSurface),
              softWrap: true,
              overflow: TextOverflow.visible,
            ),
            const SizedBox(height: LingAfriqTokens.spacing16),
            for (final RecordingPrompt prompt in _prompts) ...<Widget>[
              Text(
                prompt.text,
                style: lingBody(palette.onSurface),
                softWrap: true,
                overflow: TextOverflow.visible,
              ),
              if (prompt.translation.trim().isNotEmpty) ...<Widget>[
                const SizedBox(height: LingAfriqTokens.spacing8),
                Text(
                  prompt.translation,
                  style: lingBody(palette.onSurfaceVariant),
                  softWrap: true,
                  overflow: TextOverflow.visible,
                ),
              ],
              const SizedBox(height: LingAfriqTokens.spacing16),
            ],
            LingButton(
              label: l10n.hubHVillageBack,
              unavailableLabel: l10n.commonStateUnavailable,
              onPressed: _backToVillage,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConsentScreen(bool isDark) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(24.sp),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Center(
            child: Column(
              children: [
                Container(
                  padding: EdgeInsets.all(20.sp),
                  decoration: const BoxDecoration(
                    color: ModernGriotColors.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.record_voice_over,
                    size: 48.sp,
                    color: ModernGriotColors.primary,
                  ),
                ),
                SizedBox(height: 16.h),
                Text(
                  'Help Teach Your Language',
                  style: TextStyle(
                    fontSize: 24.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  'Your voice helps millions learn African languages',
                  style: TextStyle(
                    fontSize: 16.sp,
                    color: Colors.grey.shade600,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          SizedBox(height: 32.h),

          // Benefits
          _buildInfoSection(
            'What you\'ll do',
            [
              'Read words and phrases in your native language',
              'Help learners hear authentic pronunciation',
              'Contribute to preserving African languages',
              'AI generates unlimited prompts for you to record',
            ],
            Icons.checklist,
            Colors.green,
          ),
          SizedBox(height: 16.h),

          _buildInfoSection(
            'What you\'ll get',
            [
              '⭐ Free premium features for contributors',
              '🏆 Recognition as a language ambassador',
              '📜 Certificate of contribution',
              '🎯 Track your impact on learners',
            ],
            Icons.card_giftcard,
            Colors.orange,
          ),
          SizedBox(height: 16.h),

          _buildInfoSection(
            'Your privacy',
            [
              'Recordings used only for language learning',
              'No biometric identification',
              'You can delete your recordings anytime',
              'Licensed under Creative Commons (CC-BY)',
            ],
            Icons.security,
            ModernGriotColors.primary,
          ),
          SizedBox(height: 32.h),

          // Consent checkbox
          CheckboxListTile(
            value: _hasConsented,
            onChanged: (value) {
              setState(() => _hasConsented = value ?? false);
            },
            title: Text(
              'I agree to contribute my voice recordings for language learning purposes under CC-BY license.',
              style: TextStyle(fontSize: 14.sp),
            ),
            controlAffinity: ListTileControlAffinity.leading,
          ),
          SizedBox(height: 16.h),

          // Start button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _hasConsented
                  ? () {
                      _loadPrompts();
                    }
                  : null,
              icon: const Icon(Icons.mic),
              label: const Text('Start Contributing'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Theme.of(context).colorScheme.onPrimary,
                padding: EdgeInsets.symmetric(vertical: 16.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoSection(
    String title,
    List<String> items,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: EdgeInsets.all(16.sp),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 24.sp),
              SizedBox(width: 8.w),
              Text(
                title,
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          ...items.map(
            (item) => Padding(
              padding: EdgeInsets.only(bottom: 8.h),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('• ', style: TextStyle(color: color)),
                  Expanded(
                    child: Text(item, style: TextStyle(fontSize: 14.sp)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContributionInterface(bool isDark) {
    return Column(
      children: [
        // Language and category selector
        Container(
          padding: EdgeInsets.all(16.sp),
          decoration: BoxDecoration(
            color: isDark
                ? LingAfriqTokens.hexFF1F3527
                : Theme.of(context).colorScheme.surface,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
              ),
            ],
          ),
          child: Column(
            children: [
              // Language dropdown
              DropdownButtonFormField<String>(
                initialValue: _selectedLanguage,
                decoration: InputDecoration(
                  labelText: 'Your Native Language',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                items: _supportedLanguages
                    .map(
                      (lang) =>
                          DropdownMenuItem(value: lang, child: Text(lang)),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value == null) return;
                  setState(() {
                    _selectedLanguage = value;
                  });
                  _loadPrompts();
                },
              ),
              SizedBox(height: 12.h),

              // Category chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _categories.entries
                      .map(
                        (entry) => Padding(
                          padding: EdgeInsets.only(right: 8.w),
                          child: _buildCategoryChip(entry.key, entry.value),
                        ),
                      )
                      .toList(),
                ),
              ),
            ],
          ),
        ),

        // Progress indicator
        if (_prompts.isNotEmpty)
          LinearProgressIndicator(
            value: (_currentPromptIndex + 1) / _prompts.length,
            backgroundColor: Colors.grey.shade200,
            color: Colors.green,
          ),

        // Main content
        Expanded(
          child: _isLoadingPrompts
              ? _buildLoadingState()
              : _loadError != null
              ? _buildErrorState()
              : _currentPrompt != null
              ? _buildPromptCard()
              : _prompts.isEmpty
              ? _buildEmptyState()
              : _buildCompletionCard(),
        ),
      ],
    );
  }

  Widget _buildCategoryChip(String value, String label) {
    final isSelected = _selectedCategory == value;
    return FilterChip(
      selected: isSelected,
      label: Text(label),
      onSelected: (selected) {
        setState(() {
          _selectedCategory = value;
          _currentPromptIndex = 0;
        });
        _loadPrompts();
      },
      selectedColor: Colors.green.shade100,
      checkmarkColor: Colors.green,
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(),
          SizedBox(height: 16.h),
          Text(
            'Loading prompts...',
            style: TextStyle(fontSize: 16.sp, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    final AppLocalizations l10n = l10nOf(context);
    return LingErrorState(
      key: NativeSpeakerContributionScreen.errorKey,
      whatHappened: l10n.revRvContribFailWhat,
      why: l10n.revRvContribFailWhy,
      whatToDo: l10n.revRvContribFailNext,
      actionLabel: l10n.commonActionTryAgain,
      unavailableLabel: l10n.commonStateUnavailable,
      onAction: () {
        _loadPrompts();
      },
    );
  }

  Widget _buildEmptyState() {
    final AppLocalizations l10n = l10nOf(context);
    return LingEmptyState(
      key: NativeSpeakerContributionScreen.emptyKey,
      title: l10n.revRvContribTitle,
      whatHappened: l10n.revRvContribEmptyWhat,
      why: l10n.revRvContribEmptyWhy,
      whatToDo: l10n.revRvContribEmptyNext,
      actionLabel: l10n.hubHVillageBack,
      unavailableLabel: l10n.commonStateUnavailable,
      onAction: _backToVillage,
    );
  }

  Widget _buildPromptCard() {
    final prompt = _currentPrompt!;

    return Padding(
      padding: EdgeInsets.all(24.sp),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Progress text
          Text(
            '${_currentPromptIndex + 1} of ${_prompts.length}',
            style: TextStyle(fontSize: 14.sp, color: Colors.grey.shade600),
          ),
          SizedBox(height: 24.h),

          // Prompt card
          Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: EdgeInsets.all(24.sp),
              child: Column(
                children: [
                  // Native text (what to read)
                  Text(
                    prompt.text,
                    style: TextStyle(
                      fontSize: 28.sp,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 16.h),

                  if (prompt.translation.trim().isNotEmpty) ...<Widget>[
                    Text(
                      prompt.translation,
                      style: TextStyle(
                        fontSize: 18.sp,
                        color: Colors.grey.shade600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 16.h),
                  ],

                  if (prompt.instructions.trim().isNotEmpty)
                    Container(
                      padding: EdgeInsets.all(12.sp),
                      decoration: BoxDecoration(
                        color: ModernGriotColors.primaryContainer,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.info_outline,
                            color: ModernGriotColors.primary,
                            size: 20.sp,
                          ),
                          SizedBox(width: 8.w),
                          Flexible(
                            child: Text(
                              prompt.instructions,
                              style: TextStyle(
                                fontSize: 14.sp,
                                color: ModernGriotColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          SizedBox(height: 32.h),

          // Recording button
          RecordingButton(
            isRecording: _isRecording,
            onPressed: _toggleRecording,
            amplitudeStream: _recorder.amplitudeStream,
          ),
          SizedBox(height: 16.h),

          Text(
            _isRecording ? 'Tap to stop' : 'Tap to record',
            style: TextStyle(fontSize: 14.sp, color: Colors.grey.shade600),
          ),

          // Last recording actions
          if (_lastRecordingPath != null) ...[
            SizedBox(height: 24.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TextButton.icon(
                  onPressed: _reRecord,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Re-record'),
                ),
                SizedBox(width: 16.w),
                ElevatedButton.icon(
                  onPressed: _submitAndNext,
                  icon: const Icon(Icons.check),
                  label: const Text('Submit & Next'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Theme.of(context).colorScheme.onPrimary,
                  ),
                ),
              ],
            ),
          ],

          // Skip button
          if (_lastRecordingPath == null)
            TextButton(
              onPressed: _skipPrompt,
              child: const Text('Skip this one'),
            ),
        ],
      ),
    );
  }

  Widget _buildCompletionCard() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.sp),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.celebration, size: 80.sp, color: Colors.amber),
            SizedBox(height: 24.h),
            Text(
              'Amazing Work! 🎉',
              style: TextStyle(fontSize: 28.sp, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16.h),
            Text(
              'You\'ve completed all ${_categories[_selectedCategory]} prompts!',
              style: TextStyle(fontSize: 16.sp, color: Colors.grey.shade600),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 8.h),
            Text(
              'Total recordings this session: $_recordingsCompleted',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
            SizedBox(height: 32.h),

            // Options
            ElevatedButton.icon(
              onPressed: () {
                _loadPrompts(); // Generate more prompts
              },
              icon: const Icon(Icons.add),
              label: const Text('Generate More Prompts'),
              style: ElevatedButton.styleFrom(
                backgroundColor: ModernGriotColors.primary,
                foregroundColor: Theme.of(context).colorScheme.onPrimary,
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
              ),
            ),
            SizedBox(height: 16.h),
            OutlinedButton.icon(
              onPressed: () {
                // Switch to next category
                final categories = _categories.keys.toList();
                final currentIdx = categories.indexOf(_selectedCategory);
                final nextIdx = (currentIdx + 1) % categories.length;
                setState(() {
                  _selectedCategory = categories[nextIdx];
                  _currentPromptIndex = 0;
                });
                _loadPrompts();
              },
              icon: const Icon(Icons.arrow_forward),
              label: const Text('Try Another Category'),
            ),
            SizedBox(height: 16.h),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Done for now'),
            ),
          ],
        ),
      ),
    );
  }

  /// Load stored prompts for the selected language.
  Future<void> _loadPrompts() async {
    final language = _selectedLanguage;
    if (language == null || language.isEmpty) {
      setState(() {
        _needsLanguageChoice = true;
        _isLoadingPrompts = false;
        _prompts = <RecordingPrompt>[];
        _queueStatus = ContributionListStatus.empty;
      });
      return;
    }

    setState(() {
      _isLoadingPrompts = true;
      _loadError = null;
      _prompts = <RecordingPrompt>[];
      _currentPromptIndex = 0;
      _queueStatus = ContributionListStatus.loading;
    });

    try {
      final user = ref.read(userProvider);
      if (user == null) {
        if (!mounted) return;
        setState(() {
          _isLoadingPrompts = false;
          _prompts = <RecordingPrompt>[];
          _queueStatus = ContributionListStatus.error;
        });
        return;
      }

      final response = await ApiService.get(
        nativeContributionPromptsUrl(),
        queryParameters: <String, dynamic>{
          'language': language.toLowerCase(),
          'category': _selectedCategory,
          'count': 10,
        },
      );
      if (!mounted) return;

      final status = response.statusCode ?? 0;
      if (status < 200 || status >= 300) {
        setState(() {
          _isLoadingPrompts = false;
          _prompts = <RecordingPrompt>[];
          _queueStatus = ContributionListStatus.error;
        });
        return;
      }

      final parsed = parseStoredRecordingPrompts(response.data);
      if (parsed == null) {
        setState(() {
          _isLoadingPrompts = false;
          _prompts = <RecordingPrompt>[];
          _queueStatus = ContributionListStatus.error;
        });
        return;
      }

      setState(() {
        _applyQueue(
          parsed.isEmpty
              ? const ContributionView.empty()
              : ContributionView.ready(parsed),
        );
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoadingPrompts = false;
        _prompts = <RecordingPrompt>[];
        _loadError = null;
        _queueStatus =
            e is DioException && TransportErrorPolicy.isNetworkIssue(e)
            ? ContributionListStatus.offline
            : ContributionListStatus.error;
      });
    }
  }

  Future<void> _toggleRecording() async {
    if (_isRecording) {
      final path = await _recorder.stopRecording();
      setState(() {
        _isRecording = false;
        _lastRecordingPath = path;
      });
    } else {
      final path = await _recorder.startRecording();
      if (path != null) {
        setState(() {
          _isRecording = true;
          _lastRecordingPath = null;
        });
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Please grant microphone permission')),
          );
        }
      }
    }
  }

  void _reRecord() {
    if (_lastRecordingPath != null) {
      _recorder.deleteRecording(_lastRecordingPath!);
    }
    setState(() {
      _lastRecordingPath = null;
    });
  }

  void _skipPrompt() {
    setState(() {
      _currentPromptIndex++;
      _lastRecordingPath = null;
    });
  }

  Future<void> _submitAndNext() async {
    if (_lastRecordingPath == null || _currentPrompt == null) return;
    final language = _selectedLanguage;
    if (language == null || language.isEmpty) return;

    try {
      final user = ref.read(userProvider);
      if (user == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please log in to submit a contribution'),
          ),
        );
        return;
      }

      final response = await ApiService.uploadFile(
        nativeContributionSubmitUrl(),
        _lastRecordingPath!,
        additionalData: <String, dynamic>{
          'user_id': user.id.toString(),
          'prompt_id': _currentPrompt!.id,
          'language': language,
          'category': _selectedCategory,
          'prompt_text': _currentPrompt!.text,
        },
        fileFieldName: 'audio',
      );

      final status = response.statusCode ?? 0;
      final createdId = storedNativeContributionId(response.data);
      if (status >= 200 && status < 300 && createdId != null) {
        final submittedPath = _lastRecordingPath;
        setState(() {
          _recordingsCompleted++;
          _currentPromptIndex++;
          _lastRecordingPath = null;
        });
        if (submittedPath != null) {
          await _recorder.deleteRecording(submittedPath);
        }
        return;
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to submit contribution')),
      );
    } catch (e) {
      debugPrint('Error submitting contribution: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to submit contribution')),
      );
    }
  }

  @override
  void dispose() {
    _recorder.cancelRecording();
    super.dispose();
  }
}
