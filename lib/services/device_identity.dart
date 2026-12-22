import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

/// Apple Services ID for Sign in with Apple on Android and the web.
///
/// Leave this null until a real Services ID is committed. Do not invent one.
const String? kAppleServicesId = null;

/// Test seam. Production reads [kAppleServicesId] and the current platform.
@visibleForTesting
bool? debugAppleSignInOffered;

/// Honest learner copy when Android cannot offer Sign in with Apple.
const String appleSignInUnavailableCopy =
    'Sign in with Apple works on iPhone and iPad. This Android build has no Apple Services ID, so that option stays off. Use Google or an email link.';

/// Whether the current build can start Sign in with Apple.
bool appleSignInOffered({TargetPlatform? platform}) {
  final override = debugAppleSignInOffered;
  if (override != null) return override;
  final current = platform ?? defaultTargetPlatform;
  if (current == TargetPlatform.iOS || current == TargetPlatform.macOS) {
    return true;
  }
  final servicesId = kAppleServicesId;
  return servicesId != null && servicesId.trim().isNotEmpty;
}

class DeviceIdentity {
  static var _googleReady = false;

  static Future<String?> googleIdToken() async {
    final google = GoogleSignIn.instance;
    if (!_googleReady) {
      await google.initialize();
      _googleReady = true;
    }
    if (!google.supportsAuthenticate()) return null;
    final account = await google.authenticate();
    final token = account.authentication.idToken;
    if (token == null || token.isEmpty) return null;
    return token;
  }

  static Future<String?> appleIdToken() async {
    if (!appleSignInOffered()) return null;
    if (!await SignInWithApple.isAvailable()) return null;
    final credential = await SignInWithApple.getAppleIDCredential(
      scopes: const [
        AppleIDAuthorizationScopes.email,
        AppleIDAuthorizationScopes.fullName,
      ],
    );
    final token = credential.identityToken;
    if (token == null || token.isEmpty) return null;
    return token;
  }
}
