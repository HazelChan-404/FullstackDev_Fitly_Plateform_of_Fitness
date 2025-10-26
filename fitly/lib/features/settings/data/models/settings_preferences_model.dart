// Simple settings models without freezed for now
import 'user_profile_model.dart';

class SettingsPreferencesModel {
  final String id;
  final UserProfileModel userProfile;
  final MeasurementPreferencesModel? measurementPreferences;
  final NotificationSettingsModel? notificationSettings;
  final PrivacySettingsModel? privacySettings;
  final AppearanceSettingsModel? appearanceSettings;
  final IntegrationSettingsModel? integrationSettings;
  final bool isSynced;
  final DateTime? lastSyncTime;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const SettingsPreferencesModel({
    required this.id,
    required this.userProfile,
    this.measurementPreferences,
    this.notificationSettings,
    this.privacySettings,
    this.appearanceSettings,
    this.integrationSettings,
    this.isSynced = false,
    this.lastSyncTime,
    this.createdAt,
    this.updatedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userProfile': userProfile.toJson(),
      'measurementPreferences': measurementPreferences?.toJson(),
      'notificationSettings': notificationSettings?.toJson(),
      'privacySettings': privacySettings?.toJson(),
      'appearanceSettings': appearanceSettings?.toJson(),
      'integrationSettings': integrationSettings?.toJson(),
      'isSynced': isSynced,
      'lastSyncTime': lastSyncTime?.toIso8601String(),
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  factory SettingsPreferencesModel.fromJson(Map<String, dynamic> json) {
    return SettingsPreferencesModel(
      id: json['id'] as String? ?? '',
      userProfile: UserProfileModel.fromJson(json['userProfile'] as Map<String, dynamic>? ?? {}),
      measurementPreferences: json['measurementPreferences'] != null
          ? MeasurementPreferencesModel.fromJson(json['measurementPreferences'] as Map<String, dynamic>)
          : null,
      notificationSettings: json['notificationSettings'] != null
          ? NotificationSettingsModel.fromJson(json['notificationSettings'] as Map<String, dynamic>)
          : null,
      privacySettings: json['privacySettings'] != null
          ? PrivacySettingsModel.fromJson(json['privacySettings'] as Map<String, dynamic>)
          : null,
      appearanceSettings: json['appearanceSettings'] != null
          ? AppearanceSettingsModel.fromJson(json['appearanceSettings'] as Map<String, dynamic>)
          : null,
      integrationSettings: json['integrationSettings'] != null
          ? IntegrationSettingsModel.fromJson(json['integrationSettings'] as Map<String, dynamic>)
          : null,
      isSynced: json['isSynced'] as bool? ?? false,
      lastSyncTime: json['lastSyncTime'] != null
          ? DateTime.parse(json['lastSyncTime'] as String)
          : null,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
    );
  }

  bool get hasChanges {
    return lastSyncTime == null || (updatedAt ?? DateTime.now()).isAfter(lastSyncTime!);
  }

  SettingsPreferencesModel copyWithUpdatedFields({
    UserProfileModel? userProfile,
    MeasurementPreferencesModel? measurementPreferences,
    NotificationSettingsModel? notificationSettings,
    PrivacySettingsModel? privacySettings,
    AppearanceSettingsModel? appearanceSettings,
    IntegrationSettingsModel? integrationSettings,
  }) {
    return SettingsPreferencesModel(
      id: id,
      userProfile: userProfile ?? this.userProfile,
      measurementPreferences: measurementPreferences ?? this.measurementPreferences,
      notificationSettings: notificationSettings ?? this.notificationSettings,
      privacySettings: privacySettings ?? this.privacySettings,
      appearanceSettings: appearanceSettings ?? this.appearanceSettings,
      integrationSettings: integrationSettings ?? this.integrationSettings,
      isSynced: isSynced,
      lastSyncTime: lastSyncTime,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }

  Map<String, dynamic> toExportJson() {
    return {
      'userProfile': userProfile.toJson(),
      'measurementPreferences': measurementPreferences?.toJson(),
      'notificationSettings': notificationSettings?.toJson(),
      'privacySettings': privacySettings?.toJson(),
      'appearanceSettings': appearanceSettings?.toJson(),
      'integrationSettings': integrationSettings?.toJson(),
      'exportedAt': DateTime.now().toIso8601String(),
      'version': '1.0.0',
    };
  }
}

class MeasurementPreferencesModel {
  final WeightUnit weightUnit;
  final DistanceUnit distanceUnit;
  final HeightUnit heightUnit;
  final TemperatureUnit temperatureUnit;
  final TimeFormat timeFormat;
  final DateFormat dateFormat;
  final int decimalPlaces;
  final bool useThousandsSeparator;

  const MeasurementPreferencesModel({
    this.weightUnit = WeightUnit.kg,
    this.distanceUnit = DistanceUnit.km,
    this.heightUnit = HeightUnit.cm,
    this.temperatureUnit = TemperatureUnit.celsius,
    this.timeFormat = TimeFormat.h12,
    this.dateFormat = DateFormat.mmDdYyyy,
    this.decimalPlaces = 2,
    this.useThousandsSeparator = true,
  });

  Map<String, dynamic> toJson() {
    return {
      'weightUnit': weightUnit.name,
      'distanceUnit': distanceUnit.name,
      'heightUnit': heightUnit.name,
      'temperatureUnit': temperatureUnit.name,
      'timeFormat': timeFormat.name,
      'dateFormat': dateFormat.name,
      'decimalPlaces': decimalPlaces,
      'useThousandsSeparator': useThousandsSeparator,
    };
  }

  factory MeasurementPreferencesModel.fromJson(Map<String, dynamic> json) {
    return MeasurementPreferencesModel(
      weightUnit: WeightUnit.values.firstWhere(
        (e) => e.name == json['weightUnit'],
        orElse: () => WeightUnit.kg,
      ),
      distanceUnit: DistanceUnit.values.firstWhere(
        (e) => e.name == json['distanceUnit'],
        orElse: () => DistanceUnit.km,
      ),
      heightUnit: HeightUnit.values.firstWhere(
        (e) => e.name == json['heightUnit'],
        orElse: () => HeightUnit.cm,
      ),
      temperatureUnit: TemperatureUnit.values.firstWhere(
        (e) => e.name == json['temperatureUnit'],
        orElse: () => TemperatureUnit.celsius,
      ),
      timeFormat: TimeFormat.values.firstWhere(
        (e) => e.name == json['timeFormat'],
        orElse: () => TimeFormat.h12,
      ),
      dateFormat: DateFormat.values.firstWhere(
        (e) => e.name == json['dateFormat'],
        orElse: () => DateFormat.mmDdYyyy,
      ),
      decimalPlaces: json['decimalPlaces'] as int? ?? 2,
      useThousandsSeparator: json['useThousandsSeparator'] as bool? ?? true,
    );
  }

  String formatWeight(double weight) {
    final formattedWeight = weight.toStringAsFixed(decimalPlaces);
    if (useThousandsSeparator && weight >= 1000) {
      final parts = formattedWeight.split('.');
      parts[0] = _formatWithThousandsSeparator(parts[0]);
      return '${parts.join('.')} ${weightUnit.displayName}';
    }
    return '$formattedWeight ${weightUnit.displayName}';
  }

  String formatDistance(double distance) {
    final formattedDistance = distance.toStringAsFixed(decimalPlaces);
    if (useThousandsSeparator && distance >= 1000) {
      final parts = formattedDistance.split('.');
      parts[0] = _formatWithThousandsSeparator(parts[0]);
      return '${parts.join('.')} ${distanceUnit.displayName}';
    }
    return '$formattedDistance ${distanceUnit.displayName}';
  }

  String formatHeight(int height) {
    if (heightUnit == HeightUnit.cm) {
      return '$height cm';
    } else {
      final feet = height ~/ 30.48;
      final inches = ((height % 30.48) / 2.54).round();
      return "${feet}'${inches}\"";
    }
  }

  String formatTemperature(double temperature) {
    final formattedTemp = temperature.toStringAsFixed(decimalPlaces);
    return '$formattedTemp${temperatureUnit.displayName}';
  }

  String _formatWithThousandsSeparator(String value) {
    final buffer = StringBuffer();
    final length = value.length;
    for (int i = 0; i < length; i++) {
      if (i > 0 && (length - i) % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(value[i]);
    }
    return buffer.toString();
  }
}

class NotificationSettingsModel {
  final bool workoutReminders;
  final bool achievementNotifications;
  final bool motivationalMessages;
  final bool weeklyReports;
  final bool socialUpdates;
  final bool progressUpdates;
  final bool challengeInvitations;
  final bool milestoneCelebrations;
  final String workoutReminderTime;
  final List<String> workoutDays;
  final bool soundEnabled;
  final bool vibrationEnabled;
  final bool ledEnabled;

  const NotificationSettingsModel({
    this.workoutReminders = true,
    this.achievementNotifications = true,
    this.motivationalMessages = true,
    this.weeklyReports = false,
    this.socialUpdates = false,
    this.progressUpdates = true,
    this.challengeInvitations = true,
    this.milestoneCelebrations = true,
    this.workoutReminderTime = '09:00',
    this.workoutDays = const ['Monday', 'Wednesday', 'Friday'],
    this.soundEnabled = true,
    this.vibrationEnabled = true,
    this.ledEnabled = true,
  });

  Map<String, dynamic> toJson() {
    return {
      'workoutReminders': workoutReminders,
      'achievementNotifications': achievementNotifications,
      'motivationalMessages': motivationalMessages,
      'weeklyReports': weeklyReports,
      'socialUpdates': socialUpdates,
      'progressUpdates': progressUpdates,
      'challengeInvitations': challengeInvitations,
      'milestoneCelebrations': milestoneCelebrations,
      'workoutReminderTime': workoutReminderTime,
      'workoutDays': workoutDays,
      'soundEnabled': soundEnabled,
      'vibrationEnabled': vibrationEnabled,
      'ledEnabled': ledEnabled,
    };
  }

  factory NotificationSettingsModel.fromJson(Map<String, dynamic> json) {
    return NotificationSettingsModel(
      workoutReminders: json['workoutReminders'] as bool? ?? true,
      achievementNotifications: json['achievementNotifications'] as bool? ?? true,
      motivationalMessages: json['motivationalMessages'] as bool? ?? true,
      weeklyReports: json['weeklyReports'] as bool? ?? false,
      socialUpdates: json['socialUpdates'] as bool? ?? false,
      progressUpdates: json['progressUpdates'] as bool? ?? true,
      challengeInvitations: json['challengeInvitations'] as bool? ?? true,
      milestoneCelebrations: json['milestoneCelebrations'] as bool? ?? true,
      workoutReminderTime: json['workoutReminderTime'] as String? ?? '09:00',
      workoutDays: List<String>.from(json['workoutDays'] as List? ?? ['Monday', 'Wednesday', 'Friday']),
      soundEnabled: json['soundEnabled'] as bool? ?? true,
      vibrationEnabled: json['vibrationEnabled'] as bool? ?? true,
      ledEnabled: json['ledEnabled'] as bool? ?? true,
    );
  }

  bool get anyNotificationsEnabled {
    return workoutReminders ||
           achievementNotifications ||
           motivationalMessages ||
           weeklyReports ||
           socialUpdates ||
           progressUpdates ||
           challengeInvitations ||
           milestoneCelebrations;
  }

  List<String> get enabledNotificationTypes {
    final types = <String>[];
    if (workoutReminders) types.add('Workout Reminders');
    if (achievementNotifications) types.add('Achievements');
    if (motivationalMessages) types.add('Motivational Messages');
    if (weeklyReports) types.add('Weekly Reports');
    if (socialUpdates) types.add('Social Updates');
    if (progressUpdates) types.add('Progress Updates');
    if (challengeInvitations) types.add('Challenge Invitations');
    if (milestoneCelebrations) types.add('Milestone Celebrations');
    return types;
  }
}

class PrivacySettingsModel {
  final bool shareWorkouts;
  final bool shareProgress;
  final bool publicProfile;
  final bool analyticsTracking;
  final bool crashReporting;
  final bool locationTracking;
  final bool socialMediaSharing;
  final bool biometricEnabled;
  final bool pinEnabled;
  final int autoLockMinutes;
  final bool dataCollection;

  const PrivacySettingsModel({
    this.shareWorkouts = false,
    this.shareProgress = false,
    this.publicProfile = false,
    this.analyticsTracking = true,
    this.crashReporting = true,
    this.locationTracking = false,
    this.socialMediaSharing = false,
    this.biometricEnabled = true,
    this.pinEnabled = false,
    this.autoLockMinutes = 30,
    this.dataCollection = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'shareWorkouts': shareWorkouts,
      'shareProgress': shareProgress,
      'publicProfile': publicProfile,
      'analyticsTracking': analyticsTracking,
      'crashReporting': crashReporting,
      'locationTracking': locationTracking,
      'socialMediaSharing': socialMediaSharing,
      'biometricEnabled': biometricEnabled,
      'pinEnabled': pinEnabled,
      'autoLockMinutes': autoLockMinutes,
      'dataCollection': dataCollection,
    };
  }

  factory PrivacySettingsModel.fromJson(Map<String, dynamic> json) {
    return PrivacySettingsModel(
      shareWorkouts: json['shareWorkouts'] as bool? ?? false,
      shareProgress: json['shareProgress'] as bool? ?? false,
      publicProfile: json['publicProfile'] as bool? ?? false,
      analyticsTracking: json['analyticsTracking'] as bool? ?? true,
      crashReporting: json['crashReporting'] as bool? ?? true,
      locationTracking: json['locationTracking'] as bool? ?? false,
      socialMediaSharing: json['socialMediaSharing'] as bool? ?? false,
      biometricEnabled: json['biometricEnabled'] as bool? ?? true,
      pinEnabled: json['pinEnabled'] as bool? ?? false,
      autoLockMinutes: json['autoLockMinutes'] as int? ?? 30,
      dataCollection: json['dataCollection'] as bool? ?? false,
    );
  }
}

class AppearanceSettingsModel {
  final ThemeMode themeMode;
  final int accentColor;
  final FontSize fontSize;
  final bool highContrastMode;
  final bool reduceAnimations;
  final bool showHints;
  final CardLayout cardLayout;
  final ChartStyle chartStyle;
  final AnimationSpeed animationSpeed;
  final bool hapticFeedback;
  final bool colorBlindFriendly;
  final bool largeTextMode;

  const AppearanceSettingsModel({
    this.themeMode = ThemeMode.system,
    this.accentColor = 0xFF2196F3,
    this.fontSize = FontSize.medium,
    this.highContrastMode = false,
    this.reduceAnimations = true,
    this.showHints = true,
    this.cardLayout = CardLayout.compact,
    this.chartStyle = ChartStyle.line,
    this.animationSpeed = AnimationSpeed.normal,
    this.hapticFeedback = true,
    this.colorBlindFriendly = false,
    this.largeTextMode = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'themeMode': themeMode.name,
      'accentColor': accentColor,
      'fontSize': fontSize.name,
      'highContrastMode': highContrastMode,
      'reduceAnimations': reduceAnimations,
      'showHints': showHints,
      'cardLayout': cardLayout.name,
      'chartStyle': chartStyle.name,
      'animationSpeed': animationSpeed.name,
      'hapticFeedback': hapticFeedback,
      'colorBlindFriendly': colorBlindFriendly,
      'largeTextMode': largeTextMode,
    };
  }

  factory AppearanceSettingsModel.fromJson(Map<String, dynamic> json) {
    return AppearanceSettingsModel(
      themeMode: ThemeMode.values.firstWhere(
        (e) => e.name == json['themeMode'],
        orElse: () => ThemeMode.system,
      ),
      accentColor: json['accentColor'] as int? ?? 0xFF2196F3,
      fontSize: FontSize.values.firstWhere(
        (e) => e.name == json['fontSize'],
        orElse: () => FontSize.medium,
      ),
      highContrastMode: json['highContrastMode'] as bool? ?? false,
      reduceAnimations: json['reduceAnimations'] as bool? ?? true,
      showHints: json['showHints'] as bool? ?? true,
      cardLayout: CardLayout.values.firstWhere(
        (e) => e.name == json['cardLayout'],
        orElse: () => CardLayout.compact,
      ),
      chartStyle: ChartStyle.values.firstWhere(
        (e) => e.name == json['chartStyle'],
        orElse: () => ChartStyle.line,
      ),
      animationSpeed: AnimationSpeed.values.firstWhere(
        (e) => e.name == json['animationSpeed'],
        orElse: () => AnimationSpeed.normal,
      ),
      hapticFeedback: json['hapticFeedback'] as bool? ?? true,
      colorBlindFriendly: json['colorBlindFriendly'] as bool? ?? false,
      largeTextMode: json['largeTextMode'] as bool? ?? false,
    );
  }
}

class IntegrationSettingsModel {
  final bool appleHealthConnected;
  final bool googleFitConnected;
  final bool fitbitConnected;
  final bool garminConnected;
  final bool stravaConnected;
  final bool myFitnessPalConnected;
  final bool facebookConnected;
  final bool instagramConnected;
  final bool twitterConnected;
  final bool autoSync;
  final Duration syncInterval;
  final bool syncWorkouts;
  final bool syncWeight;
  final bool syncNutrition;
  final bool syncSleep;

  const IntegrationSettingsModel({
    this.appleHealthConnected = false,
    this.googleFitConnected = false,
    this.fitbitConnected = false,
    this.garminConnected = false,
    this.stravaConnected = false,
    this.myFitnessPalConnected = false,
    this.facebookConnected = false,
    this.instagramConnected = false,
    this.twitterConnected = false,
    this.autoSync = true,
    this.syncInterval = const Duration(hours: 6),
    this.syncWorkouts = true,
    this.syncWeight = true,
    this.syncNutrition = false,
    this.syncSleep = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'appleHealthConnected': appleHealthConnected,
      'googleFitConnected': googleFitConnected,
      'fitbitConnected': fitbitConnected,
      'garminConnected': garminConnected,
      'stravaConnected': stravaConnected,
      'myFitnessPalConnected': myFitnessPalConnected,
      'facebookConnected': facebookConnected,
      'instagramConnected': instagramConnected,
      'twitterConnected': twitterConnected,
      'autoSync': autoSync,
      'syncInterval': syncInterval.inMilliseconds,
      'syncWorkouts': syncWorkouts,
      'syncWeight': syncWeight,
      'syncNutrition': syncNutrition,
      'syncSleep': syncSleep,
    };
  }

  factory IntegrationSettingsModel.fromJson(Map<String, dynamic> json) {
    return IntegrationSettingsModel(
      appleHealthConnected: json['appleHealthConnected'] as bool? ?? false,
      googleFitConnected: json['googleFitConnected'] as bool? ?? false,
      fitbitConnected: json['fitbitConnected'] as bool? ?? false,
      garminConnected: json['garminConnected'] as bool? ?? false,
      stravaConnected: json['stravaConnected'] as bool? ?? false,
      myFitnessPalConnected: json['myFitnessPalConnected'] as bool? ?? false,
      facebookConnected: json['facebookConnected'] as bool? ?? false,
      instagramConnected: json['instagramConnected'] as bool? ?? false,
      twitterConnected: json['twitterConnected'] as bool? ?? false,
      autoSync: json['autoSync'] as bool? ?? true,
      syncInterval: Duration(milliseconds: json['syncInterval'] as int? ?? 21600000),
      syncWorkouts: json['syncWorkouts'] as bool? ?? true,
      syncWeight: json['syncWeight'] as bool? ?? true,
      syncNutrition: json['syncNutrition'] as bool? ?? false,
      syncSleep: json['syncSleep'] as bool? ?? false,
    );
  }
}

// Enums for measurement preferences
enum TimeFormat {
  h12,
  h24;

  String get displayName {
    switch (this) {
      case TimeFormat.h12:
        return '12-hour';
      case TimeFormat.h24:
        return '24-hour';
    }
  }
}

enum DateFormat {
  mmDdYyyy,
  ddMmYyyy,
  yyyyMmDd;

  String get displayName {
    switch (this) {
      case DateFormat.mmDdYyyy:
        return 'MM/DD/YYYY';
      case DateFormat.ddMmYyyy:
        return 'DD/MM/YYYY';
      case DateFormat.yyyyMmDd:
        return 'YYYY-MM-DD';
    }
  }

  String get formatPattern {
    switch (this) {
      case DateFormat.mmDdYyyy:
        return 'MM/dd/yyyy';
      case DateFormat.ddMmYyyy:
        return 'dd/MM/yyyy';
      case DateFormat.yyyyMmDd:
        return 'yyyy-MM-dd';
    }
  }
}

// Enums for appearance settings
enum ThemeMode {
  system,
  light,
  dark;

  String get displayName {
    switch (this) {
      case ThemeMode.system:
        return 'System';
      case ThemeMode.light:
        return 'Light';
      case ThemeMode.dark:
        return 'Dark';
    }
  }
}

enum FontSize {
  small,
  medium,
  large,
  extraLarge;

  String get displayName {
    switch (this) {
      case FontSize.small:
        return 'Small';
      case FontSize.medium:
        return 'Medium';
      case FontSize.large:
        return 'Large';
      case FontSize.extraLarge:
        return 'Extra Large';
    }
  }

  double get scaleFactor {
    switch (this) {
      case FontSize.small:
        return 0.9;
      case FontSize.medium:
        return 1.0;
      case FontSize.large:
        return 1.1;
      case FontSize.extraLarge:
        return 1.2;
    }
  }
}

enum CardLayout {
  compact,
  comfortable,
  spacious;

  String get displayName {
    switch (this) {
      case CardLayout.compact:
        return 'Compact';
      case CardLayout.comfortable:
        return 'Comfortable';
      case CardLayout.spacious:
        return 'Spacious';
    }
  }
}

enum ChartStyle {
  line,
  bar,
  area,
  donut;

  String get displayName {
    switch (this) {
      case ChartStyle.line:
        return 'Line';
      case ChartStyle.bar:
        return 'Bar';
      case ChartStyle.area:
        return 'Area';
      case ChartStyle.donut:
        return 'Donut';
    }
  }
}

enum AnimationSpeed {
  slow,
  normal,
  fast,
  off;

  String get displayName {
    switch (this) {
      case AnimationSpeed.slow:
        return 'Slow';
      case AnimationSpeed.normal:
        return 'Normal';
      case AnimationSpeed.fast:
        return 'Fast';
      case AnimationSpeed.off:
        return 'Off';
    }
  }

  Duration get duration {
    switch (this) {
      case AnimationSpeed.slow:
        return const Duration(milliseconds: 500);
      case AnimationSpeed.normal:
        return const Duration(milliseconds: 300);
      case AnimationSpeed.fast:
        return const Duration(milliseconds: 150);
      case AnimationSpeed.off:
        return Duration.zero;
    }
  }
}
