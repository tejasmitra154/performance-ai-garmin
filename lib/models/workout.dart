enum WorkoutType { strength, running, cardio, other }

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

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'type': type.name,
    'date': date.toIso8601String(),
    'durationMinutes': durationMinutes,
    'caloriesBurned': caloriesBurned,
    'notes': notes,
    'isFromGarmin': isFromGarmin,
  };
  factory Workout.fromJson(Map<String, dynamic> j) => Workout(
    id: j['id'] as String,
    name: j['name'] as String,
    type: WorkoutType.values.byName(j['type'] as String),
    date: DateTime.parse(j['date'] as String),
    durationMinutes: j['durationMinutes'] as int,
    caloriesBurned: j['caloriesBurned'] as int?,
    notes: j['notes'] as String?,
    isFromGarmin: j['isFromGarmin'] as bool,
  );
}
