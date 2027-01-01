import 'package:lingafriq/design/brand_fill.dart';
import 'package:lingafriq/widgets/lingai/lingai_character.dart';
import 'package:lingafriq/widgets/lingai/lingai_characters.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:file_picker/file_picker.dart';

import 'dart:async';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:io';
import 'dart:math' as math;

import 'package:lingafriq/providers/navigation_provider.dart';
import 'package:lingafriq/providers/shared_preferences_provider.dart';
import 'package:lingafriq/providers/api_provider.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/screens/auth/world_class_login_screen.dart';
import 'package:lingafriq/screens/auth/world_class_signup_screen.dart';
import 'package:lingafriq/screens/auth/sign_in_options.dart';
import 'package:lingafriq/services/device_identity.dart';
import 'package:lingafriq/screens/tabs_view/tabs_view_material3.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';
import 'package:lingafriq/design/tokens.g.dart';
import 'package:lingafriq/widgets/responsive_safe_area.dart';
import 'package:lingafriq/widgets/lingafriq_ui_helpers.dart';
import 'package:lingafriq/widgets/animations/smooth_transitions.dart';
import 'package:lingafriq/services/games_learning_language_preload.dart';
import 'package:lingafriq/services/localization/dynamic_localization_service.dart';
import 'package:lingafriq/utils/structured_logger.dart';
import 'package:lingafriq/avatars/avatars.dart';
import 'package:lingafriq/models/onboarding_answers.dart';
import 'package:lingafriq/models/onboarding_state.dart';
import 'package:lingafriq/services/onboarding_state_service.dart';

import 'placement_test_screen.dart';

import 'package:lingafriq/services/offline/persisted_outbox_service.dart';
import 'package:lingafriq/services/connectivity_service.dart';
import 'package:lingafriq/providers/onboarding_provider.dart';
import 'package:lingafriq/providers/firebase_messaging_provider.dart';

import 'package:lingafriq/providers/tts_provider.dart';
import 'package:lingafriq/l10n/onboarding_ar_overlay.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';

part 'unified/shared_widgets.dart';
part 'unified/welcome_step.dart';
part 'unified/language_pick_step.dart';
part 'unified/reason_step.dart';
part 'unified/level_placement_step.dart';
part 'unified/daily_goal_step.dart';
part 'unified/first_win_step.dart';
part 'unified/birth_year_step.dart';
part 'unified/notifications_step.dart';
part 'unified/learning_style_step.dart';
part 'unified/tone_step.dart';
part 'unified/profile_step.dart';
part 'unified/save_progress_step.dart';
part 'unified/identity.dart';

/// Documented Modern Griot opacity roles — never invent ad-hoc alphas in UI.
abstract final class _GriotAlpha {
  /// Ghost border for inputs / quiet outlines (design system rule 3).
  static const double ghostBorder = 0.15;

  /// Soft selected fill over brandGold.
  static const double softSelected = 0.18;

  /// Selected chip / filter fill over brandGold.
  static const double chipSelected = 0.35;

  /// Progress track under coral fill.

  /// Back / icon button wash.
  static const double iconWash = 0.08;

  /// Gold accent border on value cards.
  static const double goldBorder = 0.55;

  /// Completing overlay scrim on onSurface.

  /// Signal-bar empty segment.
  static const double signalEmpty = 0.45;

  /// Ask-a-parent panel wash on primaryContainer.
}

/// Per-country child thresholds, mirroring node-backend
/// `src/config/agePolicy.ts` (the server re-verifies every band; P1-020).
/// Default 13; 16 where law requires. Counsel owns additions (for example
/// whether Nigeria's NDPA needs a different rule): add a row here and on the
/// server, never a hard-coded branch.
const Map<String, int> kChildThresholdByCountry = {'DE': 16};

/// Whether the device can reach the network. Onboarding never blocks on it:
/// answers save locally and sync through the outbox; this only drives the
/// offline notice. Overridable in tests.
final onboardingOnlineProvider = FutureProvider.autoDispose<bool>(
  (ref) => ConnectivityService.hasInternet(),
);

const int kDefaultChildThreshold = 13;
const int kAdultAge = 18;

int childThresholdFor(String? countryCode) =>
    kChildThresholdByCountry[countryCode?.toUpperCase()] ??
    kDefaultChildThreshold;

/// Birth year only. Age is counted conservatively (birthday not yet reached)
/// so a borderline learner always gets the safer band.
String? computeRegistrationAgeBand(int birthYear, {String? countryCode}) {
  final nowYear = DateTime.now().year;
  if (birthYear < 1900 || birthYear > nowYear) return null;
  final age = nowYear - birthYear - 1;
  if (age < 0) return null;
  if (age < childThresholdFor(countryCode)) return 'child';
  if (age < kAdultAge) return 'teen';
  return 'adult';
}

