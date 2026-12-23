import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Trimmed route `language`, or null when the argument is missing or blank.
/// Does not invent Yoruba or `yo`.
String? namedRouteLanguageArg(Object? arguments) {
  if (arguments is! Map) return null;
  final String lang = arguments['language']?.toString().trim() ?? '';
  if (lang.isEmpty) return null;
  return lang;
}

String? _normalizedStoredLearnerLanguage(String? raw) {
  final String trimmed = raw?.trim() ?? '';
  if (trimmed.isEmpty) return null;
  return trimmed.toLowerCase();
}

String? _storedLearnerLanguageFromOnboardingJson(String? raw) {
  if (raw == null || raw.trim().isEmpty) return null;
  try {
    final Object? decoded = jsonDecode(raw);
    if (decoded is! Map) return null;
    final Map<String, dynamic> map = Map<String, dynamic>.from(decoded);
    return _normalizedStoredLearnerLanguage(
      map['learning_language']?.toString() ??
          map['selectedLanguage']?.toString(),
    );
  } catch (_) {
    return null;
  }
}

/// Stored learner language for named routes that omit `language`.
///
/// Reads SharedPreferences `learning_language`, then onboarding
/// `learning_language` / `selectedLanguage`. Returns null when none is stored.
/// Does not invent Yoruba.
Future<String?> resolveNamedRouteStoredLearnerLanguage({
  SharedPreferences? prefs,
}) async {
  final SharedPreferences store =
      prefs ?? await SharedPreferences.getInstance();
  final String? fromPrefs = _normalizedStoredLearnerLanguage(
    store.getString('learning_language'),
  );
  if (fromPrefs != null) return fromPrefs;
  return _storedLearnerLanguageFromOnboardingJson(
        store.getString('onboarding_data'),
      ) ??
      _storedLearnerLanguageFromOnboardingJson(
        store.getString('onboarding_answers'),
      );
}

/// Trimmed explicit language, or null when missing or blank.
/// Does not invent Yoruba or `yo`.
String? honestLearnerLanguage(String? raw) {
  final String trimmed = raw?.trim() ?? '';
  if (trimmed.isEmpty) return null;
  return trimmed;
}

/// Loads the stored learner language when a screen has none.
///
/// A stored language opens [builder]. A missing language stays unlabeled.
/// A failed load shows Retry.
class NamedRouteStoredLanguageGate extends StatefulWidget {
  const NamedRouteStoredLanguageGate({
    required this.builder,
    this.loadLanguage,
    super.key,
  });

  final Widget Function(String language) builder;

  /// Test seam. Production uses [resolveNamedRouteStoredLearnerLanguage].
  final Future<String?> Function()? loadLanguage;

  @override
  State<NamedRouteStoredLanguageGate> createState() =>
      _NamedRouteStoredLanguageGateState();
}

class _NamedRouteStoredLanguageGateState
    extends State<NamedRouteStoredLanguageGate> {
  late Future<String?> _languageFuture;

  Future<String?> _load() {
    return (widget.loadLanguage ?? resolveNamedRouteStoredLearnerLanguage)();
  }

  @override
  void initState() {
    super.initState();
    _languageFuture = _load();
  }

  void _retryLanguage() {
    setState(() {
      _languageFuture = _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = l10nOf(context);
    return FutureBuilder<String?>(
      future: _languageFuture,
      builder: (BuildContext context, AsyncSnapshot<String?> snapshot) {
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
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(l10n.errorOccurred, textAlign: TextAlign.center),
                    TextButton(
                      onPressed: _retryLanguage,
                      child: Text(l10n.lessonRetry),
                    ),
                  ],
                ),
              ),
            ),
          );
        }
        final String? language = snapshot.data?.trim();
        if (language == null || language.isEmpty) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  l10n.commonStateUnavailable,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          );
        }
        return widget.builder(language);
      },
    );
  }
}
