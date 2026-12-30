import 'package:flutter/material.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/screens/safety/community_guidelines_screen.dart';
import 'package:lingafriq/widgets/privacy/voice_retention_tile.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lingafriq/utils/pan_african_design_system.dart';
import 'package:lingafriq/providers/api_provider.dart';
import 'package:lingafriq/widgets/responsive_safe_area.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:lingafriq/services/lens/lens_privacy_policy.dart';
import 'package:lingafriq/screens/settings/data_export_screen.dart';
import 'package:lingafriq/screens/settings/privacy_policy_screen.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';

const String voiceStorageConsentApiPath = '/api/v2/voice-storage';
const String trainingContributionConsentApiPath = '/api/v2/training-contribution';

/// Privacy Settings Screen - Pan-African Design System
class PrivacySettingsScreen extends HookConsumerWidget {
  const PrivacySettingsScreen({super.key});

  static const String _prefAnalytics = 'privacy_analytics_enabled';
  static const String _prefDataSharing = 'privacy_data_sharing_enabled';
  static const String _prefPersonalizedAds = 'privacy_personalized_ads_enabled';
  static const String _prefLocationTracking = 'privacy_location_tracking_enabled';
  static const String _prefProfileVisibility = 'privacy_profile_visibility';
  static const String _prefActivityStatus = 'privacy_activity_status_enabled';
  static const String _prefAgeCategory = 'age_category';
  static const String _prefGuardianVoiceStorage =
      'guardian_voice_storage_consent_recorded';

