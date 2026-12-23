import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lingafriq/navigation/stored_learner_language.dart';
import 'package:lingafriq/screens/lens/lens_screen.dart';
import 'package:lingafriq/screens/lens/see_it_in_the_wild.dart';

/// Top bar with a Lens entry action on every main tab (P7-915 AC1).
class AppTopBar extends StatelessWidget implements PreferredSizeWidget {
  const AppTopBar({
    super.key,
    this.title,
    this.actions,
    this.showBackButton = false,
    this.language,
    this.lensPreflight,
    this.loadLanguage,
  });

  final String? title;
  final List<Widget>? actions;
  final bool showBackButton;

  /// Explicit Lens language. Missing or blank stays unlabeled and does not
  /// become Yoruba, `yoruba`, or `yo`.
  final String? language;
  final LensAvailability? lensPreflight;

  /// Test seam. Production uses [resolveNamedRouteStoredLearnerLanguage].
  final Future<String?> Function()? loadLanguage;

  static List<Widget> lensActions({
    required BuildContext context,
    String? language,
    LensAvailability? preflight,
    Future<String?> Function()? loadLanguage,
  }) {
    return [
      LensTopBarButton(
        language: language,
        preflight: preflight,
        loadLanguage: loadLanguage,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final merged = <Widget>[
      ...?actions,
      LensTopBarButton(
        language: language,
        preflight: lensPreflight,
        loadLanguage: loadLanguage,
      ),
    ];
    return AppBar(
      title: title != null ? Text(title!) : null,
      automaticallyImplyLeading: showBackButton,
      actions: merged,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class LensTopBarButton extends StatelessWidget {
  const LensTopBarButton({
    super.key,
    this.language,
    this.preflight,
    this.loadLanguage,
  });

  /// Explicit Lens language. Missing or blank stays unlabeled.
  final String? language;
  final LensAvailability? preflight;

  /// Test seam. Production uses [resolveNamedRouteStoredLearnerLanguage].
  final Future<String?> Function()? loadLanguage;

  Future<void> _openLens(BuildContext context) async {
    HapticFeedback.lightImpact();
    final String? explicit = honestLearnerLanguage(language);
    if (explicit != null) {
      await openLensEntry(
        context,
        intent: LensEntryIntent(language: explicit),
        preflight: preflight,
      );
      return;
    }

    final LensAvailability availability =
        preflight ?? await probeLensAvailability();
    if (!context.mounted) return;
    if (!availability.available) {
      await showLensUnavailableExplanation(context);
      return;
    }

    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => NamedRouteStoredLanguageGate(
          loadLanguage: loadLanguage,
          builder: (String storedLanguage) =>
              LensScreen(fallbackLanguage: storedLanguage),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: kLensEntryLabel,
      child: SizedBox(
        width: 48,
        height: 48,
        child: IconButton(
          tooltip: kLensEntryLabel,
          icon: const Icon(Icons.center_focus_strong_outlined),
          onPressed: () {
            _openLens(context);
          },
        ),
      ),
    );
  }
}
