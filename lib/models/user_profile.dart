enum FitnessGoal { cutting, maintenance, gaining }

class UserProfile {
  final String name;
  final FitnessGoal goal;
  final int calorieTarget;
  final double proteinTarget;
  final double carbTarget;
  final double fatTarget;

  const UserProfile({
    required this.name,
    required this.goal,
    required this.calorieTarget,
    required this.proteinTarget,
    required this.carbTarget,
    required this.fatTarget,
  });

  UserProfile copyWith({
    String? name,
    FitnessGoal? goal,
    int? calorieTarget,
    double? proteinTarget,
    double? carbTarget,
    double? fatTarget,
  }) {
    return UserProfile(
      name: name ?? this.name,
      goal: goal ?? this.goal,
      calorieTarget: calorieTarget ?? this.calorieTarget,
      proteinTarget: proteinTarget ?? this.proteinTarget,
      carbTarget: carbTarget ?? this.carbTarget,
      fatTarget: fatTarget ?? this.fatTarget,
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'goal': goal.name,
    'calorieTarget': calorieTarget,
    'proteinTarget': proteinTarget,
    'carbTarget': carbTarget,
    'fatTarget': fatTarget,
  };
  factory UserProfile.fromJson(Map<String, dynamic> j) => UserProfile(
    name: j['name'] as String,
    goal: FitnessGoal.values.byName(j['goal'] as String),
    calorieTarget: j['calorieTarget'] as int,
    proteinTarget: (j['proteinTarget'] as num).toDouble(),
    carbTarget: (j['carbTarget'] as num).toDouble(),
    fatTarget: (j['fatTarget'] as num).toDouble(),
  );
}
