import 'package:flutter/material.dart';
import '../models/meal.dart';

class NutritionViewModel extends ChangeNotifier {
  List<Meal> _meals = [];

  List<Meal> get meals => List.unmodifiable(_meals);

  DateTime _selectedDate = DateTime.now();

  DateTime get selectedDate => _selectedDate;

  int _calorieTarget = 1700;
  double _proteinTarget = 130;
  double _carbTarget = 190;
  double _fatTarget = 46;

  bool _isLoading = false;
  String? _errorMessage;
  
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  int get calorieTarget => _calorieTarget;
  double get proteinTarget => _proteinTarget;
  double get carbTarget => _carbTarget;
  double get fatTarget => _fatTarget;

  List<Meal> get dailyMeals {
    return _meals.where((meal) {
      return DateUtils.isSameDay(
        meal.date,
        _selectedDate,
      );
    }).toList();
  }

  int get dailyCalories => dailyMeals.fold(
    0,
    (total, meal) => total + meal.calories,
  );
  
  double get dailyProtein => dailyMeals.fold(
    0.0,
    (total, meal) => total + meal.protein,
  );
  
  double get dailyCarbs => dailyMeals.fold(
    0.0,
    (total, meal) => total + meal.carbs,
  );

  double get dailyFat => dailyMeals.fold(
    0.0,
    (total, meal) => total + meal.fat,
  );

  int get remainingCalories => calorieTarget - dailyCalories;

  Future<void> loadMeals() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await Future.delayed(const Duration(seconds: 1));
       _meals = [
        Meal(
          id: '1',
          name: 'Meal 1',
          date: DateTime.now(),
          calories: 350,
          protein: 25,
          carbs: 40,
          fat: 10,
          notes: 'Oats and egg whites',
        ),
        Meal(
          id: '2',
          name: 'Meal 2',
          date: DateTime.now(),
          calories: 500,
          protein: 45,
          carbs: 53,
          fat: 12,
          notes: 'Chicken and potatoes',
        ),
        Meal(
          id: '3',
          name: 'Meal 3',
          date: DateTime.now(),
          calories: 400,
          protein: 25,
          carbs: 37,
          fat: 17,
          notes: 'Salmon and rice',
        ),
      ];
    } catch (e) {
      _errorMessage = 'Unable to load meals.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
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
    return DateUtils.isSameDay(
      _selectedDate,
      DateTime.now(),
    );
  }
  
  void addMeal(Meal meal) {
    _meals.add(meal);
    notifyListeners();
  }
  
  void deleteMeal(String id) {
    _meals.removeWhere((meal) => meal.id == id);
    notifyListeners();
  }

  void updateMeal(Meal updatedMeal) {
    final index = _meals.indexWhere(
      (meal) => meal.id == updatedMeal.id,
    );
    
    if (index == -1) {
      return;
    }
    _meals[index] = updatedMeal;
    
    notifyListeners();
  }
}