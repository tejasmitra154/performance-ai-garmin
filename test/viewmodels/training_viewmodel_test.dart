import 'package:flutter_test/flutter_test.dart';
import 'package:performance_ai/models/workout.dart';
import 'package:performance_ai/viewmodels/training_viewmodel.dart';

void main() {
  test('Adding a workout updates weekly statistics', () {
    final viewModel = TrainingViewModel();

    final workout = Workout(
      id: 'test-1',
      name: 'Push Day',
      type: WorkoutType.strength,
      date: DateTime.now(),
      durationMinutes: 60,
    );

    viewModel.addWorkout(workout);

    expect(viewModel.workouts.length, 1);
    expect(viewModel.weeklyWorkoutCount, 1);
    expect(viewModel.weeklyTrainingMinutes, 60);

    viewModel.dispose();
  });
  test('Deleting a workout updates weekly statistics', () {
    final viewModel = TrainingViewModel();
    final workout = Workout(
      id: 'test-1',
      name: 'Push Day',
      type: WorkoutType.strength,
      date: DateTime.now(),
      durationMinutes: 60,
    );
    viewModel.addWorkout(workout);
    viewModel.deleteWorkout(workout.id);
    expect(viewModel.workouts.isEmpty, true);
    expect(viewModel.weeklyWorkoutCount, 0);
    expect(viewModel.weeklyTrainingMinutes, 0);
    viewModel.dispose();
  });
}