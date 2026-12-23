import 'package:flutter/material.dart';
import 'package:lingafriq/providers/ai_chat_provider_groq.dart';
import 'package:lingafriq/utils/pan_african_design_system.dart';
import 'package:lingafriq/utils/utils.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';

class CEFRProgressCard extends StatelessWidget {
  final CEFRInfo cefr;

  const CEFRProgressCard({super.key, required this.cefr});

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final String displayedLevel = storedGroqCefrLevel(cefr.level) ?? '';
    final double? storedScore = cefr.score;

    return Card(
      margin: const EdgeInsets.all(16),
      color: isDark ? Colors.grey[800] : Theme.of(context).colorScheme.surface,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Your Level',
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                    color: context.adaptive,
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [ModernGriotColors.primary, context.panSecondary],
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    displayedLevel,
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onPrimary,
                    ),
                  ),
                ),
              ],
            ),
            if (storedScore != null) ...[
              const SizedBox(height: 16),
              Text(
                'Progress: ${storedScore.toStringAsFixed(1)} / 100',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: context.adaptive54,
                ),
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: storedScore / 100,
                  minHeight: 12,
                  backgroundColor: isDark ? Colors.grey[700] : Colors.grey[200],
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    ModernGriotColors.primary,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildLevelIndicator(
                  context,
                  'A1',
                  displayedLevel == 'A1',
                  0,
                  storedScore,
                ),
                _buildLevelIndicator(
                  context,
                  'A2',
                  displayedLevel == 'A2',
                  20,
                  storedScore,
                ),
                _buildLevelIndicator(
                  context,
                  'B1',
                  displayedLevel == 'B1',
                  40,
                  storedScore,
                ),
                _buildLevelIndicator(
                  context,
                  'B2',
                  displayedLevel == 'B2',
                  55,
                  storedScore,
                ),
                _buildLevelIndicator(
                  context,
                  'C1',
                  displayedLevel == 'C1',
                  70,
                  storedScore,
                ),
                _buildLevelIndicator(
                  context,
                  'C2',
                  displayedLevel == 'C2',
                  85,
                  storedScore,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLevelIndicator(
    BuildContext context,
    String level,
    bool isCurrent,
    double threshold,
    double? storedScore,
  ) {
    // Missing score skips the threshold check instead of treating it as 0.
    final isReached = storedScore != null && storedScore >= threshold;
    final onPrimary = Theme.of(context).colorScheme.onPrimary;
    return Column(
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isCurrent
                ? ModernGriotColors.primary
                : (isReached
                    ? context.panSecondary
                    : Colors.grey.withValues(alpha: 0.3)),
            border: Border.all(
              color: isCurrent
                  ? ModernGriotColors.primary
                  : (isReached ? context.panSecondary : Colors.grey),
              width: 2,
            ),
          ),
          child: isCurrent
              ? Icon(Icons.check, size: 16, color: onPrimary)
              : (isReached
                  ? Icon(Icons.check, size: 16, color: onPrimary)
                  : null),
        ),
        const SizedBox(height: 4),
        Text(
          level,
          style: TextStyle(
            fontSize: 10.sp,
            fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
            color: isCurrent
                ? ModernGriotColors.primary
                : (isReached ? context.panSecondary : Colors.grey),
          ),
        ),
      ],
    );
  }
}