/// Display name already shown in the language picker, or the unlabeled
/// fallback when the code is not one of those picker languages.
String _onboardingLanguageDisplayName(String code) {
  switch (code) {
    case 'yo':
      return l10nEn().onboardingYoruba;
    case 'ha':
      return l10nEn().onboardingHausa;
    case 'ig':
      return l10nEn().onboardingIgbo;
    case 'tw':
      return l10nEn().onboardingTwi;
    case 'wo':
      return l10nEn().onboardingWolof;
    case 'pcm':
      return l10nEn().onboardingNigerianPidgin;
    case 'sw':
      return l10nEn().onboardingSwahili;
    case 'am':
      return l10nEn().onboardingAmharic;
    case 'zu':
      return l10nEn().onboardingZulu;
    case 'xh':
      return l10nEn().onboardingXhosa;
    case 'ar-maghreb':
      return l10nEn().onboardingDarija;
    case 'ber':
      return l10nEn().onboardingTamazight;
    default:
      return l10nEn().onboardingThisLanguage;
  }
}

/// Display name + first-lesson greeting keyed by learning-language code.
/// Languages without reviewed lesson greetings keep their picker name and
/// leave hear/tap/say/reminder empty. Does not invent Yoruba copy.
({String name, String hear, String tap, String say, String reminder})
_lessonCopyFor(String code) {
  switch (code) {
    case 'yo':
      return (
        name: 'Yoruba',
        hear: 'Báwo',
        tap: l10nEn().onboardingBWoNi,
        say: l10nEn().onboardingBWoHello,
        reminder: l10nEn().onboardingKR5MinutesOfYoruba,
      );
    case 'ha':
      return (
        name: 'Hausa',
        hear: 'Sannu',
        tap: 'Sannu',
        say: l10nEn().onboardingSannuHello,
        reminder: l10nEn().onboardingSannu5MinutesOfHausa,
      );
    case 'ig':
      return (
        name: 'Igbo',
        hear: 'Ndewo',
        tap: 'Ndewo',
        say: l10nEn().onboardingNdewoHello,
        reminder: l10nEn().onboardingNdewo5MinutesOfIgbo,
      );
    case 'sw':
      return (
        name: 'Swahili',
        hear: 'Habari',
        tap: 'Habari',
        say: l10nEn().onboardingHabariHello,
        reminder: l10nEn().onboardingHabari5MinutesOfSwahili,
      );
    case 'am':
      return (
        name: 'Amharic',
        hear: 'ሰላም',
        tap: 'ሰላም',
        say: l10nEn().onboardingHello,
        reminder: l10nEn().onboardingText5MinutesOfAmharic,
      );
    case 'zu':
      return (
        name: 'Zulu',
        hear: 'Sawubona',
        tap: 'Sawubona',
        say: l10nEn().onboardingSawubonaHello,
        reminder: l10nEn().onboardingSawubona5MinutesOfZulu,
      );
    default:
      return (
        name: _onboardingLanguageDisplayName(code),
        hear: '',
        tap: '',
        say: '',
        reminder: '',
      );
  }
}

/// Same lookup as [_lessonCopyFor]. Public so honesty tests can inspect copy.
({String name, String hear, String tap, String say, String reminder})
lessonCopyFor(String code) => _lessonCopyFor(code);

/// Same lookup as [_quickCheckWords]. Public so honesty tests can inspect words.
List<String> quickCheckWords(String code) => _quickCheckWords(code);

Duration _motionDuration(BuildContext context, Duration normal) {
  return MediaQuery.disableAnimationsOf(context) ? Duration.zero : normal;
}

Duration _motionDelay(BuildContext context, Duration normal) {
  return MediaQuery.disableAnimationsOf(context) ? Duration.zero : normal;
}

/// Spoken lines from the Kijiji welcome, in the order that screen shows them.
///
/// These are the village-arrival lines only. Form labels, raw option ids, and
/// the three self-report placement prompts stay out of this list.
List<String> kijijiVillageStoryLines(AppLocalizations l10n) => [
  l10n.onboardingWelcomeToKijijiChaLugha,
  l10n.onboardingTheLanguageVillageYourJourneyBegins,
  l10n.onboardingWelcomeTravelerIAmPaLingafriq,
  l10n.onboardingTellMeWhoAreYou,
  l10n.onboardingWhyAreYouLearning,
  l10n.onboardingIAmAdisaTheWeaverChoose,
  l10n.onboardingIAmNuruTheRhythmMaster,
  l10n.onboardingIAmZawadiKeeperOfTime,
  l10n.onboardingChooseYourPath,
  l10n.onboardingIAmAminaTheGriotHow,
  l10n.onboardingIAmTheHealerLetMe,
  l10n.onboardingBuildYourClan,
  l10n.onboardingALearnerWithoutANameIs,
  l10n.onboardingLetUsSeeWhereYouStand,
];

