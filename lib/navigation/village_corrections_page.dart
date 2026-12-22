import 'package:flutter/material.dart';
import 'package:lingafriq/design/states/empty_state.dart';
import 'package:lingafriq/design/states/error_state.dart';
import 'package:lingafriq/design/components/ling_state.dart';
import 'package:lingafriq/design/tokens.g.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/services/social/peer_learning_service.dart';

/// Village corrections feed. Loads community corrections from the live API.
class VillageCorrectionsPage extends StatefulWidget {
  const VillageCorrectionsPage({super.key, this.loader});

  final Future<CommunityCorrectionsPage> Function()? loader;

  static const Key pageKey = ValueKey<String>('village-corrections');

  @override
  State<VillageCorrectionsPage> createState() => _VillageCorrectionsPageState();
}

class _VillageCorrectionsPageState extends State<VillageCorrectionsPage> {
  late Future<CommunityCorrectionsPage> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<CommunityCorrectionsPage> _load() {
    final Future<CommunityCorrectionsPage> Function()? loader = widget.loader;
    if (loader != null) return loader();
    return PeerLearningService().fetchCommunityCorrections();
  }

  void _retry() {
    setState(() {
      _future = _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = l10nOf(context);
    final LingPalette palette = LingPalette.of(Theme.of(context).brightness);
    return Scaffold(
      key: VillageCorrectionsPage.pageKey,
      backgroundColor: palette.surface,
      appBar: AppBar(title: Text(l10n.hubHVillageCorrections)),
      body: FutureBuilder<CommunityCorrectionsPage>(
        future: _future,
        builder:
            (
              BuildContext context,
              AsyncSnapshot<CommunityCorrectionsPage> snap,
            ) {
              if (snap.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snap.hasError) {
                return LingErrorState(
                  whatHappened: l10n.hubHPlayErrorWhat,
                  why: l10n.hubHPlayErrorWhy,
                  whatToDo: l10n.hubHPlayErrorNext,
                  actionLabel: l10n.commonActionTryAgain,
                  unavailableLabel: l10n.commonStateUnavailable,
                  onAction: _retry,
                );
              }
              final List<CommunityCorrectionFeedItem> items =
                  snap.data?.corrections ??
                  const <CommunityCorrectionFeedItem>[];
              if (items.isEmpty) {
                return LingEmptyState(
                  title: l10n.hubHVillageCorrections,
                  whatHappened: l10n.hubHPlayEmptyWhat,
                  why: l10n.hubHPlayEmptyWhy,
                  whatToDo: l10n.hubHPlayEmptyNext,
                  actionLabel: l10n.commonActionTryAgain,
                  unavailableLabel: l10n.commonStateUnavailable,
                  onAction: _retry,
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.all(LingAfriqTokens.spacing16),
                itemCount: items.length,
                separatorBuilder: (_, __) =>
                    const SizedBox(height: LingAfriqTokens.spacing8),
                itemBuilder: (BuildContext context, int index) {
                  final CommunityCorrectionFeedItem item = items[index];
                  return ListTile(
                    title: Text(item.originalText),
                    subtitle: Text(item.correctedText),
                  );
                },
              );
            },
      ),
    );
  }
}
