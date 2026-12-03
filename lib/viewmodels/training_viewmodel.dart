import 'package:flutter/material.dart';
import '../models/workout.dart';

class TrainingViewModel extends ChangeNotifier {
  List<Workout> _workouts = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Workout> get workouts => List.unmodifiable(_workouts);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadWorkouts() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await Future.delayed(const Duration(seconds: 1));

      _workouts = [
        Workout(
          id: '1',
          name: 'Push Day',
          type: WorkoutType.strength,
          date: DateTime.now(),
          durationMinutes: 75,
        ),
        Workout(
          id: '2',
          name: 'Incline Treadmill',
          type: WorkoutType.cardio,
          date: DateTime.now(),
          durationMinutes: 40,
          caloriesBurned: 300,
          isFromGarmin: true,
        ),
        Workout(
          id: '3',
          name: 'Outdoor Run',
          type: WorkoutType.running,
          date: DateTime.now().subtract(
            const Duration(days: 1),
          ),
          durationMinutes: 45,
          caloriesBurned: 450,
          isFromGarmin: true,
        ),
      ];
    } catch (e) {
      _errorMessage = 'Unable to load workouts.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  List<Workout> get weeklyWorkouts {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final startOfWeek = today.subtract(
      Duration(days: now.weekday - 1),
    );
    
    final endOfWeek = DateTime(
      startOfWeek.year,
      startOfWeek.month,
      startOfWeek.day + 7,
    );
    return _workouts.where((workout) {
      return !workout.date.isBefore(startOfWeek) &&
        workout.date.isBefore(endOfWeek);
    }).toList();
  }

  List<int> get dailyTrainingMinutes {
    final minutes = List<int>.filled(7, 0);
    for (final workout in weeklyWorkouts) {
      final dayIndex = workout.date.weekday - 1;
      minutes[dayIndex] += workout.durationMinutes;
    }
    return minutes;
  }

  int get weeklyWorkoutCount => weeklyWorkouts.length;
  int get weeklyTrainingMinutes {
    return weeklyWorkouts.fold(
      0,
      (total, workout) => total + workout.durationMinutes,
    );
  }

  void addWorkout(Workout workout) {
     _workouts.insert(0, workout);
     notifyListeners();
  }

  void deleteWorkout(String id) {
    _workouts.removeWhere(
      (workout) => workout.id == id && !workout.isFromGarmin,
      );
      notifyListeners();
  }
}
