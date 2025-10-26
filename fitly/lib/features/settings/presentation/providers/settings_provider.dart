import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/settings_preferences_model.dart';
import '../../data/models/user_profile_model.dart';
import '../../data/services/settings_storage_service.dart';
import '../../data/services/settings_validation_service.dart';
import 'user_profile_provider.dart';

/// Provider for the settings storage service
final settingsStorageServiceProvider = Provider<SettingsStorageService>((ref) {
  return SettingsStorageService();
});

/// Provider for the settings validation service
final settingsValidationServiceProvider = Provider<SettingsValidationService>((ref) {
  return SettingsValidationService();
});

/// Main settings state
class SettingsState {
  final SettingsPreferencesModel? settings;
  final bool isLoading;
  final String? error;
  final bool isSaving;
  final DateTime? lastUpdated;
  
  const SettingsState({
    this.settings,
    this.isLoading = false,
    this.error,
    this.isSaving = false,
    this.lastUpdated,
  });
  
  SettingsState copyWithState({
    SettingsPreferencesModel? settings,
    bool? isLoading,
    String? error,
    bool? isSaving,
    DateTime? lastUpdated,
  }) {
    return SettingsState(
      settings: settings ?? this.settings,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      isSaving: isSaving ?? this.isSaving,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }
  
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SettingsState &&
        other.settings == settings &&
        other.isLoading == isLoading &&
        other.error == error &&
        other.isSaving == isSaving &&
        other.lastUpdated == lastUpdated;
  }
  
  @override
  int get hashCode {
    return settings.hashCode ^
        isLoading.hashCode ^
        error.hashCode ^
        isSaving.hashCode ^
        lastUpdated.hashCode;
  }
}

/// Main settings notifier
class SettingsNotifier extends StateNotifier<SettingsState> {
  final SettingsStorageService _storageService;
  final SettingsValidationService _validationService;
  
  SettingsNotifier(this._storageService, this._validationService)
      : super(const SettingsState());
  
  /// Load settings from storage
  Future<void> loadSettings() async {
    state = state.copyWithState(isLoading: true, error: null);
    
    try {
      final settings = await _storageService.loadSettings();
      state = state.copyWithState(
        settings: settings,
        isLoading: false,
        lastUpdated: DateTime.now(),
      );
    } catch (e) {
      state = state.copyWithState(
        isLoading: false,
        error: 'Failed to load settings: ${e.toString()}',
      );
    }
  }
  
  /// Save settings to storage
  Future<bool> saveSettings(SettingsPreferencesModel settings) async {
    // Validate settings before saving
    final validationResult = _validationService.validateSettingsPreferences(settings);
    if (!validationResult.isValid) {
      state = state.copyWithState(error: validationResult.allErrorsMessage);
      return false;
    }
    
    state = state.copyWithState(isSaving: true, error: null);
    
    try {
      await _storageService.saveSettings(settings);
      state = state.copyWithState(
        settings: settings,
        isSaving: false,
        lastUpdated: DateTime.now(),
      );
      
      // TODO: Update other providers when they are created
      // _ref.read(userProfileProvider.notifier).updateUserProfile(settings.userProfile);
      // if (settings.notificationSettings != null) {
      //   _ref.read(notificationProvider.notifier).updateNotificationSettings(settings.notificationSettings!);
      // }
      // if (settings.appearanceSettings != null) {
      //   _ref.read(appearanceProvider.notifier).updateAppearanceSettings(settings.appearanceSettings!);
      // }
      
      return true;
    } catch (e) {
      state = state.copyWithState(
        isSaving: false,
        error: 'Failed to save settings: ${e.toString()}',
      );
      return false;
    }
  }
  
  /// Update user profile
  Future<bool> updateUserProfile(UserProfileModel userProfile) async {
    final currentSettings = state.settings;
    if (currentSettings == null) return false;
    
    final updatedSettings = currentSettings.copyWithUpdatedFields(userProfile: userProfile);
    return await saveSettings(updatedSettings);
  }
  
  /// Update measurement preferences
  Future<bool> updateMeasurementPreferences(MeasurementPreferencesModel preferences) async {
    final currentSettings = state.settings;
    if (currentSettings == null) return false;
    
    final updatedSettings = currentSettings.copyWithUpdatedFields(measurementPreferences: preferences);
    return await saveSettings(updatedSettings);
  }
  
  /// Update notification settings
  Future<bool> updateNotificationSettings(NotificationSettingsModel settings) async {
    final currentSettings = state.settings;
    if (currentSettings == null) return false;
    
    final updatedSettings = currentSettings.copyWithUpdatedFields(notificationSettings: settings);
    return await saveSettings(updatedSettings);
  }
  
