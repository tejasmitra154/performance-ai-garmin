import '../services/storage_service.dart';

import 'package:flutter/material.dart';

import '../models/meal.dart';

class NutritionViewModel extends ChangeNotifier {
  List<Meal> _meals = [];

  List<Meal> get meals => List.unmodifiable(_meals);

  DateTime _selectedDate = DateTime.now();

  DateTime get selectedDate => _selectedDate;

  final bool _isLoading = false;
  final String? _errorMessage = null;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<Meal> get dailyMeals {
    return _meals.where((meal) {
      return DateUtils.isSameDay(meal.date, _selectedDate);
    }).toList();
  }

  int get dailyCalories =>
      dailyMeals.fold(0, (total, meal) => total + meal.calories);

  double get dailyProtein =>
      dailyMeals.fold(0.0, (total, meal) => total + meal.protein);

  double get dailyCarbs =>
      dailyMeals.fold(0.0, (total, meal) => total + meal.carbs);

  double get dailyFat =>
      dailyMeals.fold(0.0, (total, meal) => total + meal.fat);

  NutritionViewModel({StorageService? storage}) : _storage = storage {
    _meals = storage?.readList('meals').map(Meal.fromJson).toList() ?? [];
  }
  final StorageService? _storage;
  void _save() =>
      _storage?.write('meals', _meals.map((m) => m.toJson()).toList());
  Future<void> loadMeals() async {
    notifyListeners();
  }

  void previousDay() {
    _selectedDate = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day - 1,
    );
    notifyListeners();
  }

  void nextDay() {
    if (DateUtils.isSameDay(_selectedDate, DateTime.now())) {
      return;
    }
    _selectedDate = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day + 1,
    );
    notifyListeners();
  }

  bool get isToday {
    return DateUtils.isSameDay(_selectedDate, DateTime.now());
  }

  void addMeal(Meal meal) {
    _meals.add(meal);
    _save();
    notifyListeners();
  }

  void deleteMeal(String id) {
    _meals.removeWhere((meal) => meal.id == id);
    _save();
    notifyListeners();
  }

  void updateMeal(Meal updatedMeal) {
    final index = _meals.indexWhere((meal) => meal.id == updatedMeal.id);

    if (index == -1) {
      return;
    }
    _meals[index] = updatedMeal;
    _save();

    notifyListeners();
  }
}
