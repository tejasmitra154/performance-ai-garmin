import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class MacroProgressBar extends StatelessWidget {
  final String title;
  final double current;
  final double target;
  final Color color;

  const MacroProgressBar({
    super.key,
    required this.title,
    required this.current,
    required this.target,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final progress = target > 0
        ? (current / target).clamp(0.0, 1.0).toDouble()
        : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              '${current.toStringAsFixed(1)} / '
              '${target.toStringAsFixed(0)} g',
              style: const TextStyle(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        TweenAnimationBuilder<double>(
          tween: Tween<double>(
            begin: 0,
            end: progress,
          ),
          duration: const Duration(milliseconds: 1000),
          curve: Curves.easeOutCubic,
          builder: (context, animatedProgress, child) {
            return LinearProgressIndicator(
              value: animatedProgress,
              minHeight: 8,
              backgroundColor: AppColors.background,
              color: color,
              borderRadius: BorderRadius.circular(8),
            );
          },
        ),
      ],
    );
  }
}