  Future<void> _savePreference(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  bool? _storedBool(Map<String, dynamic> remote, String key) {
    final value = remote[key];
    return value is bool ? value : null;
  }

  String _storedVisibility(Map<String, dynamic> remote) {
    final value = remote['profile_visibility'];
    if (value is String &&
        (value == 'public' || value == 'friends' || value == 'private')) {
      return value;
    }
    return '';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;
    final api = ref.read(apiProvider.notifier);

    final analyticsEnabled = useState<bool?>(null);
    final dataSharingEnabled = useState<bool?>(null);
    final personalizedAdsEnabled = useState<bool?>(null);
    final locationTrackingEnabled = useState<bool?>(null);
    final profileVisibility = useState<String>('');
    final activityStatusEnabled = useState<bool?>(null);
    final villagePresenceSharing = useState<String>('');
    final villagePresenceMinorLocked = useState(false);
    final voiceStorageEnabled = useState<bool>(false);
    final voiceConsentVersion = useState<String?>(null);
    final voiceConsentCopy = useState<String?>(null);
    final voiceWithdrawing = useState(false);
    final trainingContributionEnabled = useState<bool>(false);
    final trainingConsentVersion = useState<String?>(null);
    final trainingConsentCopy = useState<String?>(null);
    final trainingOffered = useState<bool>(true);
    final trainingWithdrawing = useState(false);
    final isLoading = useState(true);
    final loadFailed = useState(false);
    final minorPrivacyLocked = useState(false);
    final minorPrivacyReason = useState<String?>(null);

    Future<void> loadSettings(ApiProvider api) async {
      isLoading.value = true;
      loadFailed.value = false;
      analyticsEnabled.value = null;
      dataSharingEnabled.value = null;
      personalizedAdsEnabled.value = null;
      locationTrackingEnabled.value = null;
      activityStatusEnabled.value = null;
      profileVisibility.value = '';
      villagePresenceSharing.value = '';
      villagePresenceMinorLocked.value = false;
      minorPrivacyLocked.value = false;
      minorPrivacyReason.value = null;

      Map<String, dynamic>? remote;
      try {
        remote = await api.getUserPreferences();
      } catch (_) {
        remote = null;
      }
      if (remote == null) {
        // Server unreachable: keep the Retry state for the server-backed
        // switches, but still load and show the practice-recordings consent,
        // which has its own endpoint.
        loadFailed.value = true;
      }

      if (remote != null) {
      analyticsEnabled.value = _storedBool(remote, 'analytics');
      dataSharingEnabled.value = _storedBool(remote, 'data_sharing');
      personalizedAdsEnabled.value = _storedBool(remote, 'personalized_ads');
      locationTrackingEnabled.value = _storedBool(remote, 'location_tracking');
      activityStatusEnabled.value = _storedBool(remote, 'activity_status');
      profileVisibility.value = _storedVisibility(remote);
      final storedVillageSharing = remote['village_presence_sharing'];
      villagePresenceSharing.value = storedVillageSharing is String &&
              (storedVillageSharing == 'public' ||
                  storedVillageSharing == 'friends' ||
                  storedVillageSharing == 'private')
          ? storedVillageSharing
          : 'friends';
      villagePresenceMinorLocked.value =
          remote['village_presence_minor_locked'] == true;
      if (villagePresenceMinorLocked.value &&
          villagePresenceSharing.value == 'public') {
        villagePresenceSharing.value = 'friends';
      }
      minorPrivacyLocked.value = remote['minor_privacy_locked'] == true;
      minorPrivacyReason.value =
          remote['minor_privacy_reason'] as String? ??
              (minorPrivacyLocked.value
                  ? 'Your profile stays private while you learn.'
                  : null);
      if (minorPrivacyLocked.value) {
        profileVisibility.value = 'private';
        locationTrackingEnabled.value = false;
      }
      if (analyticsEnabled.value != null) {
        await _savePreference(_prefAnalytics, analyticsEnabled.value!);
      }
      if (dataSharingEnabled.value != null) {
        await _savePreference(_prefDataSharing, dataSharingEnabled.value!);
      }
      if (personalizedAdsEnabled.value != null) {
        await _savePreference(
          _prefPersonalizedAds,
          personalizedAdsEnabled.value!,
        );
      }
      if (locationTrackingEnabled.value != null) {
        await _savePreference(
          _prefLocationTracking,
          locationTrackingEnabled.value!,
        );
      }
      if (activityStatusEnabled.value != null) {
        await _savePreference(
          _prefActivityStatus,
          activityStatusEnabled.value!,
        );
      }
      if (profileVisibility.value.isNotEmpty) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_prefProfileVisibility, profileVisibility.value);
      }
      }
      try {
        final voiceRes = await ApiService.get('$voiceStorageConsentApiPath/status');
        final voiceData = voiceRes.data;
        if (voiceData is Map) {
          final consent = voiceData['consent'];
          if (consent is Map) {
            voiceStorageEnabled.value = consent['store_enabled'] == true;
          }
          voiceConsentVersion.value =
              voiceData['consent_text_version'] as String?;
          voiceConsentCopy.value = voiceData['consent_copy'] as String?;
        }
      } catch (_) {
        // Offline — default remains off (delete-after-scoring).
      }
      try {
        final prefs = await SharedPreferences.getInstance();
        final ageCategory = prefs.getString(_prefAgeCategory) ??
            prefs.getString('onboarding_age_category');
        final privacyCtx = lensPrivacyContextFromPrefs(ageCategory: ageCategory);
        final trainingRes = await ApiService.get(
          '$trainingContributionConsentApiPath/status',
        );
        final trainingData = trainingRes.data;
        if (trainingData is Map) {
          final consent = trainingData['consent'];
          if (consent is Map) {
            trainingContributionEnabled.value =
                consent['contribute_enabled'] == true;
          }
          trainingConsentVersion.value =
              trainingData['consent_text_version'] as String?;
          trainingConsentCopy.value = trainingData['consent_copy'] as String?;
          final offered = trainingData['offered_to_learner'];
          trainingOffered.value =
              offered != false && !privacyCtx.isMinor;
        }
      } catch (_) {
        trainingOffered.value = false;
      }
      isLoading.value = false;
    }

