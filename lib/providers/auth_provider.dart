import 'package:lingafriq/services/conversation_analytics_service.dart'
    show forgetConversationAnalytics;
import 'package:lingafriq/services/journey_account_scope.dart';
import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show VoidCallback;
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/config/api_contract.dart';
import 'package:lingafriq/models/onboarding_answers.dart';
import 'package:lingafriq/models/profile_model.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/screens/home_screen.dart';
import 'package:lingafriq/utils/utils.dart';
import 'package:lingafriq/services/auth/credential_storage_service.dart';
import 'package:lingafriq/utils/structured_logger.dart';

import '../screens/auth/world_class_login_screen.dart';
import '../screens/auth/email_verification_screen.dart';
import '../screens/onboarding/unified_onboarding_screen.dart';
import 'package:lingafriq/screens/onboarding/v2/onboarding_entry.dart';
import 'api_provider.dart';
import 'base_provider.dart';
import 'dialog_provider.dart';
import 'navigation_provider.dart';
import 'shared_preferences_provider.dart';

final authProvider = NotifierProvider<AuthProvider, BaseProviderState>(() {
  return AuthProvider();
});

class AuthProvider extends Notifier<BaseProviderState> with BaseProviderMixin {
  Completer<ProfileModel?>? _loginLock;
  
  @override
  BaseProviderState build() {
    return BaseProviderState();
  }

  Future<void> navigateBasedOnCondition() async {
    final prefs = ref.read(sharedPreferencesProvider).prefs;

    // Log backend URL configuration for debugging
    logger.info('App startup navigation', context: {
      'backendUrl': ApiContract.baseUrl,
    });

    // Onboarding gate: only skip onboarding when *explicitly completed*.
    //
    // Three flags are involved:
    //   • onboarding_seen  (bool)   – set to true when the user *starts* onboarding
    //   • onboarding_complete (String 'true') – set at the END of the unified flow
    //   • onboarding_data (String)  – serialised answers, also set at the end
    //
    // Previous logic treated `hasOnboardingData` as a proxy for completion,
    // which caused onboarding to be skipped when old data existed from a
    // prior build that never set the `onboarding_complete` flag.
    //
    // Require the explicit `onboarding_complete` flag. If old data
    // exists without it, migrate it forward so existing users are not forced
    // to redo onboarding.
    final isOnboardingSeen = ref.read(sharedPreferencesProvider).isOnboardingSeen;
    var onboardingComplete = prefs.getString('onboarding_complete') == 'true';
    final hasOnboardingData = prefs.getString('onboarding_data') != null;

    // Migration: if a previous build stored onboarding_data but never set
    // onboarding_complete, honour the old data so returning users aren't
    // forced to redo onboarding.
    if (!onboardingComplete && hasOnboardingData && isOnboardingSeen) {
      await prefs.setString('onboarding_complete', 'true');
      onboardingComplete = true;
      logger.info('Migrated legacy onboarding data → onboarding_complete=true');
    }

    logger.info('Onboarding status check', context: {
      'isOnboardingSeen': isOnboardingSeen,
      'onboardingComplete': onboardingComplete,
      'hasOnboardingData': hasOnboardingData,
    });

    // Show onboarding if it was never completed.
    if (!onboardingComplete) {
      // Reset partial state so the flow starts fresh
      await prefs.setBool('onboarding_seen', false);
      await prefs.remove('onboarding_complete');
      await prefs.remove('onboarding_data');
      ref.read(navigationProvider).navigateOffAll(onboardingEntry(prefs));
      return;
    }

    final migration = await OnboardingAnswers.migrate(prefs);
    if (migration.error != null) {
      logger.error(
        'Onboarding answers could not be read',
        tag: 'auth',
        error: migration.error,
      );
    }
    if (migration.reask.isNotEmpty) {
      ref.read(navigationProvider).navigateOffAll(const UnifiedOnboardingScreen());
      return;
    }

    // CRITICAL FIX: Check if user is already logged in before making API call
    final currentUser = ref.read(userProvider);
    final apiNotifier = ref.read(apiProvider.notifier);
    
    // If user is already logged in and has a token, skip login API call
    // This prevents unnecessary API calls on every splash screen load
    if (currentUser != null && (apiNotifier.token?.isNotEmpty ?? false)) {
      // Check email verification status
      if (!currentUser.emailVerified) {
        // Get email from stored credentials or user model
        final credentialStorage = CredentialStorageService();
        final storedCredentials = await credentialStorage.getStoredCredentials();
        final userEmail = storedCredentials?['email'] ?? currentUser.email;
        
        ref.read(navigationProvider).navigateOffAll(
          EmailVerificationScreen(
            email: userEmail,
            firstName: currentUser.first_name,
          ),
        );
        return;
      }
      
      // Already logged in and verified, navigate to tabs view
      ref.read(navigationProvider).navigateOffAll(
        afterSignIn(prefs, seen: true, home: const HomeScreen()),
      );
      return;
    }

    // Use secure credential storage instead of SharedPreferences
    final credentialStorage = CredentialStorageService();
    // SECURITY: Do not store passwords on device.
    // Attempt silent re-auth via refresh token, then hydrate user profile.
    try {
      final refreshed = await ref.read(apiProvider.notifier).refreshAccessToken();
      if (refreshed != null && refreshed.trim().isNotEmpty) {
        await ref.read(userProvider.notifier).refreshUser();
        final hydrated = ref.read(userProvider);
        if (hydrated != null) {
          unawaited(ref.read(apiProvider.notifier).registerDevice()); // Non-blocking
          if (!hydrated.emailVerified) {
            final userEmail = (await credentialStorage.getStoredEmail()) ?? hydrated.email;
            ref.read(navigationProvider).navigateOffAll(
              EmailVerificationScreen(
                email: userEmail,
                firstName: hydrated.first_name,
              ),
            );
            return;
          }
          ref.read(navigationProvider).navigateOffAll(
        afterSignIn(prefs, seen: true, home: const HomeScreen()),
      );
          return;
        }
      }
    } catch (e) {
      logger.warn('Silent re-auth via refresh token failed', error: e);
    }

    // Keep a stored session across upgrades and brief refresh failures.
    // Clearing here is what made a new release look like a mass logout.
    final storedAccess = ref.read(sharedPreferencesProvider).getAccessToken();
    if (storedAccess != null && storedAccess.isNotEmpty) {
      apiNotifier.token = storedAccess;
      try {
        await ref.read(userProvider.notifier).refreshUser();
        final hydrated = ref.read(userProvider);
        if (hydrated != null) {
          if (!hydrated.emailVerified) {
            final userEmail =
                (await credentialStorage.getStoredEmail()) ?? hydrated.email;
            ref.read(navigationProvider).navigateOffAll(
              EmailVerificationScreen(
                email: userEmail,
                firstName: hydrated.first_name,
              ),
            );
            return;
          }
          ref.read(navigationProvider).navigateOffAll(
        afterSignIn(prefs, seen: true, home: const HomeScreen()),
      );
          return;
        }
      } catch (e) {
        logger.warn('Stored session could not be hydrated', error: e);
      }
    }

    if (hasGuestJourney(prefs)) {
      ref.read(navigationProvider).navigateOffAll(onboardingEntry(prefs));
      return;
    }

    // Navigate to login screen (either no credentials or login failed)
    ref.read(navigationProvider).navigateOffAll(const WorldClassLoginScreen());
  }

