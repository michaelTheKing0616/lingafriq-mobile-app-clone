import 'package:flutter/material.dart';
import 'package:lingafriq/design/states/empty_state.dart';
import 'package:lingafriq/design/states/error_state.dart';
import 'package:lingafriq/design/states/offline_state.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/services/connectivity_service.dart';

/// Load outcome for practice and culture screens.
enum PracticeLoadKind { loading, ready, empty, error, offline }

/// Resolves connectivity before a network fetch. Tests may inject [isOnline].
Future<bool> practiceIsOnline({Future<bool> Function()? isOnline}) {
  return (isOnline ?? ConnectivityService.hasInternet)();
}

/// Shared loading, empty, error-with-retry, and offline panels.
class PracticeStatusPanel extends StatelessWidget {
  const PracticeStatusPanel({
    required this.kind,
    required this.onRetry,
    this.emptyTitle,
    this.emptyWhat,
    this.emptyWhy,
    this.emptyNext,
    this.retryLabel,
    super.key,
  });

  final PracticeLoadKind kind;
  final VoidCallback onRetry;
  final String? emptyTitle;
  final String? emptyWhat;
  final String? emptyWhy;
  final String? emptyNext;
  final String? retryLabel;

  static const Key loadingKey = Key('practice-status-loading');
  static const Key emptyKey = Key('practice-status-empty');
  static const Key errorKey = Key('practice-status-error');
  static const Key offlineKey = Key('practice-status-offline');

  @override
  Widget build(BuildContext context) {
    final l10n = l10nOf(context);
    switch (kind) {
      case PracticeLoadKind.loading:
        return const Center(
          key: loadingKey,
          child: CircularProgressIndicator(),
        );
      case PracticeLoadKind.offline:
        return LingOfflineState(
          key: offlineKey,
          whatHappened: l10n.shellOfflineWhat,
          why: l10n.practiceStatusOfflineWhy,
          whatToDo: l10n.shellOfflineNext,
          queuedActions: 0,
          actionLabel: retryLabel ?? l10n.commonActionTryAgain,
          onAction: onRetry,
        );
      case PracticeLoadKind.error:
        return LingErrorState(
          key: errorKey,
          whatHappened: l10n.practiceStatusErrorWhat,
          why: l10n.practiceStatusErrorWhy,
          whatToDo: retryLabel ?? l10n.commonActionTryAgain,
          actionLabel: retryLabel ?? l10n.commonActionTryAgain,
          onAction: onRetry,
        );
      case PracticeLoadKind.empty:
        return LingEmptyState(
          key: emptyKey,
          title: emptyTitle ?? l10n.practiceStatusEmptyTitle,
          whatHappened: emptyWhat ?? l10n.practiceStatusEmptyWhat,
          why: emptyWhy ?? l10n.practiceStatusEmptyWhy,
          whatToDo: emptyNext ?? l10n.practiceStatusEmptyNext,
          actionLabel: retryLabel ?? l10n.commonActionTryAgain,
          onAction: onRetry,
        );
      case PracticeLoadKind.ready:
        return const SizedBox.shrink();
    }
  }
}
