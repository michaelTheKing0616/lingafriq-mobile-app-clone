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

  List<CommunityCorrectionFeedItem> _storedRows(
    CommunityCorrectionsPage page,
  ) {
    return page.corrections
        .where((CommunityCorrectionFeedItem item) => item.hasStoredCorrectionText)
        .toList();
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
              if (snap.hasError || snap.data == null) {
                return LingErrorState(
                  whatHappened: l10n.hubHPlayErrorWhat,
                  why: l10n.hubHPlayErrorWhy,
                  whatToDo: l10n.hubHPlayErrorNext,
                  actionLabel: 'Retry',
                  unavailableLabel: l10n.commonStateUnavailable,
                  onAction: _retry,
                );
              }
              final List<CommunityCorrectionFeedItem> items = _storedRows(
                snap.data!,
              );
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
                    subtitle: _CorrectionDetails(item: item),
                  );
                },
              );
            },
      ),
    );
  }
}

class _CorrectionDetails extends StatelessWidget {
  const _CorrectionDetails({required this.item});

  final CommunityCorrectionFeedItem item;

  @override
  Widget build(BuildContext context) {
    final List<Widget> lines = <Widget>[
      Text(item.correctedText),
    ];
    final String? status = item.status;
    if (status != null && status.trim().isNotEmpty) {
      lines.add(Text(status));
    }
    final int? upvotes = item.upvotes;
    if (upvotes != null) {
      lines.add(Text('$upvotes'));
    }
    final int? downvotes = item.downvotes;
    if (downvotes != null) {
      lines.add(Text('$downvotes'));
    }
    if (lines.length == 1) {
      return lines.first;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: lines,
    );
  }
}
