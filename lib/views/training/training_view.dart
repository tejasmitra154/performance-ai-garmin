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

    return SafeArea(
      child: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: viewModel.loadWorkouts,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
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

            // Garmin connection status
            if (!viewModel.isConnected) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.watch_outlined,
                      color: AppColors.textSecondary,
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Connect Garmin in Profile to import your activities.',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Loading indicator
            if (viewModel.isLoading) ...[
              const LinearProgressIndicator(
                color: AppColors.primary,
              ),
              const SizedBox(height: 16),
            ],

            // Garmin error state
            if (viewModel.errorMessage != null) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: AppColors.error,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            viewModel.errorMessage!,
                            style: const TextStyle(
                              color: AppColors.error,
                            ),
                          ),
                        ),
                      ],
                    ),
                    TextButton(
                      onPressed: viewModel.loadWorkouts,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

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
                const Expanded(
                  child: Text(
                    'Recent Workouts',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () async {
                    final newWorkout =
                        await showModalBottomSheet<Workout>(
                      context: context,
                      isScrollControlled: true,
                      builder: (context) => const WorkoutForm(),
                    );

                    if (!context.mounted) return;

                    if (newWorkout != null) {
                      viewModel.addWorkout(newWorkout);
                    }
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
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Column(
                  children: [
                    const Icon(
                      Icons.fitness_center,
                      size: 48,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      viewModel.isLoading
                          ? 'Loading workouts...'
                          : viewModel.errorMessage != null
                              ? 'Workout history unavailable'
                              : 'No workouts logged yet',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      viewModel.isLoading
                          ? 'Retrieving your Garmin activities.'
                          : viewModel.errorMessage != null
                              ? 'Retry the Garmin request or log a workout manually.'
                              : viewModel.isConnected
                                  ? 'Log a workout or sync an activity from Garmin.'
                                  : 'Tap the + button to log your first workout.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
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
      ),
    );
  }
}