import '../models/fitness_metrics.dart';
import '../services/garmin_service.dart';
import '../models/workout.dart';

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

    WorkoutType _parseWorkoutType(String? typeKey) {
      final type = typeKey?.toLowerCase() ?? '';
       if (type.contains('strength') ||
        type.contains('weight_training')) {
          return WorkoutType.strength;
        }
        
        if (type.contains('running')) {
          return WorkoutType.running;
        }
        
        if (type.contains('walking') ||
        type.contains('cycling') ||
        type.contains('cardio') ||
        type.contains('elliptical') ||
        type.contains('swimming') ||
        type.contains('rowing') ||
        type.contains('stair') ||
        type.contains('treadmill') ||
        type.contains('fitness_equipment')) {
          return WorkoutType.cardio;
        }
        return WorkoutType.other;
      }



      Workout? _parseWorkout(Map<String, dynamic> json) {
        final id = json['activityId'];
        final startTime = json['startTimeLocal'];
        final duration = json['duration'];
        
        if (id == null ||
        startTime is! String ||
        duration is! num ||
        !duration.isFinite ||
        duration < 0) {
          return null;
        }
        
        final date = DateTime.tryParse(startTime);
        
        if (date == null) {
          return null;
        }
        
        final activityType = json['activityType'];
        
        final typeKey = activityType is Map
        ? activityType['typeKey']?.toString()
        : null;
        
        return Workout(
          id: 'garmin_$id',
          name: json['activityName']?.toString() ?? 'Garmin Activity',
          type: _parseWorkoutType(typeKey),
          date: date,
          durationMinutes: (duration / 60).round(),
          caloriesBurned: _toInt(json['calories']),
          notes: json['description']?.toString(),
          isFromGarmin: true,
        );
      }



      Future<List<Workout>> getWorkouts() async {
        final now = DateTime.now();
        
        final startDate = DateTime(
          now.year,
          now.month,
          now.day - 29,
        );
        
        final response = await _service.get(
          '/activitylist-service/activities/search/activities',
          queryParameters: {
            'limit': '99',
            'sortOrder': 'desc',
            'excludeChildren': 'true',
            'startDate': _formatDate(startDate),
            'endDate': _formatDate(now),
          },
        );
        
        if (response is! List) {
          throw const FormatException(
            'Invalid Garmin activities response',
          );
        }
        
        final workouts = <Workout>[];
        
        for (final activity in response) {
          if (activity is Map<String, dynamic>) {
            final workout = _parseWorkout(activity);
            
            if (workout != null) {
              workouts.add(workout);
            }
          }
        }
      workouts.sort((a, b) => b.date.compareTo(a.date));
      return workouts;
    }
}