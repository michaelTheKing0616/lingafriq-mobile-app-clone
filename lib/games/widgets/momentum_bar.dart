import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';

/// Momentum bar - shows learning momentum
class MomentumBar extends StatelessWidget {
  final double momentum; // 0.0 to 1.0
  final int streak;

  const MomentumBar({
    super.key,
    required this.momentum,
    required this.streak,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(2.w),
      decoration: BoxDecoration(
        color: ModernGriotColors.primaryContainer,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ModernGriotColors.brandOrange),
      ),
      child: Row(
        children: [
          Icon(Icons.trending_up, color: ModernGriotColors.primary, size: 20.sp),
          SizedBox(width: 2.w),
          Expanded(
            child: Stack(
              children: [
                Container(
                  height: 6,
                  decoration: BoxDecoration(
                    color: ModernGriotColors.primaryContainer,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                FractionallySizedBox(
                  widthFactor: momentum.clamp(0.0, 1.0),
                  child: Container(
                    height: 6,
                    decoration: BoxDecoration(
                      color: ModernGriotColors.primary,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  )
                      .animate(onPlay: (controller) => controller.repeat())
                      .shimmer(
                        duration: 1500.ms,
                        color: Theme.of(context).colorScheme.onPrimary.withValues(alpha: 0.5),
                      ),
                ),
              ],
            ),
          ),
          SizedBox(width: 2.w),
          Text(
            '${(momentum * 100).toInt()}%',
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.bold,
              color: ModernGriotColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

