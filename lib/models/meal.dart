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

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'date': date.toIso8601String(),
    'calories': calories,
    'protein': protein,
    'carbs': carbs,
    'fat': fat,
    'notes': notes,
  };
  factory Meal.fromJson(Map<String, dynamic> j) => Meal(
    id: j['id'] as String,
    name: j['name'] as String,
    date: DateTime.parse(j['date'] as String),
    calories: j['calories'] as int,
    protein: (j['protein'] as num).toDouble(),
    carbs: (j['carbs'] as num).toDouble(),
    fat: (j['fat'] as num).toDouble(),
    notes: j['notes'] as String?,
  );
}
