import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class WeeklyActivityChart extends StatelessWidget {
  final List<int> dailyMinutes;

  const WeeklyActivityChart({
    super.key,
    required this.dailyMinutes,
  });

  @override
  Widget build(BuildContext context) {
    const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    final maxMinutes = dailyMinutes.fold<int>(
      1,
      (max, minutes) => minutes > max ? minutes : max,
    );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Weekly Activity',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Text(
            'Training minutes per day',
            style: TextStyle(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(7, (index) {
              final minutes = dailyMinutes[index];
              final barHeight = (minutes / maxMinutes) * 100;

              return Expanded(
                child: Column(
                  children: [
                    Text(
                      minutes.toString(),
                      style: const TextStyle(fontSize: 12),
                    ),
                    const SizedBox(height: 6),
                    TweenAnimationBuilder<double>(
                      tween: Tween<double>(
                        begin: 0,
                        end: barHeight,
                      ),
                      duration: const Duration(
                        milliseconds: 1000,
                      ),
                      curve: Curves.easeOutCubic,
                      builder: (context, height, child) {
                        return Container(
                          width: 24,
                          height: height < 4 ? 4 : height,
                          decoration: BoxDecoration(
                            color: minutes == 0
                                ? AppColors.textSecondary
                                : AppColors.primary,
                            borderRadius:
                                BorderRadius.circular(6),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 8),
                    Text(
                      days[index],
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}