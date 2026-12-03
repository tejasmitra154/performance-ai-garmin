enum WorkoutType {
  strength,
  running,
  cardio,
  other,
}

class Workout {
  final String id;
  final String name;
  final WorkoutType type;
  final DateTime date;
  final int durationMinutes;
  final int? caloriesBurned;
  final String? notes;
  final bool isFromGarmin;

  const Workout({
    required this.id,
    required this.name,
    required this.type,
    required this.date,
    required this.durationMinutes,
    this.caloriesBurned,
    this.notes,
    this.isFromGarmin = false,
  });
}