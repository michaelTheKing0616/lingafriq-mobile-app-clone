import 'package:flutter/material.dart';
import 'package:lingafriq/screens/safety/copyright_policy_screen.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lingafriq/utils/pan_african_design_system.dart';
import 'package:lingafriq/utils/performance_utils.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lingafriq/services/auth/biometric_auth.dart';
import 'package:lingafriq/services/localization/dynamic_localization_service.dart'
    show DynamicLocalizationService, AppLanguage;
import 'package:lingafriq/services/offline/persisted_outbox_service.dart'
    show
        SelectiveSyncService,
        SyncCategory,
        SyncPreference,
        PersistedOutboxService;
import 'package:lingafriq/services/offline/cache_encryption.dart'
    show CacheEncryptionService;
import 'package:lingafriq/screens/settings/downloads_screen.dart';
import 'package:lingafriq/services/performance/low_bandwidth_mode.dart';
import 'package:lingafriq/screens/tabs_view/profile/profile_edit_screen.dart';
import 'package:lingafriq/screens/settings/change_password_screen.dart';
import 'package:lingafriq/screens/settings/privacy_settings_screen.dart';
import 'package:lingafriq/screens/settings/reminder_settings_screen.dart';
import 'package:lingafriq/navigation/stored_learner_language.dart';
import 'package:lingafriq/screens/settings/synthetic_voice_styles_screen.dart';
import 'package:lingafriq/providers/theme_mode_provider.dart';
import 'package:lingafriq/providers/notification_provider.dart';
import 'package:lingafriq/screens/goals/daily_goals_screen.dart';
import 'package:lingafriq/utils/constants.dart';
import 'package:lingafriq/utils/structured_logger.dart';
import 'package:lingafriq/widgets/responsive_safe_area.dart';
import 'package:lingafriq/widgets/lingafriq_ui_helpers.dart';
import 'package:lingafriq/config/url_constants.dart';
import 'package:lingafriq/services/env_config.dart';
import 'package:lingafriq/utils/polie_design_tokens.dart';
import 'package:lingafriq/utils/integration_helpers.dart';
import 'package:lingafriq/providers/auth_provider.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/screens/staff/micro_mentor_reports_screen.dart';
import 'package:lingafriq/services/auth/biometric_preference_service.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/screens/help/features_guide_screen.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';

List<Widget> _helpTourTiles(BuildContext context, bool isDark) {
  final links = settingsHelpLinks();
  return [
    for (var i = 0; i < links.length; i++) ...[
      if (i > 0) _SettingsDivider(isDark: isDark),
      _SettingsTile(
        icon: links[i].screenOrRoute == 'FeaturesGuideScreen'
            ? Icons.menu_book_rounded
            : Icons.sports_esports_rounded,
        title: switch (links[i].screenOrRoute) {
          'FeaturesGuideScreen' => AppLocalizations.of(
            context,
          )!.settingsFeaturesGuide,
          'GameOnboardingOverlay' => AppLocalizations.of(
            context,
          )!.settingsGamesTour,
          _ => links[i].label,
        },
        trailing: const Icon(
          Icons.chevron_right_rounded,
          color: PanAfricanColors.neutralMedium,
        ),
        onTap: () {
          HapticFeedback.lightImpact();
          openSettingsHelpLink(context, links[i]);
        },
        isDark: isDark,
      ),
    ],
  ];
}