    Future<bool> guardianVoiceStorageApproved(BuildContext context) async {
      final approved = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Guardian approval needed'),
          content: const Text(
            'Learners under 18 need a parent or guardian to approve storing practice recordings. '
            'Only turn this on if your guardian has agreed in the Family hub.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Not yet'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Guardian approved'),
            ),
          ],
        ),
      );
      if (approved == true) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool(_prefGuardianVoiceStorage, true);
      }
      return approved == true;
    }

    Future<void> updateTrainingContribution(bool value, BuildContext context) async {
      HapticFeedback.selectionClick();
      if (!trainingOffered.value) return;
      if (!voiceStorageEnabled.value && value) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Turn on practice recording storage first, then you can choose to help train our speech models.',
              ),
            ),
          );
        }
        return;
      }
      if (!value) {
        trainingWithdrawing.value = true;
        try {
          await ApiService.post('$trainingContributionConsentApiPath/withdraw');
          trainingContributionEnabled.value = false;
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'We removed your clips from future training runs and queued any saved ones for removal.',
                ),
              ),
            );
          }
        } catch (_) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'We could not update training contribution right now. Try again when you are online.',
                ),
              ),
            );
          }
        } finally {
          trainingWithdrawing.value = false;
        }
        return;
      }

      final version = trainingConsentVersion.value;
      if (version == null || version.isEmpty) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Training contribution settings need a connection. Try again when you are online.',
              ),
            ),
          );
        }
        return;
      }

      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Help improve speech models?'),
          content: Text(
            trainingConsentCopy.value ??
                'Your stored practice recordings may be used to train speech models. You can turn this off anytime.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Not now'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('I agree'),
            ),
          ],
        ),
      );
      if (confirmed != true) return;

      try {
        await ApiService.post(
          '$trainingContributionConsentApiPath/opt-in',
          data: {'consent_text_version': version},
        );
        trainingContributionEnabled.value = true;
      } catch (_) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'We could not save your choice. Check your connection and try again.',
              ),
            ),
          );
        }
      }
    }

    Future<void> updateVoiceStorage(bool value, BuildContext context) async {
      HapticFeedback.selectionClick();
      if (!value) {
        voiceWithdrawing.value = true;
        try {
          await ApiService.post('$voiceStorageConsentApiPath/withdraw');
          voiceStorageEnabled.value = false;
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'We turned off recording storage. Any saved clips will be removed within 30 days.',
                ),
              ),
            );
          }
        } catch (_) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'We could not update voice storage right now. Try again when you are online.',
                ),
              ),
            );
          }
        } finally {
          voiceWithdrawing.value = false;
        }
        if (trainingContributionEnabled.value && context.mounted) {
          await updateTrainingContribution(false, context);
        }
        return;
      }

      final prefs = await SharedPreferences.getInstance();
      final ageCategory = prefs.getString(_prefAgeCategory) ??
          prefs.getString('onboarding_age_category');
      final privacyCtx = lensPrivacyContextFromPrefs(
        ageCategory: ageCategory,
        guardianPhotoConsentRecorded:
            prefs.getBool(_prefGuardianVoiceStorage) ?? false,
      );
      if (privacyCtx.isMinor) {
        if (!context.mounted) return;
        final ok = await guardianVoiceStorageApproved(context);
        if (!ok) return;
      }

      final version = voiceConsentVersion.value;
      if (version == null || version.isEmpty) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Voice storage settings are not available offline yet. Connect and try again.',
              ),
            ),
          );
        }
        return;
      }

      try {
        await ApiService.post(
          '$voiceStorageConsentApiPath/opt-in',
          data: {
            'consent_text_version': version,
            'guardian_consent_recorded': privacyCtx.isMinor,
          },
        );
        voiceStorageEnabled.value = true;
      } catch (_) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'We could not save your choice. Check your connection and try again.',
              ),
            ),
          );
        }
      }
    }

    useEffect(() {
      loadSettings(api);
      return null;
    }, []);

    Future<void> syncToBackend(ApiProvider api) async {
      final prefs = <String, dynamic>{};
      if (analyticsEnabled.value != null) {
        prefs['analytics'] = analyticsEnabled.value;
      }
      if (dataSharingEnabled.value != null) {
        prefs['data_sharing'] = dataSharingEnabled.value;
      }
      if (personalizedAdsEnabled.value != null) {
        prefs['personalized_ads'] = personalizedAdsEnabled.value;
      }
      if (locationTrackingEnabled.value != null) {
        prefs['location_tracking'] = locationTrackingEnabled.value;
      }
      if (profileVisibility.value.isNotEmpty) {
        prefs['profile_visibility'] = profileVisibility.value;
      }
      if (activityStatusEnabled.value != null) {
        prefs['activity_status'] = activityStatusEnabled.value;
      }
      if (villagePresenceSharing.value.isNotEmpty) {
        prefs['village_presence_sharing'] = villagePresenceSharing.value;
      }
      if (prefs.isEmpty) return;
      await api.updateUserPreferences(prefs);
    }

    Future<void> updateAnalytics(bool value) async {
      HapticFeedback.selectionClick();
      analyticsEnabled.value = value;
      await _savePreference(_prefAnalytics, value);
      syncToBackend(api);
    }

    Future<void> updateDataSharing(bool value) async {
      HapticFeedback.selectionClick();
      dataSharingEnabled.value = value;
      await _savePreference(_prefDataSharing, value);
      syncToBackend(api);
    }

    Future<void> updatePersonalizedAds(bool value) async {
      HapticFeedback.selectionClick();
      personalizedAdsEnabled.value = value;
      await _savePreference(_prefPersonalizedAds, value);
      syncToBackend(api);
    }

    Future<void> updateLocationTracking(bool value) async {
      if (minorPrivacyLocked.value && value) {
        HapticFeedback.heavyImpact();
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                minorPrivacyReason.value ??
                    'Location stays off for young learner accounts.',
              ),
            ),
          );
        }
        return;
      }
      HapticFeedback.selectionClick();
      locationTrackingEnabled.value = value;
      await _savePreference(_prefLocationTracking, value);
      syncToBackend(api);
    }

    Future<void> updateActivityStatus(bool value) async {
      HapticFeedback.selectionClick();
      activityStatusEnabled.value = value;
      await _savePreference(_prefActivityStatus, value);
      syncToBackend(api);
    }

    Future<void> updateProfileVisibility(String value) async {
      if (minorPrivacyLocked.value && value != 'private') {
        HapticFeedback.heavyImpact();
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                minorPrivacyReason.value ??
                    'Young learner accounts stay private for your safety.',
              ),
            ),
          );
        }
        return;
      }
      HapticFeedback.selectionClick();
      profileVisibility.value = value;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefProfileVisibility, value);
      syncToBackend(api);
    }

    Future<void> updateVillagePresenceSharing(String value) async {
      if (villagePresenceMinorLocked.value && value == 'public') {
        HapticFeedback.heavyImpact();
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Young learner accounts can share village presence with contacts or nobody only.',
              ),
            ),
          );
        }
        return;
      }
      HapticFeedback.selectionClick();
      final previous = villagePresenceSharing.value;
      villagePresenceSharing.value = value;
      final saved = await api.updateUserPreferences({
        'village_presence_sharing': value,
      });
      if (!saved) {
        villagePresenceSharing.value = previous;
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Village presence sharing was not saved.'),
            ),
          );
        }
      }
    }

    if (loadFailed.value) {
      return Scaffold(
        appBar: AppBar(
          leading: Semantics(
            label: 'Back',
            button: true,
            child: IconButton(
              icon: Icon(
                Icons.arrow_back_rounded,
                color: colorScheme.onPrimary,
              ),
              onPressed: () {
                HapticFeedback.lightImpact();
                Navigator.pop(context);
              },
            ),
          ),
          title: Text(
            'Privacy Settings',
            style: PanAfricanTypography.titleLarge(context)
                .copyWith(color: colorScheme.onPrimary),
          ),
          backgroundColor: ModernGriotColors.primary,
        ),
        body: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(PanAfricanSpacing.md),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: FilledButton(
                    onPressed: () => loadSettings(api),
                    child: const Text('Retry'),
                  ),
                ),
                SizedBox(height: PanAfricanSpacing.lg),
                // Not animated: this state can be torn down before a delay timer fires.
                Text(
                  'Practice recordings',
                  style: PanAfricanTypography.titleMedium(context).copyWith(
                    color: ModernGriotColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: PanAfricanSpacing.sm),
                _PrivacySwitchTile(
                  icon: Icons.mic_none_rounded,
                  title: 'Save my practice recordings',
                  subtitle: voiceConsentCopy.value ??
                      'Off by default. We delete audio after scoring unless you turn this on. '
                      'Stored clips are kept up to one year, or removed within 30 days after you turn this off.',
                  value: voiceStorageEnabled.value,
                  onChanged: voiceWithdrawing.value
                      ? (_) {}
                      : (v) => updateVoiceStorage(v, context),
                  isDark: isDark,
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (isLoading.value) {
      return Scaffold(
        appBar: AppBar(
          leading: Semantics(
            label: 'Back',
            button: true,
            child: IconButton(
              icon: Icon(
                Icons.arrow_back_rounded,
                color: colorScheme.onPrimary,
              ),
              onPressed: () {
                HapticFeedback.lightImpact();
                Navigator.pop(context);
              },
            ),
          ),
          title: Text(
            'Privacy Settings',
            style: PanAfricanTypography.titleLarge(context)
                .copyWith(color: colorScheme.onPrimary),
          ),
          backgroundColor: ModernGriotColors.primary,
        ),
        body: const Center(
          child: CircularProgressIndicator(
            color: ModernGriotColors.primary,
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        leading: Semantics(
          label: 'Back',
          button: true,
          child: IconButton(
            icon: Icon(
              Icons.arrow_back_rounded,
              color: colorScheme.onPrimary,
            ),
            onPressed: () {
              HapticFeedback.lightImpact();
              Navigator.pop(context);
            },
          ),
        ),
        title: Text(
          'Privacy Settings',
          style: PanAfricanTypography.titleLarge(context)
              .copyWith(color: colorScheme.onPrimary),
        ),
        backgroundColor: ModernGriotColors.primary,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: isDark
              ? PanAfricanGradients.darkSurface
              : LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    ModernGriotColors.primary.withValues(alpha: 0.05),
                    PanAfricanColors.surfaceLight,
                  ],
                ),
        ),
        child: ResponsiveSafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(PanAfricanSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: PanAfricanSpacing.sm),
                // F-116 AC2: revisit the community guidelines from Me > Settings > Privacy.
                ListTile(
                  key: const Key('privacy-community-guidelines'),
                  title: Text(AppLocalizations.of(context)?.gcGuidelines ?? 'Community guidelines'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => CommunityGuidelinesScreen.open(context),
                ),

                ListTile(
                  title: const Text('Passkeys'),
                  subtitle: const Text('Add or remove a passkey for this account'),
                  onTap: () {
                    Navigator.of(context).pushNamed('/passkey-manage');
                  },
                ),

                // Analytics & Data Collection
                _PrivacySection(
                  title: 'Analytics & Data Collection',
                  isDark: isDark,
                  index: 0,
                  children: [
                    _PrivacySwitchTile(
                      icon: Icons.analytics_outlined,
                      title: 'Analytics',
                      subtitle: 'Help us improve the app by sharing usage data',
                      value: analyticsEnabled.value,
                      onChanged: updateAnalytics,
                      isDark: isDark,
                    ),
                    _PrivacyDivider(isDark: isDark),
                    _PrivacySwitchTile(
                      icon: Icons.share_outlined,
                      title: 'Data Sharing',
                      subtitle: 'Share anonymized data with partners for research',
                      value: dataSharingEnabled.value,
                      onChanged: updateDataSharing,
                      isDark: isDark,
                    ),
                  ],
                ),
                SizedBox(height: PanAfricanSpacing.lg),

                // Advertising
                _PrivacySection(
                  title: 'Advertising',
                  isDark: isDark,
                  index: 1,
                  children: [
                    _PrivacySwitchTile(
                      icon: Icons.ads_click_outlined,
                      title: 'Personalized Ads',
                      subtitle: 'Show ads based on your interests',
                      value: personalizedAdsEnabled.value,
                      onChanged: updatePersonalizedAds,
                      isDark: isDark,
                    ),
                  ],
                ),
                SizedBox(height: PanAfricanSpacing.lg),

                // Location & Tracking
                _PrivacySection(
                  title: 'Location & Tracking',
                  isDark: isDark,
                  index: 2,
                  children: [
                    if (minorPrivacyLocked.value)
                      _MinorPrivacyLockBanner(
                        message: minorPrivacyReason.value ??
                            'Location stays off for young learner accounts.',
                        isDark: isDark,
                      ),
                    _PrivacySwitchTile(
                      icon: Icons.location_on_outlined,
                      title: 'Location Tracking',
                      subtitle: 'Allow app to access your location',
                      value: locationTrackingEnabled.value,
                      onChanged: minorPrivacyLocked.value ? null : updateLocationTracking,
                      isDark: isDark,
                    ),
                  ],
                ),
                SizedBox(height: PanAfricanSpacing.lg),

                // Profile Visibility
                _PrivacySection(
                  title: 'Profile Visibility',
                  isDark: isDark,
                  index: 3,
                  children: [
                    if (minorPrivacyLocked.value)
                      _MinorPrivacyLockBanner(
                        message: minorPrivacyReason.value ??
                            'Your profile stays private while you learn.',
                        isDark: isDark,
                      ),
                    _PrivacyRadioTile(
                      icon: Icons.public_rounded,
                      title: 'Public',
                      subtitle: 'Anyone can see your profile',
                      value: 'public',
                      groupValue: profileVisibility.value,
                      onChanged: minorPrivacyLocked.value
                          ? (_) => updateProfileVisibility('public')
                          : updateProfileVisibility,
                      isDark: isDark,
                    ),
                    _PrivacyDivider(isDark: isDark),
                    _PrivacyRadioTile(
                      icon: Icons.people_outline_rounded,
                      title: 'Friends Only',
                      subtitle: 'Only your friends can see your profile',
                      value: 'friends',
                      groupValue: profileVisibility.value,
                      onChanged: minorPrivacyLocked.value
                          ? (_) => updateProfileVisibility('friends')
                          : updateProfileVisibility,
                      isDark: isDark,
                    ),
                    _PrivacyDivider(isDark: isDark),
                    _PrivacyRadioTile(
                      icon: Icons.lock_outline_rounded,
                      title: 'Private',
                      subtitle: 'Only you can see your profile',
                      value: 'private',
                      groupValue: profileVisibility.value,
                      onChanged: updateProfileVisibility,
                      isDark: isDark,
                    ),
                  ],
                ),

                // Village presence sharing (P-173/P-174)
                _PrivacySection(
                  title: 'Village Presence Sharing',
                  isDark: isDark,
                  index: 3,
                  children: [
                    if (villagePresenceMinorLocked.value)
                      _MinorPrivacyLockBanner(
                        message:
                            'Young learner accounts can share village presence with contacts or nobody only.',
                        isDark: isDark,
                      ),
                    _PrivacyRadioTile(
                      icon: Icons.public_rounded,
                      title: 'Everyone',
                      subtitle:
                          'Other learners in your village can see you are there',
                      value: 'public',
                      groupValue: villagePresenceSharing.value,
                      onChanged: villagePresenceMinorLocked.value
                          ? (_) => updateVillagePresenceSharing('public')
                          : updateVillagePresenceSharing,
                      isDark: isDark,
                    ),
                    _PrivacyDivider(isDark: isDark),
                    _PrivacyRadioTile(
                      icon: Icons.people_outline_rounded,
                      title: 'Contacts',
                      subtitle:
                          'Only contacts who share presence with you can see you',
                      value: 'friends',
                      groupValue: villagePresenceSharing.value,
                      onChanged: updateVillagePresenceSharing,
                      isDark: isDark,
                    ),
                    _PrivacyDivider(isDark: isDark),
                    _PrivacyRadioTile(
                      icon: Icons.lock_outline_rounded,
                      title: 'Nobody',
                      subtitle: 'No one sees you in village presence',
                      value: 'private',
                      groupValue: villagePresenceSharing.value,
                      onChanged: updateVillagePresenceSharing,
                      isDark: isDark,
                    ),
                  ],
                ),
                SizedBox(height: PanAfricanSpacing.lg),

                // Activity Status
                _PrivacySection(
                  title: 'Activity Status',
                  isDark: isDark,
                  index: 4,
                  children: [
                    _PrivacySwitchTile(
                      icon: Icons.circle_outlined,
                      title: 'Show Activity Status',
                      subtitle: "Let others see when you're online",
                      value: activityStatusEnabled.value,
                      onChanged: updateActivityStatus,
                      isDark: isDark,
                    ),
                  ],
                ),
                SizedBox(height: PanAfricanSpacing.lg),

                _PrivacySection(
                  title: 'Practice recordings',
                  isDark: isDark,
                  index: 5,
                  children: [
                    _PrivacySwitchTile(
                      icon: Icons.mic_none_rounded,
                      title: 'Save my practice recordings',
                      subtitle: voiceConsentCopy.value ??
                          'Off by default. We delete audio after scoring unless you turn this on. '
                          'Stored clips are kept up to one year, or removed within 30 days after you turn this off.',
                      value: voiceStorageEnabled.value,
                      onChanged: voiceWithdrawing.value
                          ? (_) {}
                          : (v) => updateVoiceStorage(v, context),
                      isDark: isDark,
                      semanticsLabel:
                          'Save my practice recordings. ${voiceStorageEnabled.value ? 'On' : 'Off'}.',
                    ),
                    const VoiceRetentionTile(),
                  ],
                ),
                if (trainingOffered.value && voiceStorageEnabled.value) ...[
                  SizedBox(height: PanAfricanSpacing.lg),
                  _PrivacySection(
                    title: 'Model training',
                    isDark: isDark,
                    index: 6,
                    children: [
                      _PrivacySwitchTile(
                        icon: Icons.model_training_outlined,
                        title: 'Contribute recordings to model training',
                        subtitle: trainingConsentCopy.value ??
                            'Separate from saving recordings. Off by default. Withdraw anytime.',
                        value: trainingContributionEnabled.value,
                        onChanged: trainingWithdrawing.value
                            ? (_) {}
                            : (v) => updateTrainingContribution(v, context),
                        isDark: isDark,
                        semanticsLabel:
                            'Contribute recordings to model training. '
                            '${trainingContributionEnabled.value ? 'On' : 'Off'}.',
                      ),
                    ],
                  ),
                ],
                SizedBox(height: PanAfricanSpacing.lg),

                _PrivacySection(
                  title: 'Your data',
                  isDark: isDark,
                  index: 7,
                  children: [
                    Semantics(
                      label: 'Export my data and delete account',
                      button: true,
                      child: ListTile(
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: PanAfricanSpacing.sm,
                          vertical: PanAfricanSpacing.xs,
                        ),
                        leading: const Icon(
                          Icons.folder_zip_outlined,
                          color: ModernGriotColors.primary,
                        ),
                        title: Text(
                          'Export my data',
                          style: PanAfricanTypography.bodyLarge(context),
                        ),
                        subtitle: Text(
                          'Download your learning data or delete your account',
                          style: PanAfricanTypography.bodySmall(context),
                        ),
                        trailing: Icon(
                          Icons.chevron_right_rounded,
                          color: isDark
                              ? PanAfricanColors.textSecondaryDark
                              : PanAfricanColors.textSecondaryLight,
                        ),
                        onTap: () {
                          HapticFeedback.selectionClick();
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const DataExportScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                    _PrivacyDivider(isDark: isDark),
                    Semantics(
                      label: 'Read privacy policy',
                      button: true,
                      child: ListTile(
                        minVerticalPadding: 12,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: PanAfricanSpacing.md,
                        ),
                        leading: const Icon(
                          Icons.description_outlined,
                          color: ModernGriotColors.primary,
                        ),
                        title: Text(
                          'Privacy policy',
                          style: PanAfricanTypography.bodyLarge(context),
                        ),
                        subtitle: Text(
                          'Plain words on what we collect and why',
                          style: PanAfricanTypography.bodySmall(context),
                        ),
                        trailing: Icon(
                          Icons.chevron_right_rounded,
                          color: isDark
                              ? PanAfricanColors.textSecondaryDark
                              : PanAfricanColors.textSecondaryLight,
                        ),
                        onTap: () {
                          HapticFeedback.selectionClick();
                          PrivacyPolicyScreen.open(context);
                        },
                      ),
                    ),
                  ],
                ),
                SizedBox(height: PanAfricanSpacing.lg),

                // Info Card
                Container(
                  padding: EdgeInsets.all(PanAfricanSpacing.md),
                  decoration: BoxDecoration(
                    color: ModernGriotColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(PanAfricanRadius.lg),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: EdgeInsets.all(PanAfricanSpacing.sm),
                        decoration: BoxDecoration(
                          color: ModernGriotColors.primary.withValues(alpha: 0.1),
                          borderRadius:
                              BorderRadius.circular(PanAfricanRadius.md),
                        ),
                        child: Icon(
                          Icons.info_outline_rounded,
                          color: ModernGriotColors.primary,
                          size: 24.sp,
                        ),
                      ),
                      SizedBox(width: PanAfricanSpacing.md),
                      Expanded(
                        child: Semantics(
                          label: 'Your privacy is important to us. These settings help you control how your data is used and shared.',
                          child: Text(
                            'Your privacy is important to us. These settings help you control how your data is used and shared.',
                            style: PanAfricanTypography.bodyMedium(context),
                          ),
                        ),
                      ),
                    ],
                  ),
                )
                    .animate(delay: 250.ms)
                    .fadeIn(duration: 300.ms)
                    .slideY(begin: 0.1, end: 0),
                SizedBox(height: PanAfricanSpacing.xl),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PrivacySection extends StatelessWidget {
  final String title;
  final List<Widget> children;
  final bool isDark;
  final int index;

  const _PrivacySection({
    required this.title,
    required this.children,
    required this.isDark,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(
            left: PanAfricanSpacing.sm,
            bottom: PanAfricanSpacing.sm,
          ),
          child: Semantics(
            header: true,
            child: Text(
            title,
            style: PanAfricanTypography.titleMedium(context).copyWith(
              color: ModernGriotColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: isDark ? PanAfricanColors.cardDark : PanAfricanColors.cardLight,
            borderRadius: BorderRadius.circular(PanAfricanRadius.lg),
            boxShadow: PanAfricanShadows.sm,
          ),
          child: Material(
            color: Colors.transparent,
            child: Column(
              children: children,
            ),
          ),
        ),
      ],
    )
        .animate(delay: (index * 50).ms)
        .fadeIn(duration: 300.ms)
        .slideX(begin: -0.03, end: 0, duration: 300.ms);
  }
}

class _MinorPrivacyLockBanner extends StatelessWidget {
  const _MinorPrivacyLockBanner({
    required this.message,
    required this.isDark,
  });

  final String message;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Privacy locked for young learners',
      child: Container(
        width: double.infinity,
        margin: EdgeInsets.only(bottom: PanAfricanSpacing.sm),
        padding: EdgeInsets.all(PanAfricanSpacing.md),
        decoration: BoxDecoration(
          color: ModernGriotColors.primary.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(PanAfricanRadius.md),
          border: Border.all(
            color: ModernGriotColors.primary.withValues(alpha: 0.35),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.lock_rounded,
              color: ModernGriotColors.primary,
              size: 22.sp,
            ),
            SizedBox(width: PanAfricanSpacing.sm),
            Expanded(
              child: Text(
                message,
                style: PanAfricanTypography.bodyMedium(context).copyWith(
                  color: isDark
                      ? PanAfricanColors.textSecondaryDark
                      : PanAfricanColors.textSecondaryLight,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PrivacySwitchTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool? value;
  final ValueChanged<bool>? onChanged;
  final bool isDark;
  final String? semanticsLabel;

  const _PrivacySwitchTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    required this.isDark,
    this.semanticsLabel,
  });

  @override
  Widget build(BuildContext context) {
    final row = Padding(
      padding: EdgeInsets.symmetric(
        horizontal: PanAfricanSpacing.sm,
        vertical: PanAfricanSpacing.md,
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(PanAfricanSpacing.sm),
            decoration: BoxDecoration(
              color: ModernGriotColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(PanAfricanRadius.md),
            ),
            child: Icon(
              icon,
              color: ModernGriotColors.primary,
              size: 24.sp,
            ),
          ),
          SizedBox(width: PanAfricanSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: PanAfricanTypography.bodyLarge(context),
                ),
                Text(
                  subtitle,
                  style: PanAfricanTypography.bodySmall(context),
                ),
              ],
            ),
          ),
          if (value == null)
            const SizedBox.shrink()
          else
            Semantics(
              label: semanticsLabel ?? '$title. ${value! ? 'On' : 'Off'}.',
              toggled: value,
              child: Switch.adaptive(
                value: value!,
                onChanged: onChanged,
                activeThumbColor: ModernGriotColors.primary,
              ),
            ),
        ],
      ),
    );
    if (value != null || onChanged == null) return row;
    return Semantics(
      label: title,
      button: true,
      child: InkWell(
        onTap: () => onChanged!(true),
        child: row,
      ),
    );
  }
}

class _PrivacyRadioTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String value;
  final String groupValue;
  final ValueChanged<String> onChanged;
  final bool isDark;

  const _PrivacyRadioTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.groupValue,
    required this.onChanged,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = value == groupValue;

    return Semantics(
      label: '$title. ${isSelected ? 'Selected' : 'Not selected'}.',
      button: true,
      child: InkWell(
      onTap: () => onChanged(value),
      borderRadius: BorderRadius.circular(PanAfricanRadius.md),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: PanAfricanSpacing.sm,
          vertical: PanAfricanSpacing.md,
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(PanAfricanSpacing.sm),
              decoration: BoxDecoration(
                color: isSelected
                    ? ModernGriotColors.primary.withValues(alpha: 0.2)
                    : ModernGriotColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(PanAfricanRadius.md),
              ),
              child: Icon(
                icon,
                color: ModernGriotColors.primary,
                size: 24.sp,
              ),
            ),
            SizedBox(width: PanAfricanSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: PanAfricanTypography.bodyLarge(context),
                  ),
                  Text(
                    subtitle,
                    style: PanAfricanTypography.bodySmall(context),
                  ),
                ],
              ),
            ),
            RadioGroup<String>(
              groupValue: groupValue,
              onChanged: (v) => onChanged(v!),
              child: Radio<String>(
                value: value,
                activeColor: ModernGriotColors.primary,
              ),
            ),
          ],
        ),
      ),
    ),
    );
  }
}

class _PrivacyDivider extends StatelessWidget {
  final bool isDark;

  const _PrivacyDivider({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: PanAfricanSpacing.md),
      child: Divider(
        height: 1,
        color: isDark ? PanAfricanColors.borderDark : PanAfricanColors.borderLight,
      ),
    );
  }
}
