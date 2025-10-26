import 'package:freezed_annotation/freezed_annotation.dart';

part 'cloud_backup_model.freezed.dart';

/// Cloud backup status
@freezed
class CloudBackupStatus with _$CloudBackupStatus {
  const factory CloudBackupStatus({
    required bool isEnabled,
    required CloudBackupState state,
    DateTime? lastBackupTime,
    DateTime? nextScheduledBackup,
    String? errorMessage,
    @Default(0) int totalBackups,
    @Default(0) int successfulBackups,
    @Default(0) int failedBackups,
    @Default(0.0) double backupProgress,
    String? currentOperation,
  }) = _CloudBackupStatus;

  factory CloudBackupStatus.fromJson(Map<String, dynamic> json) =>
      _$CloudBackupStatusFromJson(json);

  const CloudBackupStatus._();

  /// Get formatted last backup time
  String get formattedLastBackup {
    if (lastBackupTime == null) return 'Never';
    
    final now = DateTime.now();
    final difference = now.difference(lastBackupTime!);
    
    if (difference.inDays > 0) {
      return '${difference.inDays} day${difference.inDays == 1 ? '' : 's'} ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hour${difference.inHours == 1 ? '' : 's'} ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minute${difference.inMinutes == 1 ? '' : 's'} ago';
    } else {
      return 'Just now';
    }
  }

  /// Get formatted next backup time
  String get formattedNextBackup {
    if (nextScheduledBackup == null) return 'Not scheduled';
    
    final now = DateTime.now();
    final difference = nextScheduledBackup!.difference(now);
    
    if (difference.inDays > 0) {
      return 'In ${difference.inDays} day${difference.inDays == 1 ? '' : 's'}';
    } else if (difference.inHours > 0) {
      return 'In ${difference.inHours} hour${difference.inHours == 1 ? '' : 's'}';
    } else if (difference.inMinutes > 0) {
      return 'In ${difference.inMinutes} minute${difference.inMinutes == 1 ? '' : 's'}';
    } else {
      return 'Starting soon';
    }
  }

  /// Get backup success rate
  double get successRate {
    if (totalBackups == 0) return 0.0;
    return successfulBackups / totalBackups;
  }

  /// Get formatted success rate
  String get formattedSuccessRate {
    return '${(successRate * 100).toStringAsFixed(1)}%';
  }

  /// Check if backup is currently in progress
  bool get isInProgress => state == CloudBackupState.inProgress;

  /// Check if backup has errors
  bool get hasError => state == CloudBackupState.failed || errorMessage != null;

  /// Check if backup is ready
  bool get isReady => state == CloudBackupState.ready;
}

/// Cloud backup states
enum CloudBackupState {
  /// Backup is ready to start
  ready,
  /// Backup is currently in progress
  inProgress,
  /// Backup completed successfully
  completed,
  /// Backup failed
  failed,
  /// Backup is paused
  paused,
  /// Cloud service is unavailable
  unavailable,
}

/// Cloud backup configuration
@freezed
class CloudBackupConfig with _$CloudBackupConfig {
  const factory CloudBackupConfig({
    required bool isEnabled,
    required CloudBackupFrequency frequency,
    @Default(true) bool includeWorkouts,
    @Default(true) bool includeExercises,
    @Default(true) bool includeMeasurements,
    @Default(true) bool includeUserProfile,
    @Default(false) bool includeSensitiveData,
    @Default(true) bool autoBackup,
    String? customBackupPath,
    @Default(30) int retentionDays,
    @Default(true) bool compressBackups,
    @Default(true) bool encryptBackups,
  }) = _CloudBackupConfig;

  factory CloudBackupConfig.fromJson(Map<String, dynamic> json) =>
      _$CloudBackupConfigFromJson(json);

  const CloudBackupConfig._();

  /// Get all enabled backup categories
  List<String> get enabledCategories {
    final categories = <String>[];
    if (includeWorkouts) categories.add('Workouts');
    if (includeExercises) categories.add('Exercises');
    if (includeMeasurements) categories.add('Measurements');
    if (includeUserProfile) categories.add('User Profile');
    return categories;
  }