/// Stored onboarding `learning_language`, or null when the learner has not
/// chosen one. Blank values stay missing. Does not invent Yoruba (`yo`).
String? storedOnboardingLearningLanguage(Object? value) {
  if (value is! String) return null;
  final trimmed = value.trim();
  if (trimmed.isEmpty) return null;
  return trimmed;
}

/// Page index of the language pick step, or null when that step is not asked.
int? unifiedOnboardingLanguagePageIndex(List<String> reask) {
  var index = 0;
  bool ask(Iterable<String> keys) => reask.isEmpty || keys.any(reask.contains);
  if (reask.isEmpty) index += 1;
  if (ask(const ['proficiency_language', 'learning_language'])) return index;
  return null;
}

/// How many steps [UnifiedOnboardingScreen] builds for [reask].
///
/// The screen asserts this stays equal to the step list so a saved step
/// index still points at the same question after a restart.
int unifiedOnboardingStepCount(List<String> reask) {
  var count = 0;
  bool ask(Iterable<String> keys) => reask.isEmpty || keys.any(reask.contains);
  if (reask.isEmpty) count += 1;
  if (ask(const ['proficiency_language', 'learning_language'])) count += 1;
  if (ask(const ['primary_goal', 'learning_reasons'])) count += 1;
  if (reask.isEmpty) count += 1;
  if (ask(const ['self_reported_level']) || reask.isEmpty) count += 1;
  if (ask(const ['daily_duration_minutes'])) count += 1;
  if (ask(const ['age_category'])) count += 1;
  if (ask(const ['preferred_time_of_day', 'reminders_enabled'])) count += 1;
  if (ask(const ['learning_style'])) count += 1;
  if (ask(const ['app_tone', 'gamification_level'])) count += 1;
  if (reask.isEmpty) count += 2;
  return count;
}

Future<OnboardingStateException?> _saveOnboardingStep(
  WidgetRef ref, {
  required int step,
  required Map<String, dynamic> answer,
  bool replace = false,
}) async {
  final prefs = ref.read(sharedPreferencesProvider).prefs;
  final saved = await OnboardingStateService(prefs)
      .saveStep(step: step, answer: answer, replace: replace);
  return saved.error;
}

/// Unified Onboarding — reference-led flow (Finch + Speak + Duolingo + Opal + Headspace).
///
/// Recipe order (second pass): Welcome → Language → Goal(+daily) → Level →
/// First win → Account/age/sign-in → Notifications → remaining prefs → profile.
/// All existing onboarding answer keys are preserved and wired through
/// SharedPreferences + onboarding_provider + outbox sync.
class UnifiedOnboardingScreen extends HookConsumerWidget {
  const UnifiedOnboardingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.read(sharedPreferencesProvider).prefs;
    final reask = prefs.getStringList('onboarding_reask') ?? const <String>[];
    final placed = placeOnboardingResume(
      OnboardingStateService(prefs).read(),
      stepCount: unifiedOnboardingStepCount(reask),
    );
    final storedLanguage = storedOnboardingLearningLanguage(
      placed.answers['learning_language'],
    );
    final languagePage = unifiedOnboardingLanguagePageIndex(reask);
    // Language stays required: a later saved step without a chosen language
    // reopens the language pick instead of inventing Yoruba.
    final resumePage =
        storedLanguage == null &&
            languagePage != null &&
            placed.pageIndex > languagePage
        ? languagePage
        : placed.pageIndex;
    final pageController = usePageController(initialPage: resumePage);
    final currentStep = useState(resumePage);
    final onboardingData = useState<Map<String, dynamic>>(
      Map<String, dynamic>.from(placed.answers),
    );
    final savedStateError = useState<OnboardingStateException?>(placed.error);
    bool ask(Iterable<String> keys) =>
        reask.isEmpty || keys.any(reask.contains);
    final isCompleting = useState(false);
    final failedChoice = useState<_AccountChoice?>(null);
    final pendingChoice = useState<_AccountChoice?>(null);
    final villageStoryOpen = useState(false);

    final animationController = useAnimationController(
      duration: const Duration(milliseconds: 800),
    );

    useEffect(() {
      animationController.forward();
      return null;
    }, []);

    final stepCount = <int>[0];
    // All redesigned steps sit on warm parchment (Modern Griot surface) so
    // chrome uses dark on-surface tokens for AA contrast.
    final stepsLight = <bool>[];
    final stepsAllowSkip = <bool>[];
    final steps = <Widget>[];

