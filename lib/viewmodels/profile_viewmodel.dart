import '../services/storage_service.dart';

import 'package:flutter/material.dart';

import '../models/user_profile.dart';

class ProfileViewModel extends ChangeNotifier {
  UserProfile _profile = const UserProfile(
    name: 'User',
    goal: FitnessGoal.cutting,
    calorieTarget: 1700,
    proteinTarget: 130,
    carbTarget: 190,
    fatTarget: 46,
  );

  ProfileViewModel({StorageService? storage}) : _storage = storage {
    final saved = storage?.readMap('profile');
    if (saved != null) _profile = UserProfile.fromJson(saved);
  }
  final StorageService? _storage;
  void _save() => _storage?.write('profile', _profile.toJson());
  UserProfile get profile => _profile;

  void updateName(String name) {
    _profile = _profile.copyWith(name: name);
    _save();
    notifyListeners();
  }

  void updateGoal(FitnessGoal goal) {
    _profile = _profile.copyWith(goal: goal);
    _save();
    notifyListeners();
  }

  void updateNutritionTargets({
    required int calories,
    required double protein,
    required double carbs,
    required double fat,
  }) {
    _profile = _profile.copyWith(
      calorieTarget: calories,
      proteinTarget: protein,
      carbTarget: carbs,
      fatTarget: fat,
    );

    _save();
    notifyListeners();
  }

  void updateProfile(UserProfile updatedProfile) {
    _profile = updatedProfile;
    _save();
    notifyListeners();
  }
}
