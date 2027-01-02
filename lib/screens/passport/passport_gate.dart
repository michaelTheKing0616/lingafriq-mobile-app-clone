import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/navigation/stored_learner_language.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/screens/onboarding/steps/home_step.dart' show MenuRow;
import 'package:lingafriq/screens/onboarding/v2/journey_app_exits.dart'
    show openPlacementRetake;
import 'package:lingafriq/screens/onboarding/v2/journey_ui.dart';
import 'package:lingafriq/screens/passport/passport_availability.dart';
import 'package:lingafriq/screens/passport/passport_proctored_session_screen.dart';
import 'package:lingafriq/services/journey_account_scope.dart';
import 'package:lingafriq/utils/structured_logger.dart';
import 'package:lingafriq/utils/supported_languages.dart';
import 'package:shared_preferences/shared_preferences.dart';

export 'package:lingafriq/screens/passport/passport_availability.dart';

const _tag = 'passport';

/// Lowest level that opens Passport. Matches assets/config/unlock_stages.json.
const passportMinLevel = 'A2';
const _levels = ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'];

enum PassportAccess { open, below, unknown }

/// The CEFR band in [raw], or null when it is not one.
String? passportLevel(String? raw) {
  final v = raw?.trim().toUpperCase();
  return _levels.contains(v) ? v : null;
}

/// Only a known level at or above [passportMinLevel] opens Passport.
PassportAccess passportAccess(String? level) {
  final v = passportLevel(level);
  if (v == null) return PassportAccess.unknown;
  return _levels.indexOf(v) >= _levels.indexOf(passportMinLevel)
      ? PassportAccess.open
      : PassportAccess.below;
}

/// The server-checked level for [language]. A level saved without a
/// language does not count, because it may belong to another one.
String? checkedLevelFor(JourneyRecord r, String language) =>
    r.validatedLanguage == journeyLanguageCode(language)
    ? passportLevel(r.validatedLevel)
    : null;

/// Passport's server knows languages by name, such as `yoruba`.
String passportLanguage(String raw) {
  final v = raw.trim().toLowerCase();
  return SupportedLanguages.getKeyFromCode(v) ??
      SupportedLanguages.getKeyFromDisplayName(v) ??
      v;
}

typedef LevelCheckOpener = Future<void> Function(
  BuildContext context, {
  String? language,
});

final passportLevelCheckProvider = Provider<LevelCheckOpener>(
  (ref) => openPlacementRetake,
);

/// F-033 AC1: keeps Passport closed while it is unavailable or below A2,
/// and asks for consent before any session starts.
class PassportGate extends ConsumerStatefulWidget {
  const PassportGate({super.key, required this.language, required this.child});

  /// Empty means the learner's stored language.
  final String language;
  final Widget Function(String language) child;

  @override
  ConsumerState<PassportGate> createState() => _PassportGateState();
}

class _PassportGateState extends ConsumerState<PassportGate> {
  bool _loaded = false;
  bool _failed = false;
  bool _checkFailed = false;
  bool _agreed = false;
  String? _language;
  String? _level;

  @override
  void initState() {
    super.initState();
    JourneyProgressStore.changes.addListener(_reload);
    _reload();
  }

  @override
  void dispose() {
    JourneyProgressStore.changes.removeListener(_reload);
    super.dispose();
  }

  void _reload() => unawaited(_load());

  Future<void> _load() async {
    try {
      final user = ref.read(userProvider);
      final prefs = await SharedPreferences.getInstance();
      final record = JourneyProgressStore(prefs).read();
      final language =
          honestLearnerLanguage(widget.language) ??
          await resolveNamedRouteStoredLearnerLanguage(prefs: prefs) ??
          honestLearnerLanguage(user?.learningLanguage) ??
          record.validatedLanguage;
      final owner = JourneyAccountScope(prefs).owner;
      // Another account's level on this device never counts.
      final foreign = user != null && owner != null && owner != '${user.id}';
      if (!mounted) return;
      setState(() {
        _language = language;
        _level = language == null || foreign
            ? null
            : checkedLevelFor(record, language);
        _loaded = true;
        _failed = false;
      });
    } catch (e) {
      logger.error('level unreadable', tag: _tag, error: e);
      if (mounted) {
        setState(() {
          _level = null;
          _loaded = true;
          _failed = true;
        });
      }
    }
  }

  Future<void> _check() async {
    setState(() => _checkFailed = false);
    try {
      await ref.read(passportLevelCheckProvider)(
        context,
        language: journeyLanguageCode(_language!),
      );
    } catch (e) {
      logger.warn('level check failed', tag: _tag, error: e);
      if (mounted) setState(() => _checkFailed = true);
    }
    if (mounted) await _load();
  }

  void _leave() => Navigator.of(context).maybePop();

