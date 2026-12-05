import '../models/fitness_metrics.dart';
import '../services/garmin_service.dart';

class GarminRepository {
  final GarminService _service;

  GarminRepository({
    required GarminService service,
  }) : _service = service;

  Future<FitnessMetrics> getDailyMetrics(DateTime date) async {
    final formattedDate = _formatDate(date);
    
    final results = await Future.wait<dynamic>([
      _service.get(
        '/usersummary-service/usersummary/daily',
        queryParameters: {
          'calendarDate': formattedDate,
        },
      ),
      _safeFetch<double>(() => getSleepHours(date)),
      _safeFetch<double>(() => getHrv(date)),
    ]);
    
    final response = results[0];
    if (response is! Map<String, dynamic>) {
      throw const FormatException(
        'Invalid Garmin daily summary response',
      );
    }
    
    return FitnessMetrics(
      steps: _toInt(response['totalSteps']),
      caloriesBurned: _toInt(response['totalKilocalories']),
      restingHeartRate: _toInt(response['restingHeartRate']),
      bodyBattery: _toInt(
        response['bodyBatteryMostRecentValue'],
      ),
      sleepHours: results[1] as double?,
      hrv: results[2] as double?,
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


  Future<double?> getSleepHours(DateTime date) async {
    final response = await _service.get(
      '/sleep-service/sleep/dailySleep',
      queryParameters: {
        'date': _formatDate(date),
      },
    );
    
     if (response is! Map<String, dynamic>) {
      throw const FormatException(
        'Invalid Garmin sleep response',
      );
    }
    
    final sleepSeconds = _toInt(
      response['sleepTimeSeconds'],
    );
    
    if (sleepSeconds == null || sleepSeconds < 0) {
      return null;
    }
    
    return sleepSeconds / 3600.0;
    
  }


  Future<double?> getHrv(DateTime date) async {
    final formattedDate = _formatDate(date);
    
    final response = await _service.get(
      '/hrv-service/hrv/daily/$formattedDate/$formattedDate',
    );
    
    if (response is! Map<String, dynamic>) {
      throw const FormatException(
        'Invalid Garmin HRV response',
      );
    }
    
    final summaries = response['hrvSummaries'];
    
    if (summaries is! List) {
      return null;
    }
    
    for (final summary in summaries) {
       if (summary is Map<String, dynamic> &&
       summary['calendarDate'] == formattedDate) {
        final hrv = summary['lastNightAvg'];
        
        if (hrv is num && hrv.isFinite && hrv > 0) {
          return hrv.toDouble();
        }
      }
    }
    return null;
  }

  Future<T?> _safeFetch<T>(
    Future<T?> Function() fetch,
    ) async {
      try {
        return await fetch();
      } catch (_) {
        return null;
      }  
    }
}