  /// Check if any data categories are enabled
  bool get hasAnyCategories => 
      includeWorkouts || includeExercises || includeMeasurements || includeUserProfile;

  /// Get estimated backup size (mock calculation)
  int get estimatedSizeBytes {
    int baseSize = 1024 * 1024; // 1MB base
    
    if (includeWorkouts) baseSize *= 2;
    if (includeExercises) baseSize *= 1.5;
    if (includeMeasurements) baseSize *= 1.2;
    if (includeUserProfile) baseSize *= 1.1;
    if (includeSensitiveData) baseSize *= 1.5;
    
    if (compressBackups) baseSize = (baseSize * 0.7).toInt();
    
    return baseSize;
  }

  /// Get formatted estimated backup size
  String get formattedEstimatedSize {
    final bytes = estimatedSizeBytes;
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    } else {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
  }
}

/// Cloud backup frequency options
@freezed
class CloudBackupFrequency with _$CloudBackupFrequency {
  const factory CloudBackupFrequency.daily() = _Daily;
  const factory CloudBackupFrequency.weekly({
    @Default(1) int dayOfWeek, // 1=Monday, 7=Sunday
  }) = _Weekly;
  const factory CloudBackupFrequency.monthly({
    @Default(1) int dayOfMonth, // 1-31
  }) = _Monthly;
  const factory CloudBackupFrequency.custom({
    required int intervalDays,
  }) = _Custom;

  const CloudBackupFrequency._();

  factory CloudBackupFrequency.fromJson(Map<String, dynamic> json) {
    final type = json['type'] as String;
    
    switch (type) {
      case 'daily':
        return const CloudBackupFrequency.daily();
      case 'weekly':
        return CloudBackupFrequency.weekly(
          dayOfWeek: json['dayOfWeek'] as int? ?? 1,
        );
      case 'monthly':
        return CloudBackupFrequency.monthly(
          dayOfMonth: json['dayOfMonth'] as int? ?? 1,
        );
      case 'custom':
        return CloudBackupFrequency.custom(
          intervalDays: json['intervalDays'] as int,
        );
      default:
        return const CloudBackupFrequency.daily();
    }
  }

  Map<String, dynamic> toJson() {
    return when(
      daily: () => {'type': 'daily'},
      weekly: (dayOfWeek) => {
        'type': 'weekly',
        'dayOfWeek': dayOfWeek,
      },
      monthly: (dayOfMonth) => {
        'type': 'monthly',
        'dayOfMonth': dayOfMonth,
      },
      custom: (intervalDays) => {
        'type': 'custom',
        'intervalDays': intervalDays,
      },
    );
  }

  /// Get display name for the frequency
  String get displayName {
    return when(
      daily: () => 'Daily',
      weekly: (dayOfWeek) => _getDayName(dayOfWeek),
      monthly: (dayOfMonth) => 'Monthly (Day $dayOfMonth)',
      custom: (intervalDays) => 'Every $intervalDays days',
    );
  }

  /// Get description for the frequency
  String get description {
    return when(
      daily: () => 'Backup once every day',
      weekly: (dayOfWeek) => 'Backup once every week on ${_getDayName(dayOfWeek)}',
      monthly: (dayOfMonth) => 'Backup once every month on day $dayOfMonth',
      custom: (intervalDays) => 'Backup once every $intervalDays days',
    );
  }

  /// Calculate next backup time from a given start time
  DateTime getNextBackupTime(DateTime fromTime) {
    return when(
      daily: () => _getNextDailyTime(fromTime),
      weekly: (dayOfWeek) => _getNextWeeklyTime(fromTime, dayOfWeek),
      monthly: (dayOfMonth) => _getNextMonthlyTime(fromTime, dayOfMonth),
      custom: (intervalDays) => fromTime.add(Duration(days: intervalDays)),
    );
  }

