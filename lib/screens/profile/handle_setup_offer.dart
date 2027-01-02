import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/models/profile_model.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/screens/onboarding/steps/home_step.dart' show MenuRow;
import 'package:lingafriq/screens/onboarding/v2/journey_ui.dart';
import 'package:lingafriq/screens/profile/global_handle_edit_screen.dart';
import 'package:lingafriq/services/age_band_service.dart';
import 'package:lingafriq/utils/structured_logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _tag = 'handle_setup';

/// How long onboarding waits to learn whether a handle exists.
const handleLookupLimit = Duration(seconds: 4);

/// Server client behind the setup offer.
final handleClientProvider = Provider<HandleClient>((ref) => ApiHandleClient());

/// The handle stored on [user], without the leading @.
String? storedHandleOf(ProfileModel? user) {
  final plain = user?.global_id?.trim().replaceFirst('@', '').trim();
  return plain == null || plain.isEmpty ? null : plain;
}

/// True unless this device knows the learner is an adult.
Future<bool> _needsPrivateCopy() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    return AgeBandService(prefs).storedBand != AgeBand.adult;
  } catch (e) {
    logger.warn('age band unreadable', tag: _tag, error: e);
    return true;
  }
}

/// Opens the handle editor and returns the handle the server confirmed.
Future<String?> _openEditor(
  BuildContext context,
  HandleClient client, {
  String? current,
}) async {
  String? confirmed;
  await Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      settings: const RouteSettings(name: GlobalHandleEditScreen.routePath),
      builder: (_) => GlobalHandleEditScreen(
        client: client,
        currentGlobalId: current,
        onConfirmed: (handle) => confirmed = handle,
      ),
    ),
  );
  return confirmed;
}

/// F-138 AC1: offers handle setup on the profile of a signed-in learner
/// who has none. With [showStored] it also shows a stored handle.
class ProfileHandleSetup extends ConsumerStatefulWidget {
  const ProfileHandleSetup({
    super.key,
    this.showStored = false,
    this.padding = const EdgeInsets.only(bottom: JSpace.lg),
  });

  final bool showStored;
  final EdgeInsetsGeometry padding;

  @override
  ConsumerState<ProfileHandleSetup> createState() => _ProfileHandleSetupState();
}

class _ProfileHandleSetupState extends ConsumerState<ProfileHandleSetup> {
  bool _private = true;
  bool _open = false;

  @override
  void initState() {
    super.initState();
    unawaited(_loadAge());
  }

  Future<void> _loadAge() async {
    final private = await _needsPrivateCopy();
    if (mounted && private != _private) setState(() => _private = private);
  }

