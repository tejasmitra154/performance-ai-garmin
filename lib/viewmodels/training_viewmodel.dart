import '../services/storage_service.dart';

import 'dart:async';

import 'package:flutter/material.dart';

import '../models/workout.dart';
import '../repositories/garmin_repository.dart';
import '../services/refresh_service.dart';

class TrainingViewModel extends ChangeNotifier {
  TrainingViewModel({StorageService? storage}) : _storage = storage {
    _manualWorkouts.addAll(
      storage?.readList('workouts').map(Workout.fromJson) ?? [],
    );
  }
  final StorageService? _storage;
  void _save() => _storage?.write(
    'workouts',
    _manualWorkouts.map((w) => w.toJson()).toList(),
  );
  // Workout data
  List<Workout> _garminWorkouts = [];
  final List<Workout> _manualWorkouts = [];

  // Garmin repository
  GarminRepository? _repository;

  // UI state
  bool _isLoading = false;
  String? _errorMessage;

  // Request tracking
  int _requestId = 0;

  // Automatic refresh
  final RefreshService _refreshService = RefreshService();
  StreamSubscription<int>? _refreshSubscription;

  // Getters
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isConnected => _repository != null;

  // Combine Garmin and manual workouts
  List<Workout> get workouts {
    final combined = [..._garminWorkouts, ..._manualWorkouts];

    combined.sort((a, b) => b.date.compareTo(a.date));

    return List.unmodifiable(combined);
  }

  // Update Garmin repository
  void setRepository(GarminRepository? repository) {
    if (identical(_repository, repository)) {
      return;
    }

    _stopAutoRefresh();

    _repository = repository;
    _requestId++;

    _garminWorkouts = [];
    _errorMessage = null;
    _isLoading = false;

    if (repository != null) {
      loadWorkouts();
      _startAutoRefresh();
    } else {
      notifyListeners();
    }
  }

  // Start automatic refresh stream
  void _startAutoRefresh() {
    _stopAutoRefresh();

    _refreshSubscription = _refreshService.refreshStream().listen((_) {
      if (WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
        loadWorkouts();
      }
    });
  }

  // Stop automatic refresh stream
  void _stopAutoRefresh() {
    _refreshSubscription?.cancel();
    _refreshSubscription = null;
  }

  // Retrieve workouts from Garmin
  Future<void> loadWorkouts() async {
    final repository = _repository;

    if (repository == null || _isLoading) {
      return;
    }

    final requestId = ++_requestId;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final importedWorkouts = await repository.getWorkouts();

      if (requestId != _requestId) {
        return;
      }

      // Remove duplicate Garmin workouts
      final uniqueWorkouts = <String, Workout>{
        for (final workout in importedWorkouts) workout.id: workout,
      };

      _garminWorkouts = uniqueWorkouts.values.toList();
    } catch (e) {
      if (requestId == _requestId) {
        _errorMessage = 'Unable to load Garmin workouts.';
      }
    } finally {
      if (requestId == _requestId) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  // Get workouts from the current calendar week
  List<Workout> get weeklyWorkouts {
    final now = DateTime.now();

    final startOfWeek = DateTime(
      now.year,
      now.month,
      now.day - (now.weekday - 1),
    );

    final endOfWeek = DateTime(
      startOfWeek.year,
      startOfWeek.month,
      startOfWeek.day + 7,
    );

    return workouts.where((workout) {
      return !workout.date.isBefore(startOfWeek) &&
          workout.date.isBefore(endOfWeek);
    }).toList();
  }

  // Total number of workouts this week
  int get weeklyWorkoutCount => weeklyWorkouts.length;

  // Total training minutes this week
  int get weeklyTrainingMinutes {
    return weeklyWorkouts.fold(
      0,
      (total, workout) => total + workout.durationMinutes,
    );
  }

  // Training minutes for each day of the week
  List<int> get dailyTrainingMinutes {
    final minutes = List<int>.filled(7, 0);

    for (final workout in weeklyWorkouts) {
      final dayIndex = workout.date.weekday - 1;

      minutes[dayIndex] += workout.durationMinutes;
    }

    return minutes;
  }

  // Add a manually logged workout
  void addWorkout(Workout workout) {
    if (workout.isFromGarmin) return;

    _manualWorkouts.insert(0, workout);
    _save();
    notifyListeners();
  }

  // Delete a manually logged workout
  void deleteWorkout(String id) {
    _manualWorkouts.removeWhere((workout) => workout.id == id);
    _save();

    notifyListeners();
  }

  // Clean up stream and pending requests
  @override
  void dispose() {
    _stopAutoRefresh();
    _requestId++;
    super.dispose();
  }
}
