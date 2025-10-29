/// Utility class for calculating derived metrics from exercise data
class DerivedMetrics {
  // Volume Calculations (weight × reps)
  static double? calculateVolume(double? weight, int? reps) {
    if (weight == null || reps == null || reps == 0 || weight < 0) {
      return null;
    }
    return weight * reps;
  }

  // Speed Calculations (distance / time in hours)
  static double? calculateSpeed(double? distanceKm, int? durationSec) {
    if (distanceKm == null || durationSec == null || durationSec == 0) {
      return null;
    }
    final durationHours = durationSec / 3600.0;
    return distanceKm / durationHours;
  }

  // Pace Calculations (time / distance in minutes per km)
  static double? calculatePace(double? distanceKm, int? durationSec) {
    if (distanceKm == null || durationSec == null || durationSec == 0 || distanceKm == 0) {
      return null;
    }
    final durationMin = durationSec / 60.0;
    final absDistance = distanceKm.abs();
    return durationMin / absDistance;
  }

  // HIIT Calculations
  static int? calculateTotalWorkSec(int? rounds, int? workDurationSec) {
    if (rounds == null || workDurationSec == null) {
      return null;
    }
    return rounds * workDurationSec;
  }

  static int? calculateTotalDurationSec(int? rounds, int? workDurationSec, int? restDurationSec) {
    if (rounds == null || workDurationSec == null || restDurationSec == null) {
      return null;
    }
    return rounds * (workDurationSec + restDurationSec);
  }

  // Stretch Calculations
  static int? calculateTotalStretchTime(int? durationSec) {
    return durationSec;
  }

  // Bodyweight Calculations
  static int? calculateTotalReps(int? reps) {
    return reps;
  }

  // Formatting Functions
  static String formatPace(double? paceMinPerKm) {
    if (paceMinPerKm == null) {
      return 'N/A';
    }
    
    final totalMinutes = paceMinPerKm;
    final minutes = totalMinutes.floor();
    final seconds = ((totalMinutes - minutes) * 60).round();
    
    final minutesStr = minutes.toString();
    final secondsStr = seconds.toString().padLeft(2, '0');
    
    return '$minutesStr:$secondsStr /km';
  }

  static String formatSpeed(double? speedKmh) {
    if (speedKmh == null) {
      return 'N/A';
    }
    
    final roundedSpeed = (speedKmh * 10).roundToDouble() / 10; // Round to 1 decimal place
    return '${roundedSpeed.toStringAsFixed(1)} km/h';
  }

  static String formatVolume(double? volume) {
    if (volume == null) {
      return 'N/A';
    }
    
    return '${volume.toStringAsFixed(1)} kg';
  }

  static String formatDuration(int? durationSec) {
    if (durationSec == null) {
      return 'N/A';
    }
    
    final hours = durationSec ~/ 3600;
    final minutes = (durationSec % 3600) ~/ 60;
    final seconds = durationSec % 60;
    
    if (hours > 0) {
      final minutesStr = minutes.toString().padLeft(2, '0');
      final secondsStr = seconds.toString().padLeft(2, '0');
      return '$hours:$minutesStr:$secondsStr';
    } else {
      final secondsStr = seconds.toString().padLeft(2, '0');
      return '$minutes:$secondsStr';
    }
  }
}
