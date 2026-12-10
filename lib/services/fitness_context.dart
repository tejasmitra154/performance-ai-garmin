import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodels/home_viewmodel.dart';
import '../viewmodels/training_viewmodel.dart';
import '../viewmodels/nutrition_viewmodel.dart';
import '../viewmodels/profile_viewmodel.dart';

Map<String, dynamic> buildFitnessContext(BuildContext context) {
  final m = context.read<HomeViewModel>().metrics;
  final training = context.read<TrainingViewModel>();
  final nutrition = context.read<NutritionViewModel>();
  final profile = context.read<ProfileViewModel>().profile.toJson()
    ..remove('name');
  final now = DateTime.now();
  final cutoff = now.subtract(const Duration(days: 14));
  return {
    'asOf': now.toIso8601String(),
    'profile': profile,
    'garminConnected': context.read<HomeViewModel>().isConnected,
    'garminMetricsError': context.read<HomeViewModel>().errorMessage != null,
    'workoutsLoading': training.isLoading,
    'workoutsError': training.errorMessage != null,
    'metrics': m == null
        ? null
        : {
            'steps': m.steps,
            'caloriesBurned': m.caloriesBurned,
            'sleepHours': m.sleepHours,
            'restingHeartRate': m.restingHeartRate,
            'hrv': m.hrv,
            'bodyBattery': m.bodyBattery,
          },
    'workouts': training.workouts
        .where((w) => w.date.isAfter(cutoff))
        .take(100)
        .map(
          (w) => w.toJson()
            ..remove('id')
        )
        .toList(),
    'meals': nutrition.meals
        .where((m) => m.date.isAfter(cutoff))
        .take(200)
        .map(
          (m) => m.toJson()
            ..remove('id')
            ..remove('notes'),
        )
        .toList(),
  };
}