  /// Update privacy settings
  Future<bool> updatePrivacySettings(PrivacySettingsModel settings) async {
    final currentSettings = state.settings;
    if (currentSettings == null) return false;
    
    final updatedSettings = currentSettings.copyWithUpdatedFields(privacySettings: settings);
    return await saveSettings(updatedSettings);
  }
  
  /// Update appearance settings
  Future<bool> updateAppearanceSettings(AppearanceSettingsModel settings) async {
    final currentSettings = state.settings;
    if (currentSettings == null) return false;
    
    final updatedSettings = currentSettings.copyWithUpdatedFields(appearanceSettings: settings);
    return await saveSettings(updatedSettings);
  }
  
  /// Update integration settings
  Future<bool> updateIntegrationSettings(IntegrationSettingsModel settings) async {
    final currentSettings = state.settings;
    if (currentSettings == null) return false;
    
    final updatedSettings = currentSettings.copyWithUpdatedFields(integrationSettings: settings);
    return await saveSettings(updatedSettings);
  }
  
  /// Reset settings to defaults
  Future<bool> resetToDefaults() async {
    try {
      // For now, just clear existing settings and let the app recreate defaults
      await _storageService.clearSettings();
      state = state.copyWithState(settings: null);
      
      // Reload settings which should create defaults
      await loadSettings();
      return true;
    } catch (e) {
      state = state.copyWithState(error: 'Failed to reset settings: ${e.toString()}');
      return false;
    }
  }
  
  /// Export settings
  Future<String?> exportSettings() async {
    try {
      final currentSettings = state.settings;
      if (currentSettings == null) return null;
      
      return await _storageService.exportSettings();
    } catch (e) {
      state = state.copyWithState(error: 'Failed to export settings: ${e.toString()}');
      return null;
    }
  }
  
  /// Import settings
  Future<bool> importSettings(String jsonData) async {
    try {
      // TODO: Implement importSettings in the storage service
      // final settings = await _storageService.importSettings(jsonData);
      // if (settings != null) {
      //   return await saveSettings(settings);
      // }
      state = state.copyWithState(error: 'Import functionality not yet implemented');
      return false;
    } catch (e) {
      state = state.copyWithState(error: 'Failed to import settings: ${e.toString()}');
      return false;
    }
  }
  
  /// Clear error state
  void clearError() {
    state = state.copyWithState(error: null);
  }
  
  /// Get current settings or throw if not loaded
  SettingsPreferencesModel get currentSettings {
    final settings = state.settings;
    if (settings == null) {
      throw StateError('Settings not loaded');
    }
    return settings;
  }
}

/// Provider for the main settings notifier
final settingsProvider = StateNotifierProvider<SettingsNotifier, SettingsState>((ref) {
  final storageService = ref.watch(settingsStorageServiceProvider);
  final validationService = ref.watch(settingsValidationServiceProvider);
  return SettingsNotifier(storageService, validationService);
});

/// Provider for the current settings (convenience)
final currentSettingsProvider = Provider<SettingsPreferencesModel?>((ref) {
  return ref.watch(settingsProvider).settings;
});

/// Provider for loading state
final settingsLoadingProvider = Provider<bool>((ref) {
  return ref.watch(settingsProvider).isLoading;
});

/// Provider for saving state
final settingsSavingProvider = Provider<bool>((ref) {
  return ref.watch(settingsProvider).isSaving;
});

/// Provider for settings error
final settingsErrorProvider = Provider<String?>((ref) {
  return ref.watch(settingsProvider).error;
});

/// Provider for last updated timestamp
final settingsLastUpdatedProvider = Provider<DateTime?>((ref) {
  return ref.watch(settingsProvider).lastUpdated;
});

/// Provider for settings initialization - this ensures settings are loaded when needed
final settingsInitializerProvider = FutureProvider<void>((ref) async {
  final notifier = ref.read(settingsProvider.notifier);
  await notifier.loadSettings();
});

/// Provider to keep settings alive across navigation
final settingsKeepAliveProvider = Provider<SettingsPreferencesModel?>((ref) {
  final settingsState = ref.watch(settingsProvider);
  return settingsState.settings;
});

/// Provider to automatically sync user profile when settings change
final userProfileSyncProvider = Provider<void>((ref) {
  final settings = ref.watch(settingsKeepAliveProvider);
  final userProfileNotifier = ref.read(userProfileProvider.notifier);
  
  // Sync user profile whenever settings change
  if (settings != null) {
    userProfileNotifier.initializeFromSettings(settings.userProfile);
  }
});