    void addStep(Widget step, {bool light = true, bool allowSkip = false}) {
      stepsLight.add(light);
      stepsAllowSkip.add(allowSkip);
      steps.add(step);
    }

    void capture(Map<String, dynamic> data) => _captureOnboardingAnswer(
      data,
      onboardingData,
      pageController,
      currentStep,
      animationController,
      stepsLength: () => stepCount[0],
      reask: reask,
      context: context,
      ref: ref,
      savedStateError: savedStateError,
    );
    String? language() => storedOnboardingLearningLanguage(
      onboardingData.value['learning_language'],
    );

    Future<void> rememberChosenLanguage(Map<String, dynamic> data) async {
      final chosen = storedOnboardingLearningLanguage(
        data['learning_language'],
      );
      if (chosen == null) return;
      final service = OnboardingStateService(prefs);
      final current = service.read();
      final step = currentStep.value + 1;
      final existing = current.state?.answersByStep[step] ?? const {};
      final failure = await _saveOnboardingStep(
        ref,
        step: step,
        answer: {
          for (final entry in existing.entries) entry.key: entry.value,
          ...data,
          'learning_language': chosen,
        },
        replace: savedStateError.value != null && currentStep.value == 0,
      );
      if (!context.mounted) return;
      if (failure != null) {
        savedStateError.value = failure;
        return;
      }
      onboardingData.value = {
        ...onboardingData.value,
        ...data,
        'learning_language': chosen,
      };
    }

    Widget withLearningLanguage(Widget Function(String code) buildStep) {
      final code = language();
      if (code == null) {
        return _LanguagePickStep(onNext: rememberChosenLanguage);
      }
      return buildStep(code);
    }

    // Reference order (pack second pass, Duolingo web 15–26): language →
    // reason → level → daily goal → first win → age → reminders → make it
    // yours → profile → save progress. One question per screen.
    if (reask.isEmpty) {
      addStep(
        _WelcomeStep(
          onNext: () async {
            final failure = await _saveOnboardingStep(
              ref,
              step: currentStep.value + 1,
              answer: const {},
              replace: savedStateError.value != null && currentStep.value == 0,
            );
            if (!context.mounted) return;
            if (failure != null) {
              savedStateError.value = failure;
              return;
            }
            _goToNext(
              context,
              pageController,
              currentStep,
              animationController,
            );
          },
          onHaveAccount: () {
            ref
                .read(navigationProvider)
                .navigateOffAll(const WorldClassLoginScreen());
          },
        ),
      );
    }
    if (ask(const ['proficiency_language', 'learning_language'])) {
      addStep(_LanguagePickStep(onNext: capture), allowSkip: true);
    }
    if (ask(const ['primary_goal', 'learning_reasons'])) {
      addStep(
        withLearningLanguage(
          (code) => _ReasonStep(onNext: capture, learningLanguage: code),
        ),
      );
    }
    // First useful step: speak one greeting before level, daily goal, or
    // other preference forms (F-148 long forms before value).
    if (reask.isEmpty) {
      addStep(
        withLearningLanguage(
          (code) => _FirstWinStep(learningLanguage: code, onNext: capture),
        ),
      );
    }
    if (ask(const ['self_reported_level']) || reask.isEmpty) {
      addStep(
        withLearningLanguage(
          (code) =>
              _LevelPlacementStep(learningLanguage: code, onNext: capture),
        ),
      );
    }
    if (ask(const ['daily_duration_minutes'])) {
      addStep(_DailyGoalStep(onNext: capture));
    }
    if (ask(const ['age_category'])) {
      addStep(_BirthYearStep(onNext: capture));
    }
    if (ask(const ['preferred_time_of_day', 'reminders_enabled'])) {
      addStep(
        withLearningLanguage(
          (code) => _NotificationsStep(
            dailyMinutes:
                onboardingData.value['daily_duration_minutes'] as int? ?? 10,
            learningLanguage: code,
            onNext: capture,
          ),
        ),
      );
    }
    if (ask(const ['learning_style'])) {
      addStep(_LearningStyleStep(onNext: capture), allowSkip: true);
    }
    if (ask(const ['app_tone', 'gamification_level'])) {
      addStep(_ToneStep(onNext: capture), allowSkip: true);
    }
    if (reask.isEmpty) {
      addStep(
        _ProfileStep(
          onboardingData: onboardingData.value,
          onComplete: () => capture(const {}),
          onSkip: () => capture(const {}),
        ),
      );
      addStep(
        _SaveProgressStep(
          busy: isCompleting.value,
          busyChoice: isCompleting.value ? pendingChoice.value : null,
          wordsLearned: onboardingData.value['first_win_words'] as int? ?? 0,
          learnCode: onboardingData.value['learning_language'] as String?,
          failedChoice: failedChoice.value,
          onChoose: (choice) async {
            if (isCompleting.value) return;
            if (choice != _AccountChoice.later) {
              var online = true;
              try {
                online = await ref.read(onboardingOnlineProvider.future);
              } catch (_) {}
              if (!online) {
                // Sign-in needs a connection: show the error, not a spinner.
                failedChoice.value = choice;
                return;
              }
            }
            if (!context.mounted) return;
            final failure = await _saveOnboardingStep(
              ref,
              step: currentStep.value + 1,
              answer: {
                'account_choice': choice.name,
                'account_skipped': choice == _AccountChoice.later,
              },
              replace: savedStateError.value != null && currentStep.value == 0,
            );
            if (!context.mounted) return;
            if (failure != null) {
              savedStateError.value = failure;
              return;
            }
            failedChoice.value = null;
            pendingChoice.value = choice;
            isCompleting.value = true;
            try {
              await _completeOnboarding(
                {
                  ...onboardingData.value,
                  'account_choice': choice.name,
                  'account_skipped': choice == _AccountChoice.later,
                },
                context,
                ref,
                destination: _destinationFor(
                  choice,
                  learnCode:
                      onboardingData.value['learning_language'] as String?,
                  total: steps.length,
                ),
              );
            } finally {
              if (context.mounted) isCompleting.value = false;
            }
          },
        ),
      );
    }