/// Beautiful Material 3 Settings Screen with Pan-African Design
class SettingsScreenMaterial3 extends HookConsumerWidget {
  const SettingsScreenMaterial3({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final isDark = useState(Theme.of(context).brightness == Brightness.dark);
    final notificationsEnabled = useState(true);
    final soundEffectsEnabled = useState(true);
    final dailyRemindersEnabled = useState(true);
    final selectedLanguage = useState<String?>(null);
    final biometricEnabled = useState<bool?>(null);
    final biometricAvailable = useState<bool>(false);
    final biometricType = useState<String?>(null);
    final cacheEncryptionEnabled = useState<bool?>(null);
    final polieSerifLanguageText = useState(false);
    final currentUser = ref.watch(userProvider);
    final biometricPreferenceService = useMemoized(
      () => BiometricPreferenceService(),
    );

    // Check biometric availability and load Polie serif preference
    useEffect(() {
      _checkBiometricAvailability(
        biometricAvailable,
        biometricType,
        biometricEnabled,
        currentUser?.email,
        biometricPreferenceService,
      );
      _loadCacheEncryptionSetting(cacheEncryptionEnabled);
      _loadPolieSerifPreference(polieSerifLanguageText);
      _loadStoredAppLanguage(selectedLanguage);
      return null;
    }, []);

    return Scaffold(
      appBar: AppBar(
        leading: Semantics(
          label: 'Back',
          button: true,
          child: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () {
              HapticFeedback.lightImpact();
              Navigator.pop(context);
            },
          ),
        ),
        title: Text(
          AppLocalizations.of(context)!.settings,
          style: PanAfricanTypography.titleLarge(context),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Container(
        color: isDark.value
            ? PanAfricanColors.surfaceDark
            : PanAfricanColors.surfaceLight,
        child: ResponsiveSafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(PanAfricanSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Appearance Section
                _buildSection(
                  context,
                  l.settingsSecAppearance,
                  [
                    _SettingsTile(
                      icon: isDark.value
                          ? Icons.dark_mode_rounded
                          : Icons.light_mode_rounded,
                      title: l.settingsDarkMode,
                      subtitle: l.settingsDarkModeSub,
                      toggleValue: isDark.value,
                      trailing: Switch.adaptive(
                        value: isDark.value,
                        onChanged: (value) async {
                          HapticFeedback.mediumImpact();
                          await safeAsync(
                            context: context,
                            operation: () async {
                              await ref
                                  .read(themeModeProvider.notifier)
                                  .setThemeMode(
                                    value ? ThemeMode.dark : ThemeMode.light,
                                  );
                            },
                            errorContext: 'toggleDarkMode',
                          );
                          isDark.value = value;
                          if (context.mounted) {
                            showLingAfriqInfo(
                              context,
                              'Dark mode ${value ? 'enabled' : 'disabled'}',
                            );
                          }
                        },
                        activeThumbColor: ModernGriotColors.primary,
                      ),
                      isDark: isDark.value,
                    ),
                  ],
                  isDark.value,
                  0,
                ),
                SizedBox(height: PanAfricanSpacing.lg),

                // Notifications Section
                _buildSection(
                  context,
                  l.settingsSecNotifications,
                  [
                    _SettingsTile(
                      icon: Icons.notifications_rounded,
                      title: l.settingsPush,
                      subtitle: l.settingsPushSub,
                      toggleValue: notificationsEnabled.value,
                      trailing: Switch.adaptive(
                        value: notificationsEnabled.value,
                        onChanged: (value) {
                          HapticFeedback.selectionClick();
                          notificationsEnabled.value = value;
                        },
                        activeThumbColor: ModernGriotColors.primary,
                      ),
                      isDark: isDark.value,
                    ),
                    _SettingsDivider(isDark: isDark.value),
                    _SettingsTile(
                      icon: Icons.access_alarm_rounded,
                      title: l.settingsDailyReminders,
                      subtitle: l.settingsDailyRemindersSub,
                      toggleValue: dailyRemindersEnabled.value,
                      trailing: Switch.adaptive(
                        value: dailyRemindersEnabled.value,
                        onChanged: (value) {
                          HapticFeedback.selectionClick();
                          dailyRemindersEnabled.value = value;
                        },
                        activeThumbColor: ModernGriotColors.primary,
                      ),
                      isDark: isDark.value,
                    ),
                  ],
                  isDark.value,
                  1,
                ),
                SizedBox(height: PanAfricanSpacing.lg),

                // Audio Section
                _buildSection(
                  context,
                  l.settingsSecAudio,
                  [
                    _SettingsTile(
                      icon: Icons.volume_up_rounded,
                      title: l.settingsSoundEffects,
                      subtitle: l.settingsSoundEffectsSub,
                      toggleValue: soundEffectsEnabled.value,
                      trailing: Switch.adaptive(
                        value: soundEffectsEnabled.value,
                        onChanged: (value) {
                          HapticFeedback.selectionClick();
                          soundEffectsEnabled.value = value;
                        },
                        activeThumbColor: ModernGriotColors.primary,
                      ),
                      isDark: isDark.value,
                    ),
                    _SettingsDivider(isDark: isDark.value),
                    _SettingsTile(
                      icon: Icons.record_voice_over_rounded,
                      title: l.settingsVoiceStyles,
                      subtitle: l.settingsVoiceStylesSub,
                      trailing: const Icon(
                        Icons.chevron_right_rounded,
                        color: PanAfricanColors.neutralMedium,
                      ),
                      onTap: () {
                        HapticFeedback.lightImpact();
                        Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) => NamedRouteStoredLanguageGate(
                              builder: (String language) =>
                                  SyntheticVoiceStylesScreen(
                                language: language,
                              ),
                            ),
                          ),
                        );
                      },
                      isDark: isDark.value,
                    ),
                    _SettingsDivider(isDark: isDark.value),
                    _SettingsTile(
                      icon: Icons.language_rounded,
                      title: l.settingsAppLanguage,
                      subtitle: selectedLanguage.value,
                      trailing: const Icon(
                        Icons.chevron_right_rounded,
                        color: PanAfricanColors.neutralMedium,
                      ),
                      onTap: () {
                        HapticFeedback.lightImpact();
                        _showLanguagePicker(context, selectedLanguage, ref);
                      },
                      isDark: isDark.value,
                    ),
                  ],
                  isDark.value,
                  2,
                ),
                SizedBox(height: PanAfricanSpacing.lg),

                // Security Section
                _buildSection(
                  context,
                  l.settingsSecSecurity,
                  [
                    if (biometricAvailable.value)
                      _SettingsTile(
                        icon:
                            biometricType.value?.toLowerCase().contains(
                                  'finger',
                                ) ==
                                true
                            ? Icons.fingerprint_rounded
                            : Icons.face_rounded,
                        title: l.settingsBiometric,
                        subtitle: biometricType.value != null
                            ? 'Sign in with ${biometricType.value}'
                            : l.settingsBiometricSub,
                        toggleValue: biometricEnabled.value ?? false,
                        trailing: Switch.adaptive(
                          value: biometricEnabled.value ?? false,
                          onChanged: (value) async {
                            HapticFeedback.mediumImpact();
                            if (value) {
                              try {
                                final result =
                                    await BiometricAuth.authenticateWithResult(
                                      localizedReason:
                                          'Enable biometric authentication',
                                    );
                                if (result.success) {
                                  if (currentUser?.email == null ||
                                      currentUser!.email.trim().isEmpty) {
                                    if (context.mounted) {
                                      showLingAfriqError(
                                        context,
                                        'Unable to enable biometrics: missing account identity.',
                                      );
                                    }
                                    return;
                                  }
                                  await biometricPreferenceService
                                      .enableForEmail(currentUser.email);
                                  biometricEnabled.value = true;
                                  if (context.mounted) {
                                    showLingAfriqSuccess(
                                      context,
                                      'Biometric authentication enabled',
                                    );
                                  }
                                } else if (context.mounted) {
                                  showLingAfriqError(
                                    context,
                                    result.errorMessage ??
                                        'Biometric authentication failed. Please try again or check your device settings.',
                                  );
                                }
                              } catch (e) {
                                logger.error(
                                  'Biometric auth failed',
                                  tag: 'biometric',
                                  error: e,
                                );
                                if (context.mounted) {
                                  final errorMsg = e.toString().replaceAll(
                                    'Exception: ',
                                    '',
                                  );
                                  showLingAfriqError(
                                    context,
                                    errorMsg.contains('NotEnrolled')
                                        ? 'Please set up Face ID or fingerprint in your device settings first.'
                                        : errorMsg.contains('LockedOut')
                                        ? 'Too many failed attempts. Please wait and try again.'
                                        : 'Biometric not available: $errorMsg',
                                  );
                                }
                              }
                            } else {
                              await biometricPreferenceService.disable();
                              biometricEnabled.value = false;
                            }
                          },
                          activeThumbColor: ModernGriotColors.primary,
                        ),
                        isDark: isDark.value,
                      ),
                    if (biometricAvailable.value)
                      _SettingsDivider(isDark: isDark.value),
                    _SettingsTile(
                      icon: Icons.lock_rounded,
                      title: l.settingsEncryptCache,
                      subtitle: l.settingsEncryptCacheSub,
                      toggleValue: cacheEncryptionEnabled.value ?? false,
                      trailing: Switch.adaptive(
                        value: cacheEncryptionEnabled.value ?? false,
                        onChanged: (value) async {
                          HapticFeedback.mediumImpact();
                          final encryption = CacheEncryptionService();
                          await encryption.initialize();
                          await encryption.setEncryptionEnabled(value);
                          cacheEncryptionEnabled.value = value;
                          if (context.mounted) {
                            showLingAfriqSuccess(
                              context,
                              value
                                  ? 'Cache encryption enabled'
                                  : 'Cache encryption disabled',
                            );
                          }
                        },
                        activeThumbColor: ModernGriotColors.primary,
                      ),
                      isDark: isDark.value,
                    ),
                  ],
                  isDark.value,
                  3,
                ),
                SizedBox(height: PanAfricanSpacing.lg),

                // Account Section
                _buildSection(
                  context,
                  l.settingsSecAccount,
                  [
                    _SettingsTile(
                      icon: Icons.person_rounded,
                      title: l.settingsEditProfile,
                      subtitle: l.settingsEditProfileSub,
                      trailing: const Icon(
                        Icons.chevron_right_rounded,
                        color: PanAfricanColors.neutralMedium,
                      ),
                      onTap: () {
                        HapticFeedback.lightImpact();
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ProfileEditScreen(),
                          ),
                        );
                      },
                      isDark: isDark.value,
                    ),
                    _SettingsDivider(isDark: isDark.value),
                    _SettingsTile(
                      icon: Icons.lock_outline_rounded,
                      title: l.settingsChangePassword,
                      subtitle: l.settingsChangePasswordSub,
                      trailing: const Icon(
                        Icons.chevron_right_rounded,
                        color: PanAfricanColors.neutralMedium,
                      ),
                      onTap: () {
                        HapticFeedback.lightImpact();
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ChangePasswordScreen(),
                          ),
                        );
                      },
                      isDark: isDark.value,
                    ),
                    _SettingsDivider(isDark: isDark.value),
                    _SettingsTile(
                      icon: Icons.privacy_tip_rounded,
                      title: l.settingsPrivacy,
                      subtitle: l.settingsPrivacySub,
                      trailing: const Icon(
                        Icons.chevron_right_rounded,
                        color: PanAfricanColors.neutralMedium,
                      ),
                      onTap: () {
                        HapticFeedback.lightImpact();
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const PrivacySettingsScreen(),
                          ),
                        );
                      },
                      isDark: isDark.value,
                    ),
                    if (currentUser?.isStaffOrAdmin == true) ...[
                      _SettingsDivider(isDark: isDark.value),
                      _SettingsTile(
                        icon: Icons.shield_outlined,
                        title: l.settingsMentorReports,
                        subtitle: l.settingsMentorReportsSub,
                        trailing: const Icon(
                          Icons.chevron_right_rounded,
                          color: PanAfricanColors.neutralMedium,
                        ),
                        onTap: () {
                          HapticFeedback.lightImpact();
                          Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (context) =>
                                  const StaffMicroMentorReportsScreen(),
                            ),
                          );
                        },
                        isDark: isDark.value,
                      ),
                    ],
                  ],
                  isDark.value,
                  4,
                ),
                SizedBox(height: PanAfricanSpacing.lg),

                // Learning Section
                _buildSection(
                  context,
                  l.settingsSecLearning,
                  [
                    _SettingsTile(
                      icon: Icons.school_rounded,
                      title: l.settingsGoals,
                      subtitle: l.settingsGoalsSub,
                      trailing: const Icon(
                        Icons.chevron_right_rounded,
                        color: PanAfricanColors.neutralMedium,
                      ),
                      onTap: () {
                        HapticFeedback.lightImpact();
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const DailyGoalsScreen(),
                          ),
                        );
                      },
                      isDark: isDark.value,
                    ),
                    _SettingsDivider(isDark: isDark.value),
                    _SettingsTile(
                      icon: Icons.timer_rounded,
                      title: l.settingsStudyReminders,
                      subtitle: l.settingsStudyRemindersSub,
                      trailing: const Icon(
                        Icons.chevron_right_rounded,
                        color: PanAfricanColors.neutralMedium,
                      ),
                      onTap: () {
                        HapticFeedback.lightImpact();
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ReminderSettingsScreen(),
                          ),
                        );
                      },
                      isDark: isDark.value,
                    ),
                  ],
                  isDark.value,
                  5,
                ),
                SizedBox(height: PanAfricanSpacing.lg),

                // Offline & Sync Section
                _buildSection(
                  context,
                  l.settingsSecOffline,
                  [
                    _SettingsTile(
                      icon: Icons.cloud_sync_rounded,
                      title: l.settingsSync,
                      subtitle: l.settingsSyncSub,
                      trailing: const Icon(
                        Icons.chevron_right_rounded,
                        color: PanAfricanColors.neutralMedium,
                      ),
                      onTap: () {
                        HapticFeedback.lightImpact();
                        _showSyncSettings(context, ref);
                      },
                      isDark: isDark.value,
                    ),
                    _SettingsDivider(isDark: isDark.value),
                    _SettingsTile(
                      icon: Icons.storage_rounded,
                      title: l.settingsCache,
                      subtitle: l.settingsCacheSub,
                      trailing: const Icon(
                        Icons.chevron_right_rounded,
                        color: PanAfricanColors.neutralMedium,
                      ),
                      onTap: () {
                        HapticFeedback.lightImpact();
                        _showCacheManagement(context, ref);
                      },
                      isDark: isDark.value,
                    ),
                    _SettingsDivider(isDark: isDark.value),
                    _SettingsTile(
                      icon: Icons.download_rounded,
                      title: l.settingsDownloads,
                      subtitle: l.settingsDownloadsSub,
                      trailing: const Icon(
                        Icons.chevron_right_rounded,
                        color: PanAfricanColors.neutralMedium,
                      ),
                      onTap: () {
                        HapticFeedback.lightImpact();
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const DownloadsPage(),
                          ),
                        );
                      },
                      isDark: isDark.value,
                    ),
                    _SettingsDivider(isDark: isDark.value),
                    const LowBandwidthSettingsTile(),
                  ],
                  isDark.value,
                  6,
                ),
                SizedBox(height: PanAfricanSpacing.lg),

                // About Section
                _buildSection(
                  context,
                  l.settingsSecAbout,
                  [
                    _SettingsTile(
                      icon: Icons.info_rounded,
                      title: l.settingsAppVersion,
                      subtitle: '1.6.0',
                      isDark: isDark.value,
                    ),
                    _SettingsDivider(isDark: isDark.value),
                    _SettingsTile(
                      icon: Icons.description_rounded,
                      title: l.settingsTerms,
                      trailing: const Icon(
                        Icons.chevron_right_rounded,
                        color: PanAfricanColors.neutralMedium,
                      ),
                      onTap: () async {
                        HapticFeedback.lightImpact();
                        await kLaunchUrl(UrlConstants.termsUrl);
                      },
                      isDark: isDark.value,
                    ),
                    _SettingsDivider(isDark: isDark.value),
                    _SettingsTile(
                      key: const ValueKey('settings-copyright'),
                      icon: Icons.copyright_rounded,
                      title: AppLocalizations.of(context)!.settingsCopyright,
                      trailing: const Icon(
                        Icons.chevron_right_rounded,
                        color: PanAfricanColors.neutralMedium,
                      ),
                      onTap: () {
                        HapticFeedback.lightImpact();
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const CopyrightPolicyScreen(),
                          ),
                        );
                      },
                      isDark: isDark.value,
                    ),
                    _SettingsDivider(isDark: isDark.value),
                    _SettingsTile(
                      icon: Icons.privacy_tip_outlined,
                      title: l.settingsPrivacyPolicy,
                      trailing: const Icon(
                        Icons.chevron_right_rounded,
                        color: PanAfricanColors.neutralMedium,
                      ),
                      onTap: () async {
                        HapticFeedback.lightImpact();
                        await kLaunchUrl('${EnvConfig.appWebUrl}/privacy');
                      },
                      isDark: isDark.value,
                    ),
                    _SettingsDivider(isDark: isDark.value),
                    ..._helpTourTiles(context, isDark.value),
                    _SettingsDivider(isDark: isDark.value),
                    _SettingsTile(
                      icon: Icons.help_rounded,
                      title: l.settingsHelp,
                      trailing: const Icon(
                        Icons.chevron_right_rounded,
                        color: PanAfricanColors.neutralMedium,
                      ),
                      onTap: () async {
                        HapticFeedback.lightImpact();
                        await kLaunchUrl(UrlConstants.supportEmail);
                      },
                      isDark: isDark.value,
                    ),
                  ],
                  isDark.value,
                  7,
                ),
                SizedBox(height: PanAfricanSpacing.xl),

                // Logout Button
                _LogoutButton(onTap: () => _showLogoutDialog(context, ref)),
                SizedBox(height: PanAfricanSpacing.xl),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSection(
    BuildContext context,
    String title,
    List<Widget> children,
    bool isDark,
    int index,
  ) {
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
                    color: isDark
                        ? PanAfricanColors.textPrimaryDark
                        : PanAfricanColors.textPrimaryLight,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                color: isDark
                    ? PanAfricanColors.cardDark
                    : PanAfricanColors.cardLight,
                borderRadius: BorderRadius.circular(PanAfricanRadius.lg),
                boxShadow: PanAfricanShadows.sm,
              ),
              // Ink (tile splashes) must paint above the card colour.
              child: Material(
                type: MaterialType.transparency,
                child: Column(children: children),
              ),
            ),
          ],
        )
        .animate(delay: (index * 50).ms)
        .fadeIn(duration: 300.ms)
        .slideX(begin: -0.03, end: 0, duration: 300.ms);
  }

  /// Resolve a Settings language picker value to a supported [AppLanguage].
  ///
  /// Matches display names, ISO codes, and enum identifiers. Unmatched values
  /// stay unlabeled and are not treated as English.
  AppLanguage? _languageFromPickerValue(String value) {
    for (final AppLanguage language in AppLanguage.values) {
      if (language.name == value ||
          language.displayName == value ||
          language.code == value) {
        return language;
      }
    }
    return DynamicLocalizationService.languageFromStoredValue(value);
  }

  Future<void> _loadStoredAppLanguage(
    ValueNotifier<String?> selectedLanguage,
  ) async {
    final AppLanguage? fromService = DynamicLocalizationService.currentLanguage;
    if (fromService != null) {
      selectedLanguage.value = fromService.name;
      return;
    }
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final AppLanguage? stored =
        DynamicLocalizationService.languageFromStoredValue(
          prefs.getString('app_language'),
        );
    selectedLanguage.value = stored?.name;
  }

  void _showLanguagePicker(
    BuildContext context,
    ValueNotifier<String?> selectedLanguage,
    WidgetRef ref,
  ) async {
    await DynamicLocalizationService.initialize();
    if (!context.mounted) return;

    final languages = AppLanguage.values.map((lang) => lang.name).toList();

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return Container(
          decoration: BoxDecoration(
            color: isDark
                ? PanAfricanColors.cardDark
                : PanAfricanColors.cardLight,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(PanAfricanRadius.xl),
            ),
          ),
          padding: EdgeInsets.all(PanAfricanSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: PanAfricanColors.neutralLight,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              SizedBox(height: PanAfricanSpacing.lg),
              Text(
                'Select Language',
                style: PanAfricanTypography.titleLarge(context),
              ),
              SizedBox(height: PanAfricanSpacing.md),
              Expanded(
                child: RadioGroup<String>(
                  groupValue: selectedLanguage.value,
                  onChanged: (value) async {
                    HapticFeedback.selectionClick();
                    if (value == null) return;
                    final AppLanguage? appLang = _languageFromPickerValue(
                      value,
                    );
                    if (appLang == null) return;
                    selectedLanguage.value = appLang.name;
                    await DynamicLocalizationService.setLanguage(appLang.code);
                    if (!context.mounted) return;
                    Navigator.pop(context);
                    showLingAfriqSuccess(context, 'Language changed to $value');
                  },
                  child: OptimizedListView.builder(
                    shrinkWrap: true,
                    itemCount: languages.length,
                    itemBuilder: (context, index) {
                      final lang = languages[index];
                      return RadioListTile<String>(
                        title: Text(
                          lang.substring(0, 1).toUpperCase() +
                              lang.substring(1),
                          style: PanAfricanTypography.bodyLarge(context),
                        ),
                        value: lang,
                        activeColor: ModernGriotColors.primary,
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _checkBiometricAvailability(
    ValueNotifier<bool> available,
    ValueNotifier<String?> type,
    ValueNotifier<bool?> enabled,
    String? email,
    BiometricPreferenceService biometricPreferenceService,
  ) async {
    final isAvailable = await BiometricAuth.isAvailable();
    available.value = isAvailable;

    if (isAvailable) {
      final biometrics = await BiometricAuth.getAvailableBiometrics();
      if (biometrics.isNotEmpty) {
        type.value = BiometricAuth.getBiometricTypeName(biometrics.first);
      }

      if (email != null && email.trim().isNotEmpty) {
        enabled.value = await biometricPreferenceService.isEnabledForEmail(
          email,
        );
      } else {
        enabled.value = false;
      }
    }
  }

  Future<void> _loadCacheEncryptionSetting(ValueNotifier<bool?> enabled) async {
    final encryption = CacheEncryptionService();
    await encryption.initialize();
    enabled.value = await encryption.isEncryptionEnabled();
  }

  Future<void> _loadPolieSerifPreference(ValueNotifier<bool> value) async {
    final prefs = await SharedPreferences.getInstance();
    final useSerif = prefs.getBool('polie_serif_language_text') ?? false;
    value.value = useSerif;
    PolieTypography.setUseSerifForLanguageText(useSerif);
  }

  void _showSyncSettings(BuildContext context, WidgetRef ref) async {
    final selectiveSync = SelectiveSyncService();
    await selectiveSync.initialize();
    final preferences = await selectiveSync.getAllPreferences();
    if (!context.mounted) return;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: BoxDecoration(
            color: isDark
                ? PanAfricanColors.cardDark
                : PanAfricanColors.cardLight,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(PanAfricanRadius.xl),
            ),
          ),
          padding: EdgeInsets.all(PanAfricanSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: PanAfricanColors.neutralLight,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              SizedBox(height: PanAfricanSpacing.lg),
              Text(
                AppLocalizations.of(context)!.settingsSync,
                style: PanAfricanTypography.titleLarge(context),
              ),
              SizedBox(height: PanAfricanSpacing.md),
              ...preferences.entries.map((entry) {
                return SwitchListTile(
                  title: Text(
                    _getCategoryName(entry.key),
                    style: PanAfricanTypography.bodyLarge(context),
                  ),
                  subtitle: Text(
                    'Sync ${_getCategoryName(entry.key).toLowerCase()} data',
                    style: PanAfricanTypography.bodySmall(context),
                  ),
                  value: entry.value.enabled,
                  activeThumbColor: ModernGriotColors.primary,
                  onChanged: (value) async {
                    HapticFeedback.selectionClick();
                    await selectiveSync.setPreference(
                      SyncPreference(
                        category: entry.key,
                        enabled: value,
                        syncOnWifiOnly: entry.value.syncOnWifiOnly,
                        maxSize: entry.value.maxSize,
                      ),
                    );
                    if (!context.mounted) return;
                    Navigator.pop(context);
                    _showSyncSettings(context, ref);
                  },
                );
              }),
              SizedBox(height: PanAfricanSpacing.lg),
            ],
          ),
        );
      },
    );
  }

  void _showCacheManagement(BuildContext context, WidgetRef ref) async {
    final stats = await PersistedOutboxService.instance.getCacheStats();
    if (!context.mounted) return;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: isDark
              ? PanAfricanColors.cardDark
              : PanAfricanColors.cardLight,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(PanAfricanRadius.lg),
          ),
          title: Text(
            AppLocalizations.of(context)!.settingsCache,
            style: PanAfricanTypography.titleLarge(context),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _CacheStatRow(
                label: 'Total Files',
                value: '${stats['fileCount'] ?? 0}',
              ),
              SizedBox(height: PanAfricanSpacing.sm),
              _CacheStatRow(
                label: 'Total Size',
                value: stats['formattedSize'] ?? '0 B',
              ),
              SizedBox(height: PanAfricanSpacing.sm),
              _CacheStatRow(
                label: 'Pending Sync',
                value: '${stats['queueSize'] ?? 0} operations',
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                HapticFeedback.lightImpact();
                Navigator.pop(context);
              },
              child: Text(
                'Close',
                style: PanAfricanTypography.labelLarge(context),
              ),
            ),
            TextButton(
              onPressed: () async {
                HapticFeedback.mediumImpact();
                await PersistedOutboxService.instance.clearCache(null);
                if (context.mounted) Navigator.pop(context);
                if (context.mounted) {
                  showLingAfriqSuccess(context, 'Cache cleared');
                }
              },
              child: Text(
                'Clear Cache',
                style: PanAfricanTypography.labelLarge(
                  context,
                ).copyWith(color: context.panError),
              ),
            ),
          ],
        );
      },
    );
  }

  // Kept for the reminders entry point; currently unreferenced.
  // ignore: unused_element
  void _showStudyReminderSettings(BuildContext context, WidgetRef ref) {
    final state = ref.read(notificationProvider);
    final notifier = ref.read(notificationProvider.notifier);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        var streakEnabled = state.streakRemindersEnabled;
        var dailyEnabled = state.dailyGoalRemindersEnabled;
        var timeOfDay = TimeOfDay(
          hour: state.reminderTime.hour,
          minute: state.reminderTime.minute,
        );

        return StatefulBuilder(
          builder: (context, setState) {
            return Container(
              decoration: BoxDecoration(
                color: isDark
                    ? PanAfricanColors.cardDark
                    : PanAfricanColors.cardLight,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(PanAfricanRadius.xl),
                ),
              ),
              child: SafeArea(
                child: Padding(
                  padding: EdgeInsets.only(
                    left: PanAfricanSpacing.md,
                    right: PanAfricanSpacing.md,
                    top: PanAfricanSpacing.md,
                    bottom:
                        MediaQuery.of(context).viewInsets.bottom +
                        PanAfricanSpacing.md,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 40.w,
                          height: 4.h,
                          decoration: BoxDecoration(
                            color: PanAfricanColors.neutralLight,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      SizedBox(height: PanAfricanSpacing.lg),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              AppLocalizations.of(
                                context,
                              )!.settingsStudyReminders,
                              style: PanAfricanTypography.titleLarge(context),
                            ),
                          ),
                          IconButton(
                            onPressed: () {
                              HapticFeedback.lightImpact();
                              Navigator.pop(context);
                            },
                            icon: const Icon(Icons.close_rounded),
                          ),
                        ],
                      ),
                      SizedBox(height: PanAfricanSpacing.md),
                      SwitchListTile(
                        title: Text(
                          'Daily goal reminder',
                          style: PanAfricanTypography.bodyLarge(context),
                        ),
                        subtitle: Text(
                          'Get a daily nudge to hit your learning goal',
                          style: PanAfricanTypography.bodySmall(context),
                        ),
                        value: dailyEnabled,
                        activeThumbColor: ModernGriotColors.primary,
                        onChanged: (v) {
                          HapticFeedback.selectionClick();
                          setState(() => dailyEnabled = v);
                          notifier.toggleDailyGoalReminders(v);
                        },
                      ),
                      SwitchListTile(
                        title: Text(
                          'Streak reminder',
                          style: PanAfricanTypography.bodyLarge(context),
                        ),
                        subtitle: Text(
                          'Get a reminder to keep your streak alive',
                          style: PanAfricanTypography.bodySmall(context),
                        ),
                        value: streakEnabled,
                        activeThumbColor: ModernGriotColors.primary,
                        onChanged: (v) {
                          HapticFeedback.selectionClick();
                          setState(() => streakEnabled = v);
                          notifier.toggleStreakReminders(v);
                        },
                      ),
                      ListTile(
                        leading: const Icon(
                          Icons.schedule_rounded,
                          color: ModernGriotColors.primary,
                        ),
                        title: Text(
                          'Reminder time',
                          style: PanAfricanTypography.bodyLarge(context),
                        ),
                        subtitle: Text(
                          timeOfDay.format(context),
                          style: PanAfricanTypography.bodySmall(context),
                        ),
                        trailing: const Icon(
                          Icons.chevron_right_rounded,
                          color: PanAfricanColors.neutralMedium,
                        ),
                        onTap: () async {
                          HapticFeedback.lightImpact();
                          final picked = await showTimePicker(
                            context: context,
                            initialTime: timeOfDay,
                          );
                          if (picked == null) return;
                          setState(() => timeOfDay = picked);
                          notifier.updateReminderTime(
                            Time(picked.hour, picked.minute),
                          );
                        },
                      ),
                      SizedBox(height: PanAfricanSpacing.md),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  String _getCategoryName(SyncCategory category) {
    switch (category) {
      case SyncCategory.profile:
        return 'Profile';
      case SyncCategory.lessons:
        return 'Lessons';
      case SyncCategory.quizzes:
        return 'Quizzes';
      case SyncCategory.progress:
        return 'Progress';
      case SyncCategory.media:
        return 'Media';
      case SyncCategory.cultureMagazine:
        return 'Culture Magazine';
      case SyncCategory.games:
        return 'Games';
      case SyncCategory.chat:
        return 'Chat';
      case SyncCategory.achievements:
        return 'Achievements';
      case SyncCategory.content:
        return 'Content';
      case SyncCategory.settings:
        return 'Settings';
    }
  }

  void _showLogoutDialog(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (dialogContext) {
        final l = AppLocalizations.of(dialogContext)!;
        return AlertDialog(
          backgroundColor: isDark
              ? PanAfricanColors.cardDark
              : PanAfricanColors.cardLight,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(PanAfricanRadius.lg),
          ),
          title: Text(
            l.logout,
            style: PanAfricanTypography.titleLarge(dialogContext),
          ),
          content: Text(
            l.settingsLogoutConfirm,
            style: PanAfricanTypography.bodyMedium(dialogContext),
          ),
          actions: [
            TextButton(
              onPressed: () {
                HapticFeedback.lightImpact();
                Navigator.pop(dialogContext);
              },
              child: Text(
                l.cancel,
                style: PanAfricanTypography.labelLarge(dialogContext),
              ),
            ),
            TextButton(
              onPressed: () {
                HapticFeedback.mediumImpact();
                Navigator.pop(dialogContext);
                ref.read(authProvider.notifier).signOut();
              },
              child: Text(
                l.logout,
                style: PanAfricanTypography.labelLarge(
                  dialogContext,
                ).copyWith(color: context.panError),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool isDark;
  final bool? toggleValue;

  const _SettingsTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    required this.isDark,
    this.toggleValue,
  });

  @override
  Widget build(BuildContext context) {
    String semanticLabel;
    if (toggleValue != null) {
      semanticLabel = '$title, currently ${toggleValue! ? 'on' : 'off'}';
    } else if (subtitle != null) {
      semanticLabel = '$title. $subtitle';
    } else {
      semanticLabel = title;
    }
    final isButton = onTap != null;
    return Semantics(
      label: semanticLabel,
      button: isButton,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(PanAfricanRadius.md),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: PanAfricanSpacing.sm,
            vertical: PanAfricanSpacing.md,
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: ModernGriotColors.primary,
                size: 24.sp,
                semanticLabel: title,
              ),
              SizedBox(width: PanAfricanSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: PanAfricanTypography.bodyLarge(context)),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: PanAfricanTypography.bodySmall(context),
                      ),
                  ],
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsDivider extends StatelessWidget {
  final bool isDark;

  const _SettingsDivider({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: PanAfricanSpacing.md),
      child: Divider(
        height: 1,
        color: isDark
            ? PanAfricanColors.borderDark
            : PanAfricanColors.borderLight,
      ),
    );
  }
}

class _CacheStatRow extends StatelessWidget {
  final String label;
  final String value;

  const _CacheStatRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: PanAfricanTypography.bodyMedium(context)),
        Text(
          value,
          style: PanAfricanTypography.bodyMedium(
            context,
          ).copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

class _LogoutButton extends StatelessWidget {
  final VoidCallback onTap;

  const _LogoutButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Log out',
      button: true,
      child: Material(
        color: context.panError.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(PanAfricanRadius.lg),
        child: InkWell(
          onTap: () {
            HapticFeedback.mediumImpact();
            onTap();
          },
          borderRadius: BorderRadius.circular(PanAfricanRadius.lg),
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: PanAfricanSpacing.md),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.logout_rounded,
                  size: 20.sp,
                  color: context.panError,
                ),
                SizedBox(width: PanAfricanSpacing.sm),
                Text(
                  AppLocalizations.of(context)!.logout,
                  style: PanAfricanTypography.titleMedium(
                    context,
                  ).copyWith(color: context.panError),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
