import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/nutrition_viewmodel.dart';
import '../../widgets/calorie_ring.dart';
import '../../widgets/macro_progress_bar.dart';
import '../../widgets/meal_card.dart';
import '../../theme/app_colors.dart';
import '../../models/meal.dart';
import '../../viewmodels/profile_viewmodel.dart';
import 'meal_form.dart';

class NutritionView extends StatelessWidget {
  const NutritionView({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<NutritionViewModel>();
    final profile = context.watch<ProfileViewModel>().profile;

    if (viewModel.isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (viewModel.errorMessage != null) {
      return Center(
        child: Text(viewModel.errorMessage!),
      );
    }

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Header
          const Text(
            'Nutrition',
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Text(
            'Your daily nutrition overview',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 24),

          // Date navigation
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: viewModel.previousDay,
                icon: const Icon(Icons.chevron_left),
                tooltip: 'Previous day',
              ),
              Expanded(
                child: Text(
                  viewModel.isToday
                      ? 'Today'
                      : MaterialLocalizations.of(context)
                          .formatMediumDate(viewModel.selectedDate),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                onPressed: viewModel.isToday
                    ? null
                    : viewModel.nextDay,
                icon: const Icon(Icons.chevron_right),
                tooltip: 'Next day',
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Daily nutrition summary
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Daily Calories',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 24),

                Center(
                  child: CalorieRing(
                    calories: viewModel.dailyCalories,
                    target: profile.calorieTarget,
                  ),
                ),
                const SizedBox(height: 24),

                MacroProgressBar(
                  title: 'Protein',
                  current: viewModel.dailyProtein,
                  target: profile.proteinTarget,
                  color: AppColors.protein,
                ),
                const SizedBox(height: 16),

                MacroProgressBar(
                  title: 'Carbohydrates',
                  current: viewModel.dailyCarbs,
                  target: profile.carbTarget,
                  color: AppColors.carbs,
                ),
                const SizedBox(height: 16),

                MacroProgressBar(
                  title: 'Fat',
                  current: viewModel.dailyFat,
                  target: profile.fatTarget,
                  color: AppColors.fat,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Meal history heading
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Meals',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                onPressed: () async {
                  final meal = await showModalBottomSheet<Meal>(
                    context: context,
                    isScrollControlled: true,
                    showDragHandle: true,
                    builder: (context) {
                      return MealForm(
                        selectedDate: viewModel.selectedDate,
                      );
                    },
                  );

                  if (meal != null) {
                    viewModel.addMeal(meal);
                  }
                },
                icon: const Icon(
                  Icons.add_circle_outline,
                  color: AppColors.primary,
                  size: 28,
                ),
                tooltip: 'Log Meal',
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Daily meal history
          if (viewModel.dailyMeals.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: Center(
                child: Text(
                  'No meals logged for this day.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            )
          else
            ...viewModel.dailyMeals.map((meal) {
              return Dismissible(
                key: ValueKey(meal.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.only(right: 20),
                  alignment: Alignment.centerRight,
                  decoration: BoxDecoration(
                    color: AppColors.error,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.delete_outline,
                    color: Colors.white,
                  ),
                ),
              onDismissed: (_) {
                viewModel.deleteMeal(meal.id);
              },
              child: GestureDetector(
                onTap: () async {
                  final updatedMeal = await showModalBottomSheet<Meal>(
                    context: context,
                    isScrollControlled: true,
                    showDragHandle: true,
                    builder: (context) {
                      return MealForm(
                        selectedDate: meal.date,
                        existingMeal: meal,
                      );
                    },
                  );
                if (updatedMeal != null) {
                  viewModel.updateMeal(updatedMeal);
                }
              },
              child: MealCard(meal: meal),
            ),
            );
          }),
        ],
      ),
    );
  }
}