    stepCount[0] = steps.length;
    assert(steps.length == unifiedOnboardingStepCount(reask));
    final totalSteps = steps.length;

    return Scaffold(
      backgroundColor: ModernGriotColors.surface,
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: Stack(
          children: [
            PageView.builder(
              controller: pageController,
              physics: const NeverScrollableScrollPhysics(),
              onPageChanged: (index) {
                currentStep.value = index;
                HapticFeedback.lightImpact();
                animationController.reset();
                animationController.forward();
              },
              itemCount: totalSteps,
              itemBuilder: (context, index) => steps[index],
            ),
            if (totalSteps > 0)
              _buildProgressIndicator(
                context,
                ref,
                currentStep.value,
                totalSteps,
                isLightBackground: stepsLight[currentStep.value],
                accentCode:
                    onboardingData.value['learning_language'] as String?,
                allowSkip: stepsAllowSkip[currentStep.value],
                onBack: (!isCompleting.value && currentStep.value > 0)
                    ? () => _goToPrevious(
                        context,
                        pageController,
                        currentStep,
                        animationController,
                      )
                    : null,
                onSkip: isCompleting.value
                    ? null
                    : () => _skipOnboarding(context, ref),
              ),
            if (savedStateError.value != null)
              Positioned(
                top:
                    MediaQuery.of(context).padding.top +
                    (ModernGriotSpacing.xl + ModernGriotSpacing.lg).h,
                left: ModernGriotSpacing.sm.w,
                right: ModernGriotSpacing.sm.w,
                child: Semantics(
                  liveRegion: true,
                  container: true,
                  child: Material(
                    key: const ValueKey('onboarding-state-unreadable'),
                    color: ModernGriotColors.onSurface,
                    borderRadius: BorderRadius.circular(ModernGriotRadius.md),
                    child: Padding(
                      padding: EdgeInsets.all(ModernGriotSpacing.sm.w),
                      child: Text(
                        l10nOf(context).onboardingTheSavedAnswersCouldNotBeRead,
                        style: ModernGriotTypography.bodyMedium(
                          context: context,
                          color: ModernGriotColors.surface,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            if (reask.isEmpty &&
                currentStep.value == 0 &&
                !villageStoryOpen.value)
              Positioned(
                // Below the progress bar so the labelled control never covers it.
                top:
                    MediaQuery.of(context).padding.top +
                    ModernGriotSpacing.xxs.h +
                    20,
                right: ModernGriotSpacing.sm.w,
                child: _VillageStoryButton(
                  onPressed: () => villageStoryOpen.value = true,
                ),
              ),
            if (villageStoryOpen.value)
              Positioned.fill(
                child: KijijiVillageStoryPanel(
                  onClose: () => villageStoryOpen.value = false,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressIndicator(
    BuildContext context,
    WidgetRef ref,
    int current,
    int total, {
    required bool isLightBackground,
    required bool allowSkip,
    VoidCallback? onBack,
    VoidCallback? onSkip,
    String? accentCode,
  }) => Positioned(
    top: MediaQuery.of(context).padding.top + ModernGriotSpacing.xxs.h,
    left: 0,
    right: 0,
    child: _OnboardingTopBar(
      current: current,
      total: total,
      isLightBackground: isLightBackground,
      allowSkip: allowSkip,
      onBack: onBack,
      onSkip: onSkip,
      accentCode: accentCode,
    ),
  );

  void _goToNext(
    BuildContext context,
    PageController controller,
    ValueNotifier<int> step,
    AnimationController anim,
  ) {
    step.value++;
    _turnPage(context, controller, step.value, 400.ms, Curves.easeInOut);
  }

  /// Animated page turn, or an instant jump under reduce-motion
  /// (PageController.animateToPage asserts on a zero duration).
  static void _turnPage(
    BuildContext context,
    PageController controller,
    int page,
    Duration normal,
    Curve curve,
  ) {
    final duration = _motionDuration(context, normal);
    if (duration == Duration.zero) {
      controller.jumpToPage(page);
    } else {
      controller.animateToPage(page, duration: duration, curve: curve);
    }
  }

  Future<void> _captureOnboardingAnswer(
    Map<String, dynamic> data,
    ValueNotifier<Map<String, dynamic>> onboardingData,
    PageController pageController,
    ValueNotifier<int> currentStep,
    AnimationController animationController, {
    required int Function() stepsLength,
    required List<String> reask,
    required BuildContext context,
    required WidgetRef ref,
    required ValueNotifier<OnboardingStateException?> savedStateError,
  }) async {
    final failure = await _saveOnboardingStep(
      ref,
      step: currentStep.value + 1,
      answer: data,
      replace: savedStateError.value != null && currentStep.value == 0,
    );
    if (!context.mounted) return;
    if (failure != null) {
      savedStateError.value = failure;
      return;
    }
    onboardingData.value = {...onboardingData.value, ...data};
    if (reask.isNotEmpty && currentStep.value + 1 >= stepsLength()) {
      await _completeOnboarding(onboardingData.value, context, ref);
      return;
    }
    _goToNext(context, pageController, currentStep, animationController);
  }

  void _goToPrevious(
    BuildContext context,
    PageController controller,
    ValueNotifier<int> step,
    AnimationController anim,
  ) {
    if (step.value <= 0) return;
    step.value--;
    _turnPage(context, controller, step.value, 300.ms, Curves.easeOut);
  }

  static Future<void> _skipOnboarding(
    BuildContext context,
    WidgetRef ref,
  ) async {
    try {
      final prefs = ref.read(sharedPreferencesProvider).prefs;
      await prefs.setString('onboarding_complete', 'true');
      await prefs.setBool('onboarding_seen', true);
      if (context.mounted) {
        ref
            .read(navigationProvider)
            .navigateOffAll(const WorldClassLoginScreen());
      }
    } catch (e) {
      logger.warn('Skip onboarding failed', error: e);
      if (context.mounted) {
        ref
            .read(navigationProvider)
            .navigateOffAll(const WorldClassLoginScreen());
      }
    }
  }

  /// Where each save-progress choice lands. Signed-in users skip auth.
  static Widget? _destinationFor(
    _AccountChoice choice, {
    String? learnCode,
    int total = 1,
  }) => switch (choice) {
    _AccountChoice.google || _AccountChoice.apple => SignInOptionsScreen(
      googleIdToken: DeviceIdentity.googleIdToken,
      appleIdToken: DeviceIdentity.appleIdToken,
      autoStart: choice == _AccountChoice.google
          ? SignInAutoStart.google
          : SignInAutoStart.apple,
      topBar: _SignInTopBar(total: total, accentCode: learnCode),
      hero: _SignInHero(code: learnCode),
    ),
    _AccountChoice.email => const WorldClassSignupScreen(),
    _AccountChoice.signIn => const WorldClassLoginScreen(),
    _AccountChoice.later => null,
  };

  static Future<void> _completeOnboarding(
    Map<String, dynamic> data,
    BuildContext context,
    WidgetRef ref, {
    Widget? destination,
  }) async {
    final prefs = ref.read(sharedPreferencesProvider).prefs;

    try {
      await prefs.setString('onboarding_complete', 'true');
      await prefs.setString(
        'onboarding_data',
        OnboardingAnswers.encodeStored(
          prefs.getString('onboarding_data'),
          data,
        ),
      );
      await prefs.remove('onboarding_reask');
      await prefs.setBool('onboarding_seen', true);
      if (data.containsKey('account_skipped')) {
        await prefs.setBool(
          'onboarding_account_skipped',
          data['account_skipped'] == true,
        );
      }
    } catch (e) {
      logger.error('Error saving onboarding completion locally', error: e);
    }

    var isOnline = true;
    try {
      isOnline = await ref.read(onboardingOnlineProvider.future);
      await PersistedOutboxService.instance.enqueue(
        type: 'onboarding_sync',
        data: {...data, 'completed_at': DateTime.now().toIso8601String()},
      );
    } catch (e) {
      logger.warn('Backend sync failed for onboarding completion', error: e);
    }
    if (!isOnline && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: ModernGriotColors.onSurface,
          content: Text(
            l10nOf(context).onboardingYouReOfflineRightNowBut,
            style: ModernGriotTypography.bodyMedium(
              context: context,
              color: ModernGriotColors.surface,
            ),
          ),
          duration: const Duration(seconds: 4),
        ),
      );
    }

    final learningLanguage = data['learning_language'] as String?;
    if (learningLanguage != null &&
        context.mounted &&
        data['self_reported_level'] == 'unsure') {
      try {
        final alreadyPrompted =
            prefs.getBool('placement_test_prompt_shown') ?? false;
        if (!alreadyPrompted) {
          final shouldTakeTest = await showDialog<bool>(
            context: context,
            builder: (dialogContext) {
              return AlertDialog(
                backgroundColor: ModernGriotColors.surfaceContainerLowest,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(ModernGriotRadius.xl),
                ),
                title: Text(
                  l10nOf(context).onboardingTakeAQuickPlacementTest,
                  style: ModernGriotTypography.titleLarge(
                    context: dialogContext,
                    color: ModernGriotColors.onSurface,
                  ),
                ),
                content: Text(
                  l10nOf(context)
                      .onboardingWeLlAskAFewShort(learningLanguage.toString()),
                  style: ModernGriotTypography.bodyMedium(
                    context: dialogContext,
                    color: _captionInk,
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext, false),
                    child: Text(
                      l10nOf(context).onboardingMaybeLater,
                      style: ModernGriotTypography.labelLarge(
                        context: dialogContext,
                        color: _captionInk,
                      ),
                    ),
                  ),
                  FilledButton(
                    onPressed: () => Navigator.pop(dialogContext, true),
                    style: FilledButton.styleFrom(
                      backgroundColor: ModernGriotColors.brandGold,
                      foregroundColor: ModernGriotColors.onBrandGold,
                      minimumSize: const Size(
                        ModernGriotLayout.minTouchTarget,
                        ModernGriotLayout.minTouchTarget,
                      ),
                    ),
                    child: Text(l10nOf(context).onboardingTakeTheTest),
                  ),
                ],
              );
            },
          );

          await prefs.setBool('placement_test_prompt_shown', true);

          if (shouldTakeTest == true && context.mounted) {
            await Navigator.push(
              context,
              SmoothPageRoute.platform(
                child: PlacementTestScreen(language: learningLanguage),
              ),
            );
          }
        }
      } catch (e) {
        logger.warn('Error showing placement test option', error: e);
      }
    }

    if (context.mounted) {
      final currentUser = ref.read(userProvider);
      final token = ref.read(apiProvider.notifier).token;
      final isLoggedIn = currentUser != null && (token?.isNotEmpty ?? false);

      final nextScreen = isLoggedIn
          ? const TabsViewMaterial3()
          : destination ?? const WorldClassLoginScreen();
      if (!isLoggedIn && nextScreen is SignInOptionsScreen) {
        // Keep onboarding underneath so sign-in's back returns to this step.
        unawaited(
          Navigator.of(context)
              .push(SmoothPageRoute.platform(child: nextScreen)),
        );
        return;
      }
      Navigator.of(context).pushAndRemoveUntil(
        SmoothPageRoute.platform(child: nextScreen),
        (route) => false,
      );
    }
  }
}

// =============================================================================
// Shared chrome
// =============================================================================

/// Back + bead progress + skip; shared by every step and by sign-in.
class _OnboardingTopBar extends StatelessWidget {
  const _OnboardingTopBar({
    required this.current,
    required this.total,
    this.isLightBackground = true,
    this.allowSkip = false,
    this.onBack,
    this.onSkip,
    this.accentCode,
  });

  final int current;
  final int total;
  final bool isLightBackground;
  final bool allowSkip;
  final VoidCallback? onBack;
  final VoidCallback? onSkip;
  final String? accentCode;

  @override
  Widget build(BuildContext context) {
    final Color foregroundColor = isLightBackground
        ? ModernGriotColors.onSurface
        : ModernGriotColors.surface;
    final Color progressFillColor = _accentFor(accentCode);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: ModernGriotSpacing.sm.w),
      child: Row(
        children: [
          if (onBack != null)
            Semantics(
              label: _bidi(
                context,
                l10nOf(context).onboardingGoBackToThePreviousStep,
              ),
              button: true,
              child: IconButton(
                onPressed: onBack,
                icon: IconTheme(
                  data: IconThemeData(
                    color: foregroundColor,
                    size: ModernGriotSpacing.lg.sp,
                  ),
                  child: const BackButtonIcon(),
                ),
                style: IconButton.styleFrom(
                  backgroundColor: foregroundColor.withValues(
                    alpha: _GriotAlpha.iconWash,
                  ),
                  minimumSize: const Size(
                    ModernGriotLayout.minTouchTarget,
                    ModernGriotLayout.minTouchTarget,
                  ),
                ),
              ),
            )
          else
            SizedBox(width: ModernGriotLayout.minTouchTarget.w),
          Expanded(
            child: Semantics(
              label: _bidi(
                context,
                l10nOf(context).onboardingOnboardingProgress,
              ),
              value: _tr(
                context,
                l10nOf(context).onboardingStepValueOfTotal(
                  '${current + 1}',
                  total.toString(),
                ),
                onboardingArStep(current + 1, total),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: ModernGriotSpacing.xs.w,
                ),
                child: SizedBox(
                  height: 12,
                  child: CustomPaint(
                    painter: _BeadProgressPainter(
                      current: current,
                      total: total,
                      accent: progressFillColor,
                      track: foregroundColor.withValues(alpha: 0.38),
                      rtl: Directionality.of(context) == TextDirection.rtl,
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (allowSkip)
            Semantics(
              label: _bidi(context, l10nOf(context).onboardingSkipOnboarding),
              button: true,
              child: TextButton(
                onPressed: onSkip,
                style: TextButton.styleFrom(
                  minimumSize: const Size(
                    ModernGriotLayout.minTouchTarget,
                    ModernGriotLayout.minTouchTarget,
                  ),
                ),
                child: Text(
                  _bidi(context, l10nOf(context).onboardingSkip),
                  style: ModernGriotTypography.labelLarge(
                    context: context,
                    color: foregroundColor,
                  ),
                ),
              ),
            )
          else
            SizedBox(width: ModernGriotLayout.minTouchTarget.w),
        ],
      ),
    );
  }
}

class _SignInTopBar extends StatelessWidget {
  const _SignInTopBar({required this.total, this.accentCode});
  final int total;
  final String? accentCode;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(top: ModernGriotSpacing.xxs.h),
    child: _OnboardingTopBar(
      current: total - 1,
      total: total,
      accentCode: accentCode,
      onBack: () => Navigator.of(context).maybePop(),
    ),
  );
}

/// Opens the Kijiji village story from the welcome step.
class _VillageStoryButton extends StatelessWidget {
  const _VillageStoryButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final label = l10nOf(context).onboardingWelcomeToKijijiChaLugha;
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
      child: Semantics(
        label: _bidi(context, label),
        button: true,
        child: ExcludeSemantics(
          child: TextButton.icon(
            key: const ValueKey('village-story-open'),
            onPressed: onPressed,
            icon: const Icon(Icons.auto_stories_outlined, size: 20),
            label: Text(_bidi(context, label.replaceAll('\n', ' '))),
            style: TextButton.styleFrom(
              foregroundColor: ModernGriotColors.onSurface,
              minimumSize: const Size(
                ModernGriotLayout.minTouchTarget,
                ModernGriotLayout.minTouchTarget,
              ),
              padding: EdgeInsets.symmetric(
                horizontal: ModernGriotSpacing.sm.w,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Optional village-arrival panel. Closing it returns to the same step.
class KijijiVillageStoryPanel extends StatelessWidget {
  const KijijiVillageStoryPanel({required this.onClose, super.key});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final lines = kijijiVillageStoryLines(l10nOf(context));
    return Material(
      key: const ValueKey('village-story-panel'),
      color: ModernGriotColors.surface,
      child: ResponsiveSafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: ModernGriotSpacing.lg.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var index = 0; index < lines.length; index++) ...[
                        if (index > 0)
                          SizedBox(height: ModernGriotSpacing.sm.h),
                        Text(
                          _bidi(context, lines[index]),
                          key: ValueKey('village-story-line-$index'),
                          style: index == 0
                              ? ModernGriotTypography.titleMedium(
                                  context: context,
                                  color: ModernGriotColors.onSurface,
                                )
                              : ModernGriotTypography.bodyMedium(
                                  context: context,
                                  color: ModernGriotColors.onSurface,
                                ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              TextButton(
                key: const ValueKey('village-story-close'),
                onPressed: onClose,
                style: TextButton.styleFrom(
                  minimumSize: const Size(
                    double.infinity,
                    ModernGriotLayout.minTouchTarget,
                  ),
                ),
                child: Text(
                  _bidi(context, l10nOf(context).onboardingSkipForNow),
                  style: ModernGriotTypography.labelLarge(
                    context: context,
                    color: ModernGriotColors.onSurface,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