  Future<void> _edit(int userId, String? current) async {
    if (_open) return;
    _open = true;
    final users = ref.read(userProvider.notifier);
    try {
      final handle = await _openEditor(
        context,
        ref.read(handleClientProvider),
        current: current,
      );
      if (handle != null) users.keepHandle(userId, handle);
    } catch (e) {
      logger.warn('handle editor failed', tag: _tag, error: e);
    } finally {
      _open = false;
    }
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final id = ref.watch(userProvider.select((u) => u?.id));
    final handle = ref.watch(userProvider.select(storedHandleOf));
    if (id == null || (handle != null && !widget.showStored)) {
      return const SizedBox.shrink();
    }
    final l = l10nOf(context);
    return Padding(
      padding: widget.padding,
      child: JourneyTheme(
        child: Builder(
          builder: (context) {
            if (handle != null) {
              return MenuRow(
                key: const Key('profile-handle-row'),
                leading: const JourneyBadge(JourneyGlyph.user, size: JSpace.x3),
                title: '\u2066@$handle\u2069',
                subtitle: l.f138Change,
                onTap: () => _edit(id, handle),
              );
            }
            return JourneyPanel(
              outlined: true,
              padding: const EdgeInsets.all(JSpace.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    header: true,
                    child: Text(l.f138OfferTitle, style: context.jt.h3),
                  ),
                  const JGap(JSpace.xs),
                  Text(
                    _private ? l.f138OfferBodyPrivate : l.f138OfferBody,
                    style: context.jt.small,
                  ),
                  if (_private) ...[
                    const JGap(JSpace.sm),
                    _MinorTip(l.f138MinorTip),
                  ],
                  const JGap(JSpace.lg),
                  JourneyButton(
                    key: const Key('profile-handle-setup'),
                    label: l.f138Choose,
                    onPressed: () => _edit(id, null),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _MinorTip extends StatelessWidget {
  const _MinorTip(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    key: const Key('handle-minor-tip'),
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      JourneyIcon(
        JourneyGlyph.shield,
        size: JSpace.icon,
        color: context.jc.ink,
      ),
      const JGap(JSpace.sm),
      Expanded(child: Text(text, style: context.jt.label)),
    ],
  );
}

/// F-138 AC1: offers handle setup right after an account is created.
/// Returns at once when a handle exists or the server cannot say.
Future<void> offerHandleAfterSignUp(Ref ref, BuildContext context) async {
  final user = ref.read(userProvider);
  if (storedHandleOf(user) != null) return;
  final client = ref.read(handleClientProvider);
  final view = await client.load().timeout(
    handleLookupLimit,
    onTimeout: () => const HandleView.error(),
  );
  if (view.status != HandlePageStatus.empty) {
    if (view.status != HandlePageStatus.ready) {
      logger.warn('handle lookup ${view.status.name}', tag: _tag);
    }
    return;
  }
  final private = await _needsPrivateCopy();
  if (!context.mounted) return;
  final users = ref.read(userProvider.notifier);
  final handle = await Navigator.of(context).push<String>(
    MaterialPageRoute<String>(
      builder: (_) => JourneyFrame(
        child: _SignUpOffer(client: client, private: private),
      ),
    ),
  );
  if (handle != null && user != null) users.keepHandle(user.id, handle);
}

class _SignUpOffer extends StatefulWidget {
  const _SignUpOffer({required this.client, required this.private});
  final HandleClient client;
  final bool private;

  @override
  State<_SignUpOffer> createState() => _SignUpOfferState();
}

class _SignUpOfferState extends State<_SignUpOffer> {
  bool _open = false;

  Future<void> _choose() async {
    if (_open) return;
    _open = true;
    String? handle;
    try {
      handle = await _openEditor(context, widget.client);
    } catch (e) {
      logger.warn('handle editor failed', tag: _tag, error: e);
    } finally {
      _open = false;
    }
    if (mounted && handle != null) Navigator.of(context).pop(handle);
  }

  @override
  Widget build(BuildContext context) {
    final l = l10nOf(context);
    return JourneyPage(
      key: const Key('onboarding-handle-offer'),
      centered: true,
      actions: [
        JourneyButton(
          key: const Key('onboarding-handle-setup'),
          label: l.f138Choose,
          onPressed: _choose,
        ),
        JourneyButton(
          key: const Key('onboarding-handle-skip'),
          label: l.f138Skip,
          kind: JButtonKind.quiet,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
      children: [
        Center(
          child: JourneyBadge(
            JourneyGlyph.user,
            size: JSpace.x8,
            background: context.jc.goldSoft,
            filled: true,
          ),
        ),
        const JGap(JSpace.xl),
        JourneyHeader(
          center: true,
          title: l.f138OfferTitle,
          body: widget.private ? l.f138OfferBodyPrivate : l.f138OfferBody,
        ),
        if (widget.private) ...[
          const JGap(JSpace.lg),
          JourneyNotice(
            key: const Key('handle-minor-tip'),
            body: l.f138MinorTip,
            glyph: JourneyGlyph.shield,
          ),
        ],
        const JGap(JSpace.lg),
        Text(l.f138Later, textAlign: TextAlign.center, style: context.jt.small),
      ],
    );
  }
}
