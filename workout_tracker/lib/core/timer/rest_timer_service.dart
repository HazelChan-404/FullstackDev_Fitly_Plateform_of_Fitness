import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workout_tracker/models/user_preferences.dart';
import 'package:workout_tracker/providers/auth_providers.dart';

/// Rest timer configuration
class RestTimerConfig {
  /// Default rest duration in seconds
  final int defaultDuration;

  /// Last used rest duration in seconds
  final int lastDuration;

  /// Whether to play sound notifications
  final bool playSounds;

  /// Whether to vibrate on timer events
  final bool vibrate;

  /// Sound volume (0.0 to 1.0)
  final double volume;

  /// Rest time between exercise types (seconds)
  final Map<String, int> exerciseRestTimes;

  const RestTimerConfig({
    this.defaultDuration = 60,
    this.lastDuration = 60,
    this.playSounds = true,
    this.vibrate = true,
    this.volume = 0.8,
    this.exerciseRestTimes = const {},
  });

  RestTimerConfig copyWith({
    int? defaultDuration,
    int? lastDuration,
    bool? playSounds,
    bool? vibrate,
    double? volume,
    Map<String, int>? exerciseRestTimes,
  }) {
    return RestTimerConfig(
      defaultDuration: defaultDuration ?? this.defaultDuration,
      lastDuration: lastDuration ?? this.lastDuration,
      playSounds: playSounds ?? this.playSounds,
      vibrate: vibrate ?? this.vibrate,
      volume: volume ?? this.volume,
      exerciseRestTimes: exerciseRestTimes ?? this.exerciseRestTimes,
    );
  }

  factory RestTimerConfig.fromUserPreferences(UserPreferences? preferences) {
    if (preferences == null) {
      return const RestTimerConfig();
    }

    return RestTimerConfig(
      defaultDuration: preferences.defaultRestTime,
      playSounds: preferences.playTimerSounds,
    );
  }
}

/// Rest timer state
enum RestTimerState {
  idle,
  running,
  paused,
  completed,
  skipped,
}

/// Rest timer event
class RestTimerEvent {
  final RestTimerState state;
  final Duration remaining;
  final Duration total;
  final DateTime? timestamp;
  final String? message;

  const RestTimerEvent({
    required this.state,
    required this.remaining,
    required this.total,
    this.timestamp,
    this.message,
  });

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RestTimerEvent &&
        other.state == state &&
        other.remaining == remaining &&
        other.total == total &&
        other.timestamp == timestamp &&
        other.message == message;
  }

  @override
  int get hashCode {
    return state.hashCode ^
        remaining.hashCode ^
        total.hashCode ^
        timestamp.hashCode ^
        message.hashCode;
  }
}

/// Rest timer service
class RestTimerService {
  RestTimerService._();

  static final RestTimerService _instance = RestTimerService._();
  static RestTimerService get instance => _instance;

  final _configController = StreamController<RestTimerConfig>.broadcast();
  final _eventController = StreamController<RestTimerEvent>.broadcast();

  RestTimerConfig _config = const RestTimerConfig();
  RestTimerState _state = RestTimerState.idle;
  Timer? _timer;
  Duration _remaining = Duration.zero;
  Duration _total = Duration.zero;
  DateTime? _startTime;
  String? _currentExerciseId;

  /// Stream of configuration changes
  Stream<RestTimerConfig> get configStream => _configController.stream;

  /// Stream of timer events
  Stream<RestTimerEvent> get eventStream => _eventController.stream;

  /// Current configuration
  RestTimerConfig get config => _config;

  /// Current state
  RestTimerState get state => _state;

  /// Remaining time
  Duration get remaining => _remaining;

  /// Total duration
  Duration get total => _total;

  /// Whether timer is running
  bool get isRunning => _state == RestTimerState.running;

  /// Whether timer is paused
  bool get isPaused => _state == RestTimerState.paused;