  DateTime _getNextDailyTime(DateTime fromTime) {
    final tomorrow = DateTime(
      fromTime.year,
      fromTime.month,
      fromTime.day + 1,
    );
    return tomorrow;
  }

  DateTime _getNextWeeklyTime(DateTime fromTime, int dayOfWeek) {
    final currentDayOfWeek = fromTime.weekday; // 1=Monday, 7=Sunday
    final daysUntilNext = (dayOfWeek - currentDayOfWeek + 7) % 7;
    final nextBackup = fromTime.add(Duration(days: daysUntilNext));
    
    // Reset time to beginning of day
    return DateTime(
      nextBackup.year,
      nextBackup.month,
      nextBackup.day,
    );
  }

  DateTime _getNextMonthlyTime(DateTime fromTime, int dayOfMonth) {
    var nextMonth = DateTime(fromTime.year, fromTime.month + 1, dayOfMonth);
    
    // Handle month overflow
    if (nextMonth.month != fromTime.month + 1) {
      // Day was too large for next month, use last day of month
      final lastDayOfNextMonth = DateTime(fromTime.year, fromTime.month + 2, 0).day;
      nextMonth = DateTime(fromTime.year, fromTime.month + 1, lastDayOfNextMonth);
    }
    
    return nextMonth;
  }

  String _getDayName(int dayOfWeek) {
    const days = [
      'Monday', 'Tuesday', 'Wednesday', 'Thursday', 
      'Friday', 'Saturday', 'Sunday'
    ];
    return days[(dayOfWeek - 1) % 7];
  }
}

/// Cloud backup entry
@freezed
class CloudBackupEntry with _$CloudBackupEntry {
  const factory CloudBackupEntry({
    required String id,
    required DateTime createdAt,
    required DateTime completedAt,
    required int sizeBytes,
    required CloudBackupStatus status,
    required List<String> categories,
    required String fileName,
    @Default(false) bool isAutomatic,
    @Default(false) bool isEncrypted,
    @Default(false) bool isCompressed,
    String? errorMessage,
  }) = _CloudBackupEntry;

  factory CloudBackupEntry.fromJson(Map<String, dynamic> json) =>
      _$CloudBackupEntryFromJson(json);

  const CloudBackupEntry._();

  /// Get formatted file size
  String get formattedSize {
    if (sizeBytes < 1024) return '$sizeBytes B';
    if (sizeBytes < 1024 * 1024) return '${(sizeBytes / 1024).toStringAsFixed(1)} KB';
    return '${(sizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  /// Get formatted creation date
  String get formattedCreatedAt {
    return '${createdAt.day.toString().padLeft(2, '0')}/'
           '${createdAt.month.toString().padLeft(2, '0')}/'
           '${createdAt.year}';
  }

  /// Get formatted completion date
  String get formattedCompletedAt {
    return '${completedAt.day.toString().padLeft(2, '0')}/'
           '${completedAt.month.toString().padLeft(2, '0')}/'
           '${completedAt.year}';
  }

  /// Get duration of backup
  Duration get backupDuration {
    return completedAt.difference(createdAt);
  }

  /// Get formatted duration
  String get formattedDuration {
    final duration = backupDuration;
    if (duration.inSeconds < 60) {
      return '${duration.inSeconds}s';
    } else if (duration.inMinutes < 60) {
      return '${duration.inMinutes}m ${duration.inSeconds % 60}s';
    } else {
      return '${duration.inHours}h ${duration.inMinutes % 60}m';
    }
  }

  /// Check if backup was successful
  bool get isSuccessful => status.state == CloudBackupState.completed;

  /// Check if backup failed
  bool get isFailed => status.state == CloudBackupState.failed;

  /// Get backup type label
  String get typeLabel {
    if (isAutomatic) return 'Automatic';
    return 'Manual';
  }

  /// Get status icon
  String get statusIcon {
    switch (status.state) {
      case CloudBackupState.completed:
        return '✅';
      case CloudBackupState.failed:
        return '❌';
      case CloudBackupState.inProgress:
        return '⏳';
      case CloudBackupState.paused:
        return '⏸️';
      default:
        return '⏸️';
    }
  }
}

/// Cloud backup restore configuration
@freezed
class CloudBackupRestoreConfig with _$CloudBackupRestoreConfig {
  const factory CloudBackupRestoreConfig({
    required String backupId,
    @Default(true) bool includeWorkouts,
    @Default(true) bool includeExercises,
    @Default(true) bool includeMeasurements,
    @Default(true) bool includeUserProfile,
    @Default(true) bool mergeWithExisting,
    @Default(false) bool overwriteExisting,
    @Default(true) bool validateBeforeRestore,
  }) = _CloudBackupRestoreConfig;

