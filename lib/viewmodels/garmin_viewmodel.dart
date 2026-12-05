import 'package:flutter/material.dart';
import '../services/garmin_service.dart';
import '../repositories/garmin_repository.dart';

class GarminViewModel extends ChangeNotifier {
  GarminRepository? _repository;

  bool _isConnecting = false;
  String? _errorMessage;

  GarminRepository? get repository => _repository;
  bool get isConnected => _repository != null;
  bool get isConnecting => _isConnecting;
  String? get errorMessage => _errorMessage;

  Future<bool> connect(String apiKey) async {
    if (_isConnecting) return false;

    _isConnecting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final service = GarminService(apiKey: apiKey);

      await service.authenticate();

      _repository = GarminRepository(service: service);

      return true;
    } catch (e) {
      _errorMessage = 'Unable to connect to Garmin.';
      return false;
    } finally {
      _isConnecting = false;
      notifyListeners();
    }
  }

  void disconnect() {
    if (_isConnecting) return;

    _repository = null;
    _errorMessage = null;
    notifyListeners();
  }
}