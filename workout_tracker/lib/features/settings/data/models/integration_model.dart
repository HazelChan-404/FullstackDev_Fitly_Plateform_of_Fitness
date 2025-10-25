import 'package:freezed_annotation/freezed_annotation.dart';

part 'integration_model.freezed.dart';
part 'integration_model.g.dart';

/// Integration category
@freezed
class IntegrationCategory with _$IntegrationCategory {
  const factory IntegrationCategory({
    required String id,
    required String name,
    required String description,
    required String icon,
  }) = _IntegrationCategory;

  factory IntegrationCategory.fromJson(Map<String, dynamic> json) =>
      _$IntegrationCategoryFromJson(json);
}

/// Predefined integration categories
class IntegrationCategories {
  static const health = IntegrationCategory(
    id: 'health',
    name: 'Health & Fitness',
    description: 'Health tracking and fitness apps',
    icon: 'favorite',
  );

  static const social = IntegrationCategory(
    id: 'social',
    name: 'Social Media',
    description: 'Social platforms and sharing',
    icon: 'share',
  );

  static const wearable = IntegrationCategory(
    id: 'wearable',
    name: 'Wearable Devices',
    description: 'Smartwatches and fitness trackers',
    icon: 'watch',
  );

  static const productivity = IntegrationCategory(
    id: 'productivity',
    name: 'Productivity',
    description: 'Calendar and task management',
    icon: 'calendar_today',
  );

  static const music = IntegrationCategory(
    id: 'music',
    name: 'Music & Audio',
    description: 'Music streaming and audio apps',
    icon: 'music_note',
  );

  static const List<IntegrationCategory> all = [
    health,
    social,
    wearable,
    productivity,
    music,
  ];
}

/// Integration status
@freezed
class IntegrationStatus with _$IntegrationStatus {
  const factory IntegrationStatus.notConnected() = _NotConnected;
  const factory IntegrationStatus.connecting() = _Connecting;
  const factory IntegrationStatus.connected({
    @Default(true) bool syncEnabled,
    @Default(false) bool twoWaySync,
    DateTime? lastSync,
    String? errorMessage,
  }) = _Connected;
  const factory IntegrationStatus.error({
    required String errorMessage,
    DateTime? lastAttempt,
  }) = _Error;
}

/// Integration permission
@freezed
class IntegrationPermission with _$IntegrationPermission {
  const factory IntegrationPermission({
    required String id,
    required String name,
    required String description,
    @Default(false) bool required,
    @Default(false) bool granted,
    String? details,
  }) = _IntegrationPermission;

  factory IntegrationPermission.fromJson(Map<String, dynamic> json) =>
      _$IntegrationPermissionFromJson(json);
}

/// App integration
@freezed
class AppIntegration with _$AppIntegration {
  const factory AppIntegration({
    required String id,
    required String name,
    required String description,
    required String icon,
    required IntegrationCategory category,
    @Default(false) bool available,
    @Default(false) bool premium,
    @Default(IntegrationStatus.notConnected()) IntegrationStatus status,
    @Default([]) List<IntegrationPermission> permissions,
    @Default('') String websiteUrl,
    @Default('') String supportUrl,
    @Default('') String privacyPolicyUrl,
    @Default(false) bool isComingSoon,
    @Default('') String comingSoonText,
    @Default([]) List<String> features,
    Map<String, dynamic>? configuration,
  }) = _AppIntegration;

  factory AppIntegration.fromJson(Map<String, dynamic> json) =>
      _$AppIntegrationFromJson(json);
}

/// Sync settings for integration
@freezed
class IntegrationSyncSettings with _$IntegrationSyncSettings {
  const factory IntegrationSyncSettings({
    @Default(true) bool autoSync,
    @Default(Duration(hours: 1)) Duration syncFrequency,
    @Default(true) bool syncWorkouts,
    @Default(true) bool syncMeasurements,
    @Default(false) bool syncGoals,
    @Default(true) bool syncOverWiFi,
    @Default(false) bool syncOverCellular,
    @Default(true) bool syncNotifications,
  }) = _IntegrationSyncSettings;

  factory IntegrationSyncSettings.fromJson(Map<String, dynamic> json) =>
      _$IntegrationSyncSettingsFromJson(json);
}

/// Integration event
@freezed
class IntegrationEvent with _$IntegrationEvent {
  const factory IntegrationEvent({
    required String id,
    required String integrationId,
    required String type,
    required DateTime timestamp,
    required String description,
    @Default(false) bool success,
    String? errorMessage,
    Map<String, dynamic>? data,
  }) = _IntegrationEvent;

  factory IntegrationEvent.fromJson(Map<String, dynamic> json) =>
      _$IntegrationEventFromJson(json);
}

/// Integration analytics data
@freezed
class IntegrationAnalytics with _$IntegrationAnalytics {
  const factory IntegrationAnalytics({
    required String integrationId,
    required int totalSyncs,
    required int successfulSyncs,
    required int failedSyncs,
    required DateTime lastSync,
    required DateTime lastSuccess,
    @Default(0) int dataPointsTransferred,
    @Default(0) Duration totalSyncTime,
    @Default(0) double averageSyncTime,
  }) = _IntegrationAnalytics;

  factory IntegrationAnalytics.fromJson(Map<String, dynamic> json) =>
      _$IntegrationAnalyticsFromJson(json);
}
