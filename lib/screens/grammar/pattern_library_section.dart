import 'package:flutter/material.dart';
import 'package:lingafriq/services/learning/pattern_library_store.dart';
import 'package:lingafriq/utils/polie_design_tokens.dart';

/// Pattern Library cards unlocked by solved Grammar Detective cases
/// (F-065 AC2). Hidden while nothing is unlocked; shows only stored patterns.
class PatternLibrarySection extends StatefulWidget {
  const PatternLibrarySection({super.key});

  static const Key sectionKey = ValueKey<String>('pattern-library-section');

  @override
  State<PatternLibrarySection> createState() => _PatternLibrarySectionState();
}

class _PatternLibrarySectionState extends State<PatternLibrarySection> {
  List<UnlockedGrammarPattern> _patterns = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final patterns = await PatternLibraryStore.load();
    if (!mounted) return;
    setState(() => _patterns = patterns.reversed.toList());
  }

  @override
  Widget build(BuildContext context) {
    if (_patterns.isEmpty) return const SizedBox.shrink();
    return Padding(
      key: PatternLibrarySection.sectionKey,
      padding: EdgeInsets.symmetric(horizontal: PolieSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Pattern Library',
            style: PolieTypography.h3(context).copyWith(
              color: PolieColors.textPrimary,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: PolieSpacing.sm),
          Wrap(
            spacing: PolieSpacing.sm,
            runSpacing: PolieSpacing.sm,
            children: [
              for (final p in _patterns)
                Chip(
                  avatar: const Icon(Icons.lock_open_rounded, size: 16),
                  label: Text(p.pattern),
                ),
            ],
          ),
          SizedBox(height: PolieSpacing.sm),
        ],
      ),
    );
  }
}