  Future<ProfileModel?> login({
    required String email,
    required String password,
    bool storeCredentials = false,
    bool splashlogin = false,
    bool updateProfile = false,
  }) async {
    if (_loginLock != null) {
      return _loginLock!.future;
    }
    final completer = Completer<ProfileModel?>();
    _loginLock = completer;
    final shouldShowLoading = storeCredentials || splashlogin;
    try {
      if (shouldShowLoading) {
        state = state.copyWith(isLoading: true);
        // Yield to the event loop so Flutter paints the loading overlay
        // before the API call. Without this, a fast-failing request
        // (e.g. cached DNS error) clears isLoading before the first
        // frame renders, making the spinner invisible.
        await Future.delayed(const Duration(milliseconds: 50));
      }
      final data = {"email": email, "password": password};
      final user = await ref.read(apiProvider.notifier).login(data);

      // Persist credentials only when explicitly requested (UI login/register).
      if (storeCredentials) {
        final credentialStorage = CredentialStorageService();
        await credentialStorage.storeCredentials(email: email, password: password);
        // Store email (non-sensitive) for backward compatibility.
        await ref.read(sharedPreferencesProvider).prefs.setString('email', email);
      }

      // Refresh server-side account snapshot (non-blocking for UX).
      try {
        await ref.read(apiProvider.notifier).accountUpdate().timeout(
          const Duration(seconds: 6),
          onTimeout: () => false,
        );
      } catch (_) {
        // Ignore, not critical for login.
      }

      await JourneyAccountScope.claimFor(user.id);
      // Ensure user state is set immediately.
      ref.read(userProvider.notifier).overrideUser(user);

      // Register push token in background (non-blocking).
      unawaited(ref.read(apiProvider.notifier).registerDevice());

      // World-class UX: always navigate to the correct next screen after explicit login/register.
      if (storeCredentials && !updateProfile) {
        // Check email verification status first
        if (!user.emailVerified) {
          ref.read(navigationProvider).navigateOffAll(
            EmailVerificationScreen(
              email: email,
              firstName: user.first_name,
            ),
          );
        } else {
          final isOnboardingSeen = ref.read(sharedPreferencesProvider).isOnboardingSeen;
          ref.read(navigationProvider).navigateOffAll(
            afterSignIn(
              ref.read(sharedPreferencesProvider).prefs,
              seen: isOnboardingSeen,
              home: const HomeScreen(),
            ),
          );
        }
      }

      if (!completer.isCompleted) completer.complete(user);
      return user;
    } catch (e) {
      state = state.copyWith(isLoading: false);
      // CRITICAL FIX: Don't show error dialogs during splash auto-login
      // Errors are handled gracefully in navigateBasedOnCondition
      if (!splashlogin) {
        await ref.read(dialogProvider(e)).showExceptionDialog();
      }
      if (!completer.isCompleted) completer.complete(null);
      return null;
    } finally {
      if (shouldShowLoading) {
        state = state.copyWith(isLoading: false);
      }
      _loginLock = null;
    }
  }

