import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter/material.dart';

import '../services/garmin_service.dart';
import '../repositories/garmin_repository.dart';

class GarminViewModel extends ChangeNotifier {
  GarminViewModel({FlutterSecureStorage? secure}) : _secure = secure;
  final FlutterSecureStorage? _secure;
  Future<void> restore() async {
    try {
      final key = await _secure?.read(key: 'garmin_key');
      if (key != null && !isConnected && !isConnecting) await connect(key);
    } catch (_) {
      _errorMessage = 'Unable to read saved Garmin credentials.';
      notifyListeners();
    }
  }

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

      await _secure?.write(key: 'garmin_key', value: apiKey.trim());
      _repository = GarminRepository(service);

      return true;
    } catch (e) {
      _errorMessage = 'Unable to connect to Garmin.';
      return false;
    } finally {
      _isConnecting = false;
      notifyListeners();
    }
  }

  Future<void> disconnect() async {
    if (_isConnecting) return;

    _isConnecting = true;
    notifyListeners();
    try {
      await _secure?.delete(key: 'garmin_key');
    } catch (_) {
      _errorMessage = 'Unable to remove saved credentials. Try again.';
      _isConnecting = false;
      notifyListeners();
      return;
    }
    _isConnecting = false;
    _repository = null;
    _errorMessage = null;
    notifyListeners();
  }
}