  @override
  Widget build(BuildContext context) {
    final language = _language;
    final access = passportAccess(_level);
    final available = settledAvailability(
      ref.watch(passportAvailabilityProvider),
    );
    if (available == PassportAvailability.closed ||
        available == PassportAvailability.unknown) {
      return PassportStop.unavailable(
        context,
        key: const Key('passport-unavailable'),
        onRetry: available == PassportAvailability.unknown
            ? () => ref.invalidate(passportAvailabilityProvider)
            : null,
      );
    }
    if (_agreed &&
        available == PassportAvailability.open &&
        language != null &&
        access == PassportAccess.open) {
      return widget.child(language);
    }
    final l = l10nOf(context);
    final bar = JourneyTopBar(backLabel: l.journeyBack, onBack: _leave);
    Widget page(
      String id,
      List<Widget> children, [
      List<Widget> actions = const [],
    ]) => JourneyFrame(
      child: JourneyPage(
        key: Key(id),
        topBar: bar,
        actions: actions,
        children: children,
      ),
    );
    final back = JourneyButton(
      key: const Key('passport-back'),
      label: l.f033Back,
      kind: JButtonKind.quiet,
      onPressed: _leave,
    );

    if (!_loaded || available == null) {
      return page('passport-loading', [
        JourneySkeleton(
          semanticLabel: available == null ? l.f033Checking : l.f033Loading,
        ),
      ]);
    }
    if (_failed) {
      return page(
        'passport-error',
        [
          JourneyEmpty(
            glyph: JourneyGlyph.warning,
            title: l.f033ErrorTitle,
            body: l.f033ErrorBody,
          ),
        ],
        [
          JourneyButton(
            key: const Key('passport-retry'),
            label: l.f033Retry,
            onPressed: _reload,
          ),
          back,
        ],
      );
    }
    if (language == null) {
      return page(
        'passport-no-language',
        [
          JourneyEmpty(
            glyph: JourneyGlyph.globe,
            title: l.f033NoLanguageTitle,
            body: l.f033NoLanguageBody,
          ),
        ],
        [back],
      );
    }
    final name =
        SupportedLanguages.getLanguageInfo(passportLanguage(language))['name']
            as String? ??
        language;

    if (access == PassportAccess.open) {
      return page(
        'passport-consent',
        [
          JourneyHeader(
            overline: name,
            title: l.f033ReadyTitle,
            body: l.f033ReadyBody(_level!),
          ),
          const JGap(JSpace.xl),
          _Rules([
            (JourneyGlyph.mic, l.f033RuleVoice),
            (JourneyGlyph.phone, l.f033RuleStay),
            (JourneyGlyph.home, l.f033RuleQuiet),
            (JourneyGlyph.shield, l.f033RuleResult),
          ]),
        ],
        [
          JourneyButton(
            key: const Key('passport-agree'),
            label: l.f033Agree,
            onPressed: () => setState(() => _agreed = true),
          ),
          JourneyButton(
            key: const Key('passport-decline'),
            label: l.f033Decline,
            kind: JButtonKind.quiet,
            onPressed: _leave,
          ),
        ],
      );
    }

    final below = access == PassportAccess.below;
    return page(
      'passport-locked',
      [
        const Align(
          alignment: AlignmentDirectional.centerStart,
          child: JourneyBadge(JourneyGlyph.lock),
        ),
        const JGap(JSpace.lg),
        JourneyHeader(
          overline: name,
          title: l.f033LockedTitle(passportMinLevel),
          body: l.f033LockedBody,
        ),
        const JGap(JSpace.xl),
        JourneyNotice(
          key: Key(below ? 'passport-below' : 'passport-unknown'),
          title: below ? l.f033YourLevel(_level!) : l.f033Unknown,
          body: below ? l.f033BelowBody : l.f033UnknownBody,
          glyph: below ? JourneyGlyph.path : JourneyGlyph.question,
          tone: JTone.warm,
          live: false,
        ),
        const JGap(JSpace.xl),
        SectionTitle(l.f033NeedTitle),
        _Rules([
          (JourneyGlyph.target, l.f033NeedLevel(passportMinLevel)),
          (JourneyGlyph.shield, l.f033NeedCheck),
        ]),
        if (_checkFailed) ...[
          const JGap(JSpace.lg),
          JourneyNotice(body: l.f033CheckFailed, tone: JTone.danger),
        ],
      ],
      [
        JourneyButton(
          key: const Key('passport-check'),
          label: below ? l.f033Recheck : l.f033Check,
          onPressed: _check,
        ),
        back,
      ],
    );
  }
}

class _Rules extends StatelessWidget {
  const _Rules(this.rules);
  final List<(JourneyGlyph, String)> rules;

  @override
  Widget build(BuildContext context) => JourneyPanel(
    outlined: true,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: JSpace.lg,
      children: [
        for (final (glyph, text) in rules)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              JourneyIcon(glyph, color: context.jc.brand),
              const JGap(JSpace.md),
              Expanded(child: Text(text, style: context.jt.body)),
            ],
          ),
      ],
    ),
  );
}

/// Way into Passport from the Me tab.
class PassportEntry extends ConsumerWidget {
  const PassportEntry({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = l10nOf(context);
    final hint = switch (settledAvailability(
      ref.watch(passportAvailabilityProvider),
    )) {
      PassportAvailability.open => l.f033MeHint,
      PassportAvailability.closed => l.f033MeOff,
      PassportAvailability.unknown => l.f033MeUnknown,
      null => l.f033Checking,
    };
    return JourneyTheme(
      child: Builder(
        builder: (context) => Padding(
          padding: const EdgeInsets.only(bottom: JSpace.sm),
          child: MenuRow(
            key: const Key('me-passport'),
            leading: const JourneyBadge(JourneyGlyph.shield, size: JSpace.x3),
            title: l.f033Name,
            subtitle: hint,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) =>
                    const PassportProctoredSessionScreen(language: ''),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