  Future<void> register(Map<String, dynamic> registerData, {VoidCallback? onSuccess}) async {
    try {
      state = state.copyWith(isLoading: true);
      await ref.read(apiProvider.notifier).register(FormData.fromMap(registerData));
      // await ref.read(apiProvider.notifier).accountUpdate();
      "Account Updated".log('register');
      
      // Don't auto-login - user needs to verify email first
      // Navigation to verification screen is handled by the calling screen
      state = state.copyWith(isLoading: false);
      
      if (onSuccess != null) {
        onSuccess();
      }
    } catch (e) {
      state = state.copyWith(isLoading: false);
      ref.read(dialogProvider(e)).showExceptionDialog();
      return;
    }
  }

  // Future<void> updateProfile(Map<String, String?> data) async {
  //   try {
  //     setBusy();
  //     await ref.read(apiProvider).updateProfile(data: data);
  //     final emailAndPassword = ref.read(sharedPreferencesProvider).requestEmailAndPass!;
  //     final email = emailAndPassword['email']!;
  //     final password = emailAndPassword['password']!;
  //     await login(email: email, password: password, updateProfile: true);
  //     setIdle();
  //     showPlatformDialogue(title: "Profile updated successfully");
  //   } catch (e) {
  //     setIdle();
  //     showExceptionDialog(e);
  //     return;
  //   }
  // }

  // Future<void> changePassword({
  //   required String email,
  //   required String currentPassword,
  //   required String newPassword,
  // }) async {
  //   try {
  //     setBusy();
  //     await login(email: email, password: currentPassword, updateProfile: true);
  //     final token = ref.read(userProvider)!.recuperoCodice;
  //     final data = {"email": email, "password": newPassword, "token": token};
  //     await ref.read(apiProvider).changePassword(data: data);
  //     ref.read(sharedPreferencesProvider).storeEmailAndPassword(email, newPassword);
  //     setIdle();
  //     showPlatformDialogue(title: "Password updated successfully");
  //   } catch (e) {
  //     setIdle();
  //     if (e is Map && ((e['message'] ?? '') as String).contains("mismatch")) {
  //       print("mismatch");
  //       showPlatformDialogue(title: "Current password is wrong");
  //       return;
  //     }

  //     showExceptionDialog(e);
  //     return;
  //   }
  // }

  Future<void> signOut({bool deleteAccount = false}) async {
    if (deleteAccount) {
      await forgetConversationAnalytics(
        ref.read(userProvider)?.id.toString(),
      );
    }
    try {
      try {
        await ref.read(apiProvider.notifier).logout();
      } catch (_) {
        // Local sign-out continues when the server cannot be reached.
      }
      final prefs = ref.read(sharedPreferencesProvider);
      await prefs.removeEmailAndPassword();
      await prefs.clearAuthTokens();
      ref.read(apiProvider.notifier).clearToken();
      // Clear secure credentials to prevent immediate silent re-login
      // after explicit logout.
      try {
        await CredentialStorageService().clearCredentials();
      } catch (_) {
        // Ignore secure storage clear errors
      }
      "Delete Account $deleteAccount".log('signout');
      if (deleteAccount) await JourneyAccountScope(prefs.prefs).forget();
      
      // Try to unregister device, but don't block if it fails
      if (deleteAccount == false) {
        try {
          await ref.read(apiProvider.notifier).unregisterDevice().timeout(
            const Duration(seconds: 5),
            onTimeout: () {
              throw TimeoutException('Unregister device timeout');
            },
          );
        } catch (e) {
          // Log but continue - logout should work even if backend is unavailable
          logger.warn('Failed to unregister device during logout, continuing', error: e);
        }
      }

      // Clear user state immediately
      ref.read(userProvider.notifier).overrideUser(null);
      
      // Navigate based on condition (will show login or onboarding)
      navigateBasedOnCondition();
      
      // Small delay to ensure navigation completes
      await Future.delayed(const Duration(milliseconds: 500));
    } catch (e) {
      // Even if something fails, ensure user is logged out locally
      logger.error('Error during signOut, forcing local logout', error: e);
      ref.read(userProvider.notifier).overrideUser(null);
      final prefs = ref.read(sharedPreferencesProvider);
      await prefs.removeEmailAndPassword();
      await prefs.clearAuthTokens();
      ref.read(apiProvider.notifier).clearToken();
      if (deleteAccount) await JourneyAccountScope(prefs.prefs).forget();
      try {
        await CredentialStorageService().clearCredentials();
      } catch (_) {
        // Ignore secure storage clear errors
      }
      navigateBasedOnCondition();
    }
  }
}
