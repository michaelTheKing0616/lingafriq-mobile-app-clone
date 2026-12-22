import 'package:flutter/material.dart';
import 'package:lingafriq/design/states/empty_state.dart';
import 'package:lingafriq/design/states/error_state.dart';
import 'package:lingafriq/design/states/offline_state.dart';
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
    this.emptyTitle = 'Nothing to show yet',
    this.emptyWhat = 'No reviewed items came back.',
    this.emptyWhy = 'This screen does not invent practice content.',
    this.emptyNext = 'Try again after content is published.',
    super.key,
  });

  final PracticeLoadKind kind;
  final VoidCallback onRetry;
  final String emptyTitle;
  final String emptyWhat;
  final String emptyWhy;
  final String emptyNext;

  static const Key loadingKey = Key('practice-status-loading');
  static const Key emptyKey = Key('practice-status-empty');
  static const Key errorKey = Key('practice-status-error');
  static const Key offlineKey = Key('practice-status-offline');

  @override
  Widget build(BuildContext context) {
    switch (kind) {
      case PracticeLoadKind.loading:
        return const Center(
          key: loadingKey,
          child: CircularProgressIndicator(),
        );
      case PracticeLoadKind.offline:
        return LingOfflineState(
          key: offlineKey,
          whatHappened: 'The phone has no network.',
          why: 'This practice list is not saved on the phone.',
          whatToDo: 'Connect, then try again.',
          queuedActions: 0,
          actionLabel: 'Try again',
          onAction: onRetry,
        );
      case PracticeLoadKind.error:
        return LingErrorState(
          key: errorKey,
          whatHappened: 'This practice list did not load.',
          why: 'The request failed or returned unreadable data.',
          whatToDo: 'Try again.',
          actionLabel: 'Try again',
          onAction: onRetry,
        );
      case PracticeLoadKind.empty:
        return LingEmptyState(
          key: emptyKey,
          title: emptyTitle,
          whatHappened: emptyWhat,
          why: emptyWhy,
          whatToDo: emptyNext,
          actionLabel: 'Try again',
          onAction: onRetry,
        );
      case PracticeLoadKind.ready:
        return const SizedBox.shrink();
    }
  }
}
