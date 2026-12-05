import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class CalorieRing extends StatelessWidget {
  final int calories;
  final int target;

  const CalorieRing({
    super.key,
    required this.calories,
    required this.target,
  });

  @override
  Widget build(BuildContext context) {
    final progress = target > 0
        ? (calories / target).clamp(0.0, 1.0).toDouble()
        : 0.0;

    final remaining = target - calories;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(
        begin: 0,
        end: progress,
      ),
      duration: const Duration(milliseconds: 1000),
      curve: Curves.easeOutCubic,
      builder: (context, animatedProgress, child) {
        return SizedBox(
          width: 200,
          height: 200,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox.expand(
                child: CircularProgressIndicator(
                  value: animatedProgress,
                  strokeWidth: 10,
                  backgroundColor: AppColors.background,
                  color: AppColors.primary,
                  strokeCap: StrokeCap.round,
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$calories',
                    style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '/ $target kcal',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    remaining >= 0
                        ? '$remaining remaining'
                        : '${remaining.abs()} above target',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}