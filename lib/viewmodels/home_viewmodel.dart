
import 'package:flutter/material.dart';
import '../models/fitness_metrics.dart';

class HomeViewModel extends ChangeNotifier {
  FitnessMetrics? _metrics;

  bool _isLoading = false;
  String? _errorMessage;

  FitnessMetrics? get metrics => _metrics;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadFitnessMetrics() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Temporary sample data.
      // Later, this will come from the Garmin API.
      await Future.delayed(const Duration(seconds: 1));

      _metrics = const FitnessMetrics(
        steps: 12450,
        caloriesBurned: 1840,
        sleepHours: 7.7,
        restingHeartRate: 54,
        hrv: 68,
        recoveryScore: 82,
      );
    } catch (e) {
      _errorMessage = 'Unable to load fitness data.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
