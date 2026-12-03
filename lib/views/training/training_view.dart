import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/training_viewmodel.dart';
import '../../widgets/metric_card.dart';
import '../../widgets/workout_card.dart';
import '../../widgets/weekly_activity.dart';
import '../../theme/app_colors.dart';
import '../../models/workout.dart';
import 'workout_form.dart';

class TrainingView extends StatelessWidget {
  const TrainingView({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<TrainingViewModel>();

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
            'Training',
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Text(
            'Your activity and workout overview',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 24),

          // Weekly training statistics
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: MetricCard(
                  title: 'Weekly Workouts',
                  value: viewModel.weeklyWorkoutCount.toString(),
                  unit: 'workouts',
                  icon: Icons.fitness_center,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: MetricCard(
                  title: 'Training Time',
                  value: viewModel.weeklyTrainingMinutes.toString(),
                  unit: 'minutes',
                  icon: Icons.timer_outlined,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Weekly activity chart
          WeeklyActivityChart(
            dailyMinutes: viewModel.dailyTrainingMinutes,
          ),
          const SizedBox(height: 24),

          // Recent workouts heading
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Recent Workouts',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  onPressed: () async {
                    final newWorkout = await showModalBottomSheet<Workout>(
                      context: context,
                      isScrollControlled: true,
                      builder: (context) => const WorkoutForm(),
                    );

                    if (newWorkout != null) {
                      viewModel.addWorkout(newWorkout);
                    }
                    // Open workout form later.
                  },
                  icon: const Icon(
                    Icons.add_circle_outline,
                    color: AppColors.primary,
                    size: 28,
                  ),
                  tooltip: 'Log Workout',
                ),
              ],
            ),
          const SizedBox(height: 12),

          // Workout history
          if (viewModel.workouts.isEmpty)
            const Center(
              child: Text('No workouts logged yet'),
            )
          else
            ...viewModel.workouts.map((workout) {
              if (workout.isFromGarmin) {
                return WorkoutCard(
                  key: ValueKey(workout.id),
                  workout: workout,
                  );
                }

                return Dismissible(
                  key: ValueKey(workout.id),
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
                    viewModel.deleteWorkout(workout.id);
                  },
                  child: WorkoutCard(workout: workout),
                );
              }),
        ],
      ),
    );
  }
}