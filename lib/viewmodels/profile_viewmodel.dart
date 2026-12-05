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

  UserProfile get profile => _profile;

  void updateName(String name) {
    _profile = _profile.copyWith(name: name);
    notifyListeners();
  }

  void updateGoal(FitnessGoal goal) {
    _profile = _profile.copyWith(goal: goal);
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

    notifyListeners();
  }

  void updateProfile(UserProfile updatedProfile) {
    _profile = updatedProfile;
    notifyListeners();
}
}