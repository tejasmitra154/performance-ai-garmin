import 'package:flutter/material.dart';
import '../models/meal.dart';
import '../theme/app_colors.dart';

class MealCard extends StatelessWidget {
  final Meal meal;

  const MealCard({
    super.key,
    required this.meal,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.restaurant,
                  color: AppColors.primary,
                  size: 26,
                ),
              ),
              const SizedBox(width: 16),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      meal.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (meal.notes != null)
                      Text(
                        meal.notes!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),

              Text(
                '${meal.calories} kcal',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),
          const Divider(),
          const SizedBox(height: 8),

          Wrap(
            spacing: 24,
            runSpacing: 8,
            children: [
              Text(
                'P: ${meal.protein.toStringAsFixed(1)} g',
                style: const TextStyle(
                  color: AppColors.protein,
                ),
              ),
              Text(
                'C: ${meal.carbs.toStringAsFixed(1)} g',
                style: const TextStyle(
                  color: AppColors.carbs,
                ),
              ),
              Text(
                'F: ${meal.fat.toStringAsFixed(1)} g',
                style: const TextStyle(
                  color: AppColors.fat,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}