  factory CloudBackupRestoreConfig.fromJson(Map<String, dynamic> json) =>
      _$CloudBackupRestoreConfigFromJson(json);

  const CloudBackupRestoreConfig._();

  /// Get all enabled restore categories
  List<String> get enabledCategories {
    final categories = <String>[];
    if (includeWorkouts) categories.add('Workouts');
    if (includeExercises) categories.add('Exercises');
    if (includeMeasurements) categories.add('Measurements');
    if (includeUserProfile) categories.add('User Profile');
    return categories;
  }

  /// Get restore strategy description
  String get strategyDescription {
    if (overwriteExisting) {
      return 'Replace all existing data with backup data';
    } else if (mergeWithExisting) {
      return 'Merge backup data with existing data';
    } else {
      return 'Add backup data without overwriting existing data';
    }
  }

  /// Validate restore configuration
  List<String> validate() {
    final errors = <String>[];
    
    if (backupId.isEmpty) {
      errors.add('Backup ID is required');
    }
    
    if (!includeWorkouts && !includeExercises && 
        !includeMeasurements && !includeUserProfile) {
      errors.add('At least one category must be selected');
    }
    
    if (overwriteExisting && mergeWithExisting) {
      errors.add('Cannot both overwrite and merge existing data');
    }
    
    return errors;
  }
}

/// Cloud backup provider information
@freezed
class CloudBackupProvider with _$CloudBackupProvider {
  const factory CloudBackupProvider({
    required String id,
    required String name,
    required String description,
    required bool isAvailable,
    @Default(false) bool isPremium,
    @Default(0) int maxStorageGB,
    @Default(0) int currentStorageGB,
    @Default([]) List<String> supportedFormats,
    @Default(false) bool supportsEncryption,
    @Default(false) bool supportsCompression,
    @Default(false) bool supportsAutomaticBackup,
  }) = _CloudBackupProvider;

  factory CloudBackupProvider.fromJson(Map<String, dynamic> json) =>
      _$CloudBackupProviderFromJson(json);

  const CloudBackupProvider._();

  /// Get storage usage percentage
  double get storageUsagePercentage {
    if (maxStorageGB == 0) return 0.0;
    return currentStorageGB / maxStorageGB;
  }

  /// Get formatted storage usage
  String get formattedStorageUsage {
    return '$currentStorageGB GB of $maxStorageGB GB';
  }

  /// Get available storage
  int get availableStorageGB => maxStorageGB - currentStorageGB;

  /// Check if storage is full
  bool get isStorageFull => currentStorageGB >= maxStorageGB;

  /// Get formatted available storage
  String get formattedAvailableStorage {
    return '$availableStorageGB GB available';
  }

  /// Get features list
  List<String> get features {
    final features = <String>[];
    if (supportsEncryption) features.add('Encryption');
    if (supportsCompression) features.add('Compression');
    if (supportsAutomaticBackup) features.add('Automatic Backup');
    if (isPremium) features.add('Premium');
    return features;
  }

  /// Get availability status
  String get availabilityStatus {
    if (isAvailable) return 'Available';
    return 'Coming Soon';
  }

  /// Get status color
  String get statusColor {
    if (!isAvailable) return 'orange';
    if (isStorageFull) return 'red';
    if (storageUsagePercentage > 0.8) return 'yellow';
    return 'green';
  }
}
