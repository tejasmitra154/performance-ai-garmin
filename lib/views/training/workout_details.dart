import 'package:flutter/material.dart';
import '../../models/workout.dart';
import '../../theme/app_colors.dart';

class WorkoutDetails extends StatelessWidget {
  final Workout workout;

  const WorkoutDetails({
    super.key,
    required this.workout,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              workout.name,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              workout.type.name,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 16,
              ),
            ),

            const SizedBox(height: 24),

            _detailRow(
              'Duration',
              '${workout.durationMinutes} minutes',
            ),
            _detailRow(
              'Calories Burned',
              workout.caloriesBurned?.toString() ?? 'Not recorded',
            ),
            _detailRow(
              'Date',
              MaterialLocalizations.of(context)
                  .formatMediumDate(workout.date),
            ),
            _detailRow(
              'Source',
              workout.isFromGarmin ? 'Garmin' : 'Manual',
            ),

            const Divider(),
            const SizedBox(height: 16),

            const Text(
              'Workout Notes',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            Text(
              workout.notes ?? 'No notes recorded.',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}