  /// Whether timer is active (running or paused)
  bool get isActive => isRunning || isPaused;

  /// Progress percentage (0.0 to 1.0)
  double get progress => _total.inSeconds > 0
      ? 1.0 - (_remaining.inSeconds / _total.inSeconds)
      : 0.0;

  /// Initialize the service
  Future<void> initialize() async {
    try {
      // Load system sounds
      await _loadSystemSounds();

      debugPrint('🕐 RestTimerService initialized');
    } catch (e) {
      debugPrint('❌ Failed to initialize RestTimerService: $e');
    }
  }

  /// Update configuration
  void updateConfig(RestTimerConfig config) {
    _config = config;
    _configController.add(config);
    debugPrint('🕐 Rest timer config updated: ${config.defaultDuration}s, sounds: ${config.playSounds}');
  }

  /// Start rest timer
  void startRestTimer({
    required Duration duration,
    String? exerciseId,
    VoidCallback? onComplete,
    VoidCallback? onTick,
  }) {
    if (duration.inSeconds <= 0) {
      debugPrint('🕐 Rest timer duration must be > 0');
      return;
    }

    _stopTimer();

    _currentExerciseId = exerciseId;
    _remaining = duration;
    _total = duration;
    _startTime = DateTime.now();
    _setState(RestTimerState.running);

    _emitEvent(message: 'Rest timer started: ${duration.inSeconds}s');

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remaining.inSeconds > 0) {
        _remaining = Duration(seconds: _remaining.inSeconds - 1);

        // Emit tick event
        _emitEvent();
        onTick?.call();

        // Notifications at specific intervals
        _handleIntervalNotifications();
      } else {
        _completeTimer(onComplete);
      }
    });

    // Play start sound
    _playSound('rest_start');
    _vibrate();
  }

  /// Pause rest timer
  void pauseTimer() {
    if (!isRunning) return;

    _timer?.cancel();
    _setState(RestTimerState.paused);
    _emitEvent(message: 'Rest timer paused');

    _playSound('rest_pause');
  }

  /// Resume rest timer
  void resumeTimer() {
    if (!isPaused) return;

    _setState(RestTimerState.running);
    _emitEvent(message: 'Rest timer resumed');

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remaining.inSeconds > 0) {
        _remaining = Duration(seconds: _remaining.inSeconds - 1);
        _emitEvent();
        _handleIntervalNotifications();
      } else {
        _completeTimer();
      }
    });

    _playSound('rest_resume');
  }

  /// Skip rest timer
  void skipTimer() {
    _completeTimer(null, skipped: true);
  }

  /// Stop rest timer
  void stopTimer() {
    _stopTimer();
    _setState(RestTimerState.idle);
    _remaining = Duration.zero;
    _total = Duration.zero;
    _currentExerciseId = null;
    _emitEvent(message: 'Rest timer stopped');
  }

  /// Get recommended rest time for exercise
  Duration getRecommendedRestTime({
    required String exerciseId,
    required String exerciseCategory,
    required String exerciseType,
  }) {
    // Check exercise-specific rest time
    if (_config.exerciseRestTimes.containsKey(exerciseId)) {
      return Duration(seconds: _config.exerciseRestTimes[exerciseId]!);
    }

    // Category-based rest times
    switch (exerciseCategory.toLowerCase()) {
      case 'strength':
      case 'weightlifting':
        return Duration(seconds: _config.defaultDuration);
      case 'cardio':
        return Duration(seconds: _config.defaultDuration ~/ 2);
      case 'hiit':
        return Duration(seconds: _config.defaultDuration ~/ 3);
      case 'flexibility':
      case 'stretching':
        return Duration(seconds: _config.defaultDuration ~/ 4);
      default:
        return Duration(seconds: _config.defaultDuration);
    }
  }

  /// Set rest time for specific exercise
  void setExerciseRestTime(String exerciseId, int seconds) {
    final updatedTimes = Map<String, int>.from(_config.exerciseRestTimes);
    updatedTimes[exerciseId] = seconds;

    _config = _config.copyWith(exerciseRestTimes: updatedTimes);
    _configController.add(_config);

    debugPrint('🕐 Set rest time for exercise $exerciseId: ${seconds}s');
  }

  /// Dispose the service
  void dispose() {
    _stopTimer();
    _configController.close();
    _eventController.close();
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  void _setState(RestTimerState state) {
    _state = state;
  }

  void _emitEvent({String? message}) {
    final event = RestTimerEvent(
      state: _state,
      remaining: _remaining,
      total: _total,
      timestamp: DateTime.now(),
      message: message,
    );

    _eventController.add(event);
  }

  void _completeTimer([VoidCallback? onComplete]) {
    _stopTimer();
    _setState(RestTimerState.completed);
    _emitEvent(message: 'Rest timer completed');

    // Play completion sound
    _playSound('rest_complete');
    _vibrate(pattern: [0, 100, 50, 100]);

    onComplete?.call();

    // Reset after a delay
    Timer(const Duration(seconds: 2), () {
      if (_state == RestTimerState.completed) {
        _setState(RestTimerState.idle);
        _remaining = Duration.zero;
        _total = Duration.zero;
        _currentExerciseId = null;
        _emitEvent();
      }
    });
  }

  void _handleIntervalNotifications() {
    final secondsLeft = _remaining.inSeconds;
    final totalSeconds = _total.inSeconds;

    // Notify at halfway point
    if (secondsLeft == totalSeconds ~/ 2) {
      _playSound('rest_halfway');
      _vibrate();
    }

    // Notify at 10 seconds remaining
    if (secondsLeft == 10) {
      _playSound('rest_warning');
      _vibrate(pattern: [0, 50]);
    }

    // Final countdown
    if (secondsLeft <= 3 && secondsLeft > 0) {
      _playSound('rest_countdown');
      _vibrate();
    }
  }

  Future<void> _loadSystemSounds() async {
    // In a real implementation, you would load actual sound files
    // For now, we'll use system sounds
    try {
      if (Platform.isAndroid) {
        SystemSound.play(SystemSoundType.click);
      }
    } catch (e) {
      debugPrint('⚠️ Could not load system sounds: $e');
    }
  }

  void _playSound(String type) {
    if (!_config.playSounds) return;

    try {
      switch (type) {
        case 'rest_start':
        case 'rest_pause':
        case 'rest_resume':
        case 'rest_complete':
        case 'rest_halfway':
        case 'rest_warning':
        case 'rest_countdown':
          SystemSound.play(SystemSoundType.click);
      }
    } catch (e) {
      debugPrint('⚠️ Could not play sound $type: $e');
    }
  }

  void _vibrate({List<int>? pattern}) {
    if (!_config.vibrate) return;

    try {
      // Vibration would be implemented here
      // For now, just log it
      debugPrint('🕐 Vibrate: ${pattern ?? 'single'}');
    } catch (e) {
      debugPrint('⚠️ Could not vibrate: $e');
    }
  }
}

/// Provider for rest timer service
final restTimerServiceProvider = Provider<RestTimerService>((ref) {
  return RestTimerService.instance;
});

/// Provider for rest timer configuration
final restTimerConfigProvider = StreamProvider<RestTimerConfig>((ref) {
  final service = ref.watch(restTimerServiceProvider);
  return service.configStream;
});

/// Provider for rest timer events
final restTimerEventProvider = StreamProvider<RestTimerEvent>((ref) {
  final service = ref.watch(restTimerServiceProvider);
  return service.eventStream;
});

/// Provider for rest timer state
final restTimerStateProvider = Provider<RestTimerState>((ref) {
  final service = ref.watch(restTimerServiceProvider);
  return service.state;
});

/// Provider for rest timer progress
final restTimerProgressProvider = Provider<double>((ref) {
  final service = ref.watch(restTimerServiceProvider);
  return service.progress;
});