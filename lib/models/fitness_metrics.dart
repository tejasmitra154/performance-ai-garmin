
class FitnessMetrics {
  final int steps;
  final int caloriesBurned;
  final double sleepHours;
  final int restingHeartRate;
  final double hrv;
  final int recoveryScore;

  const FitnessMetrics({
    required this.steps,
    required this.caloriesBurned,
    required this.sleepHours,
    required this.restingHeartRate,
    required this.hrv,
    required this.recoveryScore,
  });
}
