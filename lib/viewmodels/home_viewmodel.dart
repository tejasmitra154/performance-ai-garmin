import 'package:flutter/material.dart';
import '../models/fitness_metrics.dart';
import '../repositories/garmin_repository.dart';

class HomeViewModel extends ChangeNotifier {
  FitnessMetrics? _metrics;
  bool _isLoading = false;
  String? _errorMessage;

  GarminRepository? _repository;

  FitnessMetrics? get metrics => _metrics;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isConnected => _repository != null;

  int _requestId = 0;

  void setRepository(GarminRepository? repository) {
    if (identical(_repository, repository)) return;

    _repository = repository;
    _requestId++;

    _metrics = null;
    _errorMessage = null;
    _isLoading = false;

    notifyListeners();

    if (repository != null) {
      loadFitnessMetrics();
    }
  }

  Future<void> loadFitnessMetrics() async {
    final repository = _repository;

    if (repository == null || _isLoading) return;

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

  @override
  void dispose() {
    _requestId++;
    super.dispose();
  }
}
