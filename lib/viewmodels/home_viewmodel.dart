import 'dart:async';
import 'package:flutter/material.dart';
import '../models/fitness_metrics.dart';
import '../repositories/garmin_repository.dart';
import '../services/refresh_service.dart';

class HomeViewModel extends ChangeNotifier {
  // Fitness data
  FitnessMetrics? _metrics;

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
  FitnessMetrics? get metrics => _metrics;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isConnected => _repository != null;

  // Update Garmin repository
  void setRepository(GarminRepository? repository) {
    if (identical(_repository, repository)) {
      return;
    }

    _stopAutoRefresh();

    _repository = repository;
    _requestId++;

    _metrics = null;
    _errorMessage = null;
    _isLoading = false;

    notifyListeners();

    if (repository != null) {
      loadFitnessMetrics();
      _startAutoRefresh();
    }
  }

  // Start automatic refresh stream
  void _startAutoRefresh() {
    _stopAutoRefresh();

    _refreshSubscription = _refreshService
        .refreshStream()
        .listen((_) {
      if (WidgetsBinding.instance.lifecycleState ==
          AppLifecycleState.resumed) {

        loadFitnessMetrics();
      }
    });
  }

  // Stop automatic refresh stream
  void _stopAutoRefresh() {
    _refreshSubscription?.cancel();
    _refreshSubscription = null;
  }

  // Retrieve fitness metrics from Garmin
  Future<void> loadFitnessMetrics() async {
    final repository = _repository;

    if (repository == null || _isLoading) {
      return;
    }

    final requestId = ++_requestId;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final metrics = await repository.getDailyMetrics(
        DateTime.now(),
      );

      if (requestId == _requestId) {
        _metrics = metrics;
      }
    } catch (e) {
      if (requestId == _requestId) {
        _errorMessage = 'Unable to load Garmin fitness data.';
      }
    } finally {
      if (requestId == _requestId) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  // Clean up stream and pending requests
  @override
  void dispose() {
    _stopAutoRefresh();
    _requestId++;
    super.dispose();
  }
}