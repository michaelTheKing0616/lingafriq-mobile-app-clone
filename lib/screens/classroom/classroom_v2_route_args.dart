import 'package:flutter/material.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';

/// Shared [Navigator] `arguments` for classroom v2 roster, assignments, and privacy routes
/// (Stitch hub, `Navigator.pushNamed`, dashboards).
final class ClassroomV2RouteArgs {
  ClassroomV2RouteArgs._();

  /// [tribeId] is null when missing or blank — show [missingTribeIdScaffold].
  /// [tribeName] is empty when missing or blank. A stored name is kept.
  static ({String? tribeId, String tribeName}) parse(Object? arguments) {
    if (arguments is! Map) {
      return (tribeId: null, tribeName: '');
    }
    final args = Map<String, dynamic>.from(arguments);
    final rawId = args['tribeId']?.toString().trim() ?? '';
    final name = args['tribeName']?.toString().trim() ?? '';
    if (rawId.isEmpty) return (tribeId: null, tribeName: name);
    return (tribeId: rawId, tribeName: name);
  }

  /// Shown when [parse] returns a null `tribeId`. [pushNamedRoute] is the exact string passed to
  /// `Navigator.pushNamed` (e.g. `/classroom-roster-v2`).
  static Widget missingTribeIdScaffold(BuildContext context, String pushNamedRoute) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.errorOccurred)),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Text(
              'Missing tribeId.\n\n'
              'Use: Navigator.pushNamed(context, "$pushNamedRoute", '
              'arguments: {"tribeId": "<classroom tribe id>", "tribeName": "My class"});',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}
