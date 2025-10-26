import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/settings_preferences_model.dart';
import '../models/user_profile_model.dart';

/// Service for storing and retrieving settings data locally
class SettingsStorageService {
  static const String _settingsKey = 'settings_preferences';
  static const String _userProfileKey = 'user_profile';
  static const String _encryptionKey = 'settings_encryption_key';

  late SharedPreferences _prefs;
  late Directory _appDir;

  /// Initialize the storage service
  Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();
    _appDir = await getApplicationDocumentsDirectory();
  }

  /// Save complete settings preferences
  Future<void> saveSettings(SettingsPreferencesModel settings) async {
    try {
      final settingsJson = settings.toJson();
      final settingsString = jsonEncode(settingsJson);
      
      // Encrypt sensitive data before saving
      final encryptedData = _encryptSensitiveData(settingsString);
      await _prefs.setString(_settingsKey, encryptedData);
      
      // Also save to file for backup
      await _saveToFile(settings);
    } catch (e) {
      throw SettingsStorageException('Failed to save settings: $e');
    }
  }

  /// Load complete settings preferences
  Future<SettingsPreferencesModel?> loadSettings() async {
    try {
      // Try to load from shared preferences first
      final encryptedData = _prefs.getString(_settingsKey);
      if (encryptedData != null) {
        final decryptedData = _decryptSensitiveData(encryptedData);
        final settingsJson = jsonDecode(decryptedData) as Map<String, dynamic>;
        
        // Ensure nested models have default values
        _ensureNestedDefaults(settingsJson);
        
        return SettingsPreferencesModel.fromJson(settingsJson);
      }
      
      // Try to load from file backup
      return await _loadFromFile();
    } catch (e) {
      throw SettingsStorageException('Failed to load settings: $e');
    }
  }

  /// Save user profile separately
  Future<void> saveUserProfile(UserProfileModel userProfile) async {
    try {
      final profileJson = userProfile.toJson();
      final profileString = jsonEncode(profileJson);
      
      // Encrypt sensitive profile data
      final encryptedData = _encryptSensitiveData(profileString);
      await _prefs.setString(_userProfileKey, encryptedData);
    } catch (e) {
      throw SettingsStorageException('Failed to save user profile: $e');
    }
  }

  /// Load user profile separately
  Future<UserProfileModel?> loadUserProfile() async {
    try {
      final encryptedData = _prefs.getString(_userProfileKey);
      if (encryptedData != null) {
        final decryptedData = _decryptSensitiveData(encryptedData);
        final profileJson = jsonDecode(decryptedData) as Map<String, dynamic>;
        return UserProfileModel.fromJson(profileJson);
      }
      return null;
    } catch (e) {
      throw SettingsStorageException('Failed to load user profile: $e');
    }
  }

  /// Clear all settings
  Future<void> clearSettings() async {
    try {
      await _prefs.remove(_settingsKey);
      await _prefs.remove(_userProfileKey);
      await _deleteBackupFile();
    } catch (e) {
      throw SettingsStorageException('Failed to clear settings: $e');
    }
  }

  /// Get storage size information
  Future<StorageInfo> getStorageInfo() async {
    try {
      final settingsFile = File('${_appDir.path}/settings_backup.json');
      final userProfileFile = File('${_appDir.path}/user_profile_backup.json');
      
      int settingsSize = 0;
      int userProfileSize = 0;
      
      if (await settingsFile.exists()) {
        settingsSize = await settingsFile.length();
      }
      
      if (await userProfileFile.exists()) {
        userProfileSize = await userProfileFile.length();
      }
      
      final totalSize = settingsSize + userProfileSize;
      
      return StorageInfo(
        totalSize: totalSize,
        settingsSize: settingsSize,
        userProfileSize: userProfileSize,
        formattedSize: _formatBytes(totalSize),
      );
    } catch (e) {
      throw SettingsStorageException('Failed to get storage info: $e');
    }
  }

  /// Export settings to JSON file
  Future<String> exportSettings() async {
    try {
      final settings = await loadSettings();
      if (settings == null) {
        throw SettingsStorageException('No settings to export');
      }
      
      final exportData = settings.toExportJson();
      final exportString = jsonEncode(exportData);
      
      // Save export file
      final exportFile = File('${_appDir.path}/settings_export.json');
      await exportFile.writeAsString(exportString);
      
      return exportFile.path;
    } catch (e) {
      throw SettingsStorageException('Failed to export settings: $e');
    }
  }

  /// Import settings from JSON file
  Future<SettingsPreferencesModel> importSettings(String filePath) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        throw SettingsStorageException('Import file does not exist');
      }
      
      final importString = await file.readAsString();
      final importData = jsonDecode(importString) as Map<String, dynamic>;
      
      // Validate import data structure
      _validateImportData(importData);
      
      // Create settings model from import data
      final settings = SettingsPreferencesModel.fromJson(importData);
      
      // Save imported settings
      await saveSettings(settings);
      
      return settings;
    } catch (e) {
      throw SettingsStorageException('Failed to import settings: $e');
    }
  }

  /// Watch for settings changes (stream)
  Stream<SettingsPreferencesModel?> watchSettings() async* {
    while (true) {
      await Future.delayed(const Duration(seconds: 1));
      yield await loadSettings();
    }
  }

  // Private helper methods

  String _encryptSensitiveData(String data) {
    try {
      // Simple encryption using SHA256 (in production, use proper encryption)
      final key = sha256.convert(utf8.encode(_encryptionKey)).toString();
      final bytes = utf8.encode(data);
      final encrypted = <int>[];
      
      for (int i = 0; i < bytes.length; i++) {
        encrypted.add(bytes[i] ^ key.codeUnitAt(i % key.length));
      }
      
      return base64Encode(encrypted);
    } catch (e) {
      // Fallback to unencrypted data if encryption fails
      return data;
    }
  }

  String _decryptSensitiveData(String encryptedData) {
    try {
      final key = sha256.convert(utf8.encode(_encryptionKey)).toString();
      final encrypted = base64Decode(encryptedData);
      final decrypted = <int>[];
      
      for (int i = 0; i < encrypted.length; i++) {
        decrypted.add(encrypted[i] ^ key.codeUnitAt(i % key.length));
      }
      
      return utf8.decode(decrypted);
    } catch (e) {
      // Return data as-is if decryption fails
      return encryptedData;
    }
  }

  Future<void> _saveToFile(SettingsPreferencesModel settings) async {
    try {
      final settingsFile = File('${_appDir.path}/settings_backup.json');
      final settingsJson = settings.toJson();
      await settingsFile.writeAsString(jsonEncode(settingsJson));
    } catch (e) {
      // File backup is optional, don't throw if it fails
      print('Warning: Failed to save settings to file: $e');
    }
  }

  Future<SettingsPreferencesModel?> _loadFromFile() async {
    try {
      final settingsFile = File('${_appDir.path}/settings_backup.json');
      if (await settingsFile.exists()) {
        final settingsString = await settingsFile.readAsString();
        final settingsJson = jsonDecode(settingsString) as Map<String, dynamic>;
        
        // Ensure nested models have default values
        _ensureNestedDefaults(settingsJson);
        
        return SettingsPreferencesModel.fromJson(settingsJson);
      }
      return null;
    } catch (e) {
      // File backup is optional, return null if it fails
      print('Warning: Failed to load settings from file: $e');
      return null;
    }
  }

  Future<void> _deleteBackupFile() async {
    try {
      final settingsFile = File('${_appDir.path}/settings_backup.json');
      if (await settingsFile.exists()) {
        await settingsFile.delete();
      }
    } catch (e) {
      // File deletion is optional, don't throw if it fails
      print('Warning: Failed to delete backup file: $e');
    }
  }

  void _ensureNestedDefaults(Map<String, dynamic> json) {
    // Ensure nested models have default values if they're null
    if (json['measurementPreferences'] == null) {
      json['measurementPreferences'] = MeasurementPreferencesModel().toJson();
    }
    if (json['notificationSettings'] == null) {
      json['notificationSettings'] = NotificationSettingsModel().toJson();
    }
    if (json['privacySettings'] == null) {
      json['privacySettings'] = PrivacySettingsModel().toJson();
    }
    if (json['appearanceSettings'] == null) {
      json['appearanceSettings'] = AppearanceSettingsModel().toJson();
    }
    if (json['integrationSettings'] == null) {
      json['integrationSettings'] = IntegrationSettingsModel().toJson();
    }
  }

  void _validateImportData(Map<String, dynamic> data) {
    final requiredFields = ['userProfile', 'version', 'exportedAt'];
    for (final field in requiredFields) {
      if (!data.containsKey(field)) {
        throw SettingsStorageException('Invalid import data: missing $field');
      }
    }
    
    // Validate version compatibility
    final version = data['version'] as String?;
    if (version == null || !_isVersionCompatible(version)) {
      throw SettingsStorageException('Incompatible import version: $version');
    }
  }

  bool _isVersionCompatible(String version) {
    // Simple version compatibility check
    final currentVersion = '1.0.0';
    return version == currentVersion;
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}

/// Exception thrown when storage operations fail
class SettingsStorageException implements Exception {
  final String message;
  
  const SettingsStorageException(this.message);
  
  @override
  String toString() => 'SettingsStorageException: $message';
}

/// Storage information model
class StorageInfo {
  final int totalSize;
  final int settingsSize;
  final int userProfileSize;
  final String formattedSize;

  const StorageInfo({
    required this.totalSize,
    required this.settingsSize,
    required this.userProfileSize,
    required this.formattedSize,
  });

  @override
  String toString() {
    return 'StorageInfo(totalSize: $formattedSize, settings: ${_formatBytes(settingsSize)}, profile: ${_formatBytes(userProfileSize)})';
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}
