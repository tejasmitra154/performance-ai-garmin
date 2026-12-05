import '../models/fitness_metrics.dart';
import '../services/garmin_service.dart';

class GarminRepository {
  final GarminService _service;

  GarminRepository({
    required GarminService service,
  }) : _service = service;

  Future<FitnessMetrics> getDailyMetrics(DateTime date) async {
    final formattedDate = _formatDate(date);

    final response = await _service.get(
      '/usersummary-service/usersummary/daily',
      queryParameters: {
        'calendarDate': formattedDate,
      },
    );

    if (response is! Map<String, dynamic>) {
      throw const FormatException(
        'Invalid Garmin daily summary response',
      );
    }

    return FitnessMetrics(
      steps: _toInt(response['totalSteps']),
      caloriesBurned: _toInt(response['totalKilocalories']),
      restingHeartRate: _toInt(response['restingHeartRate']),
      bodyBattery: _toInt(response['bodyBatteryMostRecentValue']),
    );
  }

  String _formatDate(DateTime date) {
    final year = date.year.toString();
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }

  int? _toInt(dynamic value) {
    if (value is num && value.isFinite) {
      return value.toInt();
    }

    return null;
  }
}