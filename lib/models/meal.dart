class Meal {
  final String id;
  final String name;
  final DateTime date;
  final int calories;
  final double protein;
  final double carbs;
  final double fat;
  final String? notes;

  const Meal({
    required this.id,
    required this.name,
    required this.date,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    this.notes,
  });
}