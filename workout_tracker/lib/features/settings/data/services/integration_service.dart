import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../models/integration_model.dart';

/// Service for managing app integrations and connections
class IntegrationService {
  static const String _integrationsKey = 'app_integrations';
  static const String _syncSettingsKey = 'integration_sync_settings';
  static const String _eventsKey = 'integration_events';
  static const String _analyticsKey = 'integration_analytics';

  /// Get all available integrations
  Future<List<AppIntegration>> getAvailableIntegrations() async {
    // Simulate API call to get available integrations
    await Future.delayed(const Duration(milliseconds: 500));
    
    return [
      // Health & Fitness integrations
      AppIntegration(
        id: 'apple_health',
        name: 'Apple Health',
        description: 'Sync workouts and health data with Apple Health',
        icon: 'apple',
        category: IntegrationCategories.health,
        available: true,
        premium: false,
        permissions: [
          IntegrationPermission(
            id: 'workout_sync',
            name: 'Workout Data',
            description: 'Sync your workout sessions',
            required: true,
          ),
          IntegrationPermission(
            id: 'health_metrics',
            name: 'Health Metrics',
            description: 'Access weight, height, and other health metrics',
            required: false,
          ),
        ],
        websiteUrl: 'https://www.apple.com/ios/health/',
        privacyPolicyUrl: 'https://www.apple.com/privacy/',
        features: ['Workout sync', 'Health metrics', 'Real-time updates'],
      ),
      
      AppIntegration(
        id: 'google_fit',
        name: 'Google Fit',
        description: 'Connect with Google Fit for comprehensive health tracking',
        icon: 'fitness_center',
        category: IntegrationCategories.health,
        available: true,
        premium: false,
        permissions: [
          IntegrationPermission(
            id: 'activity_sync',
            name: 'Activity Data',
            description: 'Sync fitness activities',
            required: true,
          ),
          IntegrationPermission(
            id: 'body_measurements',
            name: 'Body Measurements',
            description: 'Access weight and body measurements',
            required: false,
          ),
        ],
        websiteUrl: 'https://fit.google.com/',
        privacyPolicyUrl: 'https://policies.google.com/privacy',
        features: ['Activity sync', 'Heart rate', 'Sleep tracking'],
      ),
      
      // Social Media integrations
      AppIntegration(
        id: 'facebook',
        name: 'Facebook',
        description: 'Share your fitness achievements on Facebook',
        icon: 'facebook',
        category: IntegrationCategories.social,
        available: true,
        premium: false,
        permissions: [
          IntegrationPermission(
            id: 'post_achievements',
            name: 'Post Achievements',
            description: 'Share workout achievements',
            required: true,
          ),
          IntegrationPermission(
            id: 'profile_access',
            name: 'Profile Access',
            description: 'Access your profile information',
            required: false,
          ),
        ],
        websiteUrl: 'https://www.facebook.com',
        privacyPolicyUrl: 'https://www.facebook.com/privacy',
        features: ['Achievement sharing', 'Progress updates', 'Social support'],
      ),
      
      AppIntegration(
        id: 'instagram',
        name: 'Instagram',
        description: 'Share workout photos and progress updates',
        icon: 'camera_alt',
        category: IntegrationCategories.social,
        available: true,
        premium: false,
        permissions: [
          IntegrationPermission(
            id: 'media_sharing',
            name: 'Media Sharing',
            description: 'Share workout photos and videos',
            required: true,
          ),
          IntegrationPermission(
            id: 'stories_access',
            name: 'Stories Access',
            description: 'Post to Instagram Stories',
            required: false,
          ),
        ],
        websiteUrl: 'https://www.instagram.com',
        privacyPolicyUrl: 'https://help.instagram.com/519522817893008',
        features: ['Photo sharing', 'Story integration', 'Progress posts'],
      ),
      
      // Wearable devices
      AppIntegration(
        id: 'garmin',
        name: 'Garmin Connect',
        description: 'Sync with Garmin devices for advanced tracking',
        icon: 'watch',
        category: IntegrationCategories.wearable,
        available: true,
        premium: false,
        permissions: [
          IntegrationPermission(
            id: 'device_sync',
            name: 'Device Sync',
            description: 'Sync data from Garmin devices',
            required: true,
          ),
          IntegrationPermission(
            id: 'advanced_metrics',
            name: 'Advanced Metrics',
            description: 'Access heart rate, GPS, and performance data',
            required: false,
          ),
        ],
        websiteUrl: 'https://connect.garmin.com',
        privacyPolicyUrl: 'https://www.garmin.com/en-US/legal/privacypolicy/',
        features: ['Device sync', 'GPS tracking', 'Heart rate monitoring'],
      ),
      
      AppIntegration(
        id: 'strava',
        name: 'Strava',
        description: 'Connect with Strava for social fitness tracking',
        icon: 'directions_bike',
        category: IntegrationCategories.social,
        available: true,
        premium: false,
        permissions: [
          IntegrationPermission(
            id: 'activity_upload',
            name: 'Activity Upload',
            description: 'Upload workouts to Strava',
            required: true,
          ),
          IntegrationPermission(
            id: 'social_features',
            name: 'Social Features',
            description: 'Access social features and challenges',
            required: false,
          ),
        ],
        websiteUrl: 'https://www.strava.com',
        privacyPolicyUrl: 'https://www.strava.com/legal/privacy',
        features: ['Activity sync', 'Social challenges', 'Performance analysis'],
      ),
      
      // Coming soon integrations
      AppIntegration(
        id: 'spotify',
        name: 'Spotify',
        description: 'Sync workout playlists and music preferences',
        icon: 'music_note',
        category: IntegrationCategories.music,
        available: false,
        premium: false,
        isComingSoon: true,
        comingSoonText: 'Coming soon! Workout playlists and music sync.',
        websiteUrl: 'https://www.spotify.com',
        privacyPolicyUrl: 'https://www.spotify.com/legal/privacy-policy/',
        features: ['Workout playlists', 'Music sync', 'Audio preferences'],
      ),
      
      AppIntegration(
        id: 'whoop',
        name: 'WHOOP',
        description: 'Advanced recovery and performance tracking',
        icon: 'favorite',
        category: IntegrationCategories.wearable,
        available: false,
        premium: true,
        isComingSoon: true,
        comingSoonText: 'Coming soon for premium users! Recovery optimization.',
        websiteUrl: 'https://www.whoop.com',
        privacyPolicyUrl: 'https://www.whoop.com/legal/privacy-policy/',
        features: ['Recovery tracking', 'Strain monitoring', 'Sleep analysis'],
      ),
    ];
  }

  /// Get user's connected integrations
  Future<List<AppIntegration>> getConnectedIntegrations() async {
    try {
      final String? data = await _getStorageData(_integrationsKey);
      if (data == null) return [];
      
      final List<dynamic> jsonList = json.decode(data);
      return jsonList.map((json) => AppIntegration.fromJson(json)).toList();
    } catch (e) {
      debugPrint('Error getting connected integrations: $e');
      return [];
    }
  }

  /// Connect to an integration
  Future<bool> connectIntegration(AppIntegration integration) async {
    try {
      // Simulate connection process
      await Future.delayed(const Duration(seconds: 2));
      
      // Update integration status
      final connectedIntegration = integration.copyWith(
        status: IntegrationStatus.connected(
          syncEnabled: true,
          twoWaySync: false,
          lastSync: DateTime.now(),
        ),
      );
      
      // Save to storage
      await _saveIntegration(connectedIntegration);
      
      // Log connection event
      await _logIntegrationEvent(
        integrationId: integration.id,
        type: 'connection',
        description: 'Successfully connected to ${integration.name}',
        success: true,
      );
      
      return true;
    } catch (e) {
      debugPrint('Error connecting to integration: $e');
      
      // Log error event
      await _logIntegrationEvent(
        integrationId: integration.id,
        type: 'connection_error',
        description: 'Failed to connect to ${integration.name}: $e',
        success: false,
        errorMessage: e.toString(),
      );
      
      return false;
    }
  }

  /// Disconnect from an integration
  Future<bool> disconnectIntegration(String integrationId) async {
    try {
      // Remove from storage
      await _removeIntegration(integrationId);
      
      // Log disconnection event
      await _logIntegrationEvent(
        integrationId: integrationId,
        type: 'disconnection',
        description: 'Disconnected from integration',
        success: true,
      );
      
      return true;
    } catch (e) {
      debugPrint('Error disconnecting from integration: $e');
      return false;
    }
  }

  /// Update integration permissions
  Future<bool> updatePermissions(
    String integrationId, 
    List<IntegrationPermission> permissions
  ) async {
    try {
      final integrations = await getConnectedIntegrations();
      final integrationIndex = integrations.indexWhere((i) => i.id == integrationId);
      
      if (integrationIndex == -1) return false;
      
      final updatedIntegration = integrations[integrationIndex].copyWith(
        permissions: permissions,
      );
      
      integrations[integrationIndex] = updatedIntegration;
      await _saveIntegrations(integrations);
      
      return true;
    } catch (e) {
      debugPrint('Error updating permissions: $e');
      return false;
    }
  }

  /// Get sync settings for an integration
  Future<IntegrationSyncSettings?> getSyncSettings(String integrationId) async {
    try {
      final String? data = await _getStorageData(_syncSettingsKey);
      if (data == null) return null;
      
      final Map<String, dynamic> settings = json.decode(data);
      final String? integrationSettings = settings[integrationId];
      
      if (integrationSettings == null) return null;
      
      return IntegrationSyncSettings.fromJson(json.decode(integrationSettings));
    } catch (e) {
      debugPrint('Error getting sync settings: $e');
      return null;
    }
  }

  /// Update sync settings for an integration
  Future<bool> updateSyncSettings(
    String integrationId, 
    IntegrationSyncSettings settings
  ) async {
    try {
      final String? data = await _getStorageData(_syncSettingsKey);
      final Map<String, dynamic> allSettings = data != null ? json.decode(data) : {};
      
      allSettings[integrationId] = json.encode(settings.toJson());
      await _saveStorageData(_syncSettingsKey, json.encode(allSettings));
      
      return true;
    } catch (e) {
      debugPrint('Error updating sync settings: $e');
      return false;
    }
  }

  /// Sync integration data
  Future<bool> syncIntegration(String integrationId) async {
    try {
      final integrations = await getConnectedIntegrations();
      final integration = integrations.firstWhere((i) => i.id == integrationId);
      
      if (integration.status is! IntegrationStatus) {
        return false;
      }
      
      // Simulate sync process
      await Future.delayed(const Duration(seconds: 3));
      
      // Update last sync time
      final updatedIntegration = integration.copyWith(
        status: IntegrationStatus.connected(
          syncEnabled: true,
          twoWaySync: false,
          lastSync: DateTime.now(),
        ),
      );
      
      await _saveIntegration(updatedIntegration);
      
      // Log sync event
      await _logIntegrationEvent(
        integrationId: integrationId,
        type: 'sync',
        description: 'Successfully synced integration data',
        success: true,
      );
      
      return true;
    } catch (e) {
      debugPrint('Error syncing integration: $e');
      
      // Log error event
      await _logIntegrationEvent(
        integrationId: integrationId,
        type: 'sync_error',
        description: 'Failed to sync integration: $e',
        success: false,
        errorMessage: e.toString(),
      );
      
      return false;
    }
  }

  /// Get integration analytics
  Future<IntegrationAnalytics?> getAnalytics(String integrationId) async {
    try {
      final String? data = await _getStorageData(_analyticsKey);
      if (data == null) return null;
      
      final Map<String, dynamic> analytics = json.decode(data);
      final String? integrationAnalytics = analytics[integrationId];
      
      if (integrationAnalytics == null) return null;
      
      return IntegrationAnalytics.fromJson(json.decode(integrationAnalytics));
    } catch (e) {
      debugPrint('Error getting analytics: $e');
      return null;
    }
  }

  /// Get integration events
  Future<List<IntegrationEvent>> getEvents(String integrationId) async {
    try {
      final String? data = await _getStorageData(_eventsKey);
      if (data == null) return [];
      
      final List<dynamic> allEvents = json.decode(data);
      return allEvents
          .where((event) => event['integrationId'] == integrationId)
          .map((event) => IntegrationEvent.fromJson(event))
          .toList();
    } catch (e) {
      debugPrint('Error getting events: $e');
      return [];
    }
  }

  /// Check if integration is supported on current platform
  bool isIntegrationSupported(AppIntegration integration) {
    // Platform-specific checks
    if (integration.id == 'apple_health' && defaultTargetPlatform != TargetPlatform.iOS) {
      return false;
    }
    
    return integration.available;
  }

  /// Get integration categories
  List<IntegrationCategory> getIntegrationCategories() {
    return IntegrationCategories.all;
  }

  // Private helper methods

  Future<void> _saveIntegration(AppIntegration integration) async {
    final integrations = await getConnectedIntegrations();
    final existingIndex = integrations.indexWhere((i) => i.id == integration.id);
    
    if (existingIndex != -1) {
      integrations[existingIndex] = integration;
    } else {
      integrations.add(integration);
    }
    
    await _saveIntegrations(integrations);
  }

  Future<void> _removeIntegration(String integrationId) async {
    final integrations = await getConnectedIntegrations();
    integrations.removeWhere((i) => i.id == integrationId);
    await _saveIntegrations(integrations);
  }

  Future<void> _saveIntegrations(List<AppIntegration> integrations) async {
    final String data = json.encode(integrations.map((i) => i.toJson()).toList());
    await _saveStorageData(_integrationsKey, data);
  }

  Future<void> _logIntegrationEvent({
    required String integrationId,
    required String type,
    required String description,
    required bool success,
    String? errorMessage,
    Map<String, dynamic>? data,
  }) async {
    try {
      final String? existingData = await _getStorageData(_eventsKey);
      final List<dynamic> events = existingData != null ? json.decode(existingData) : [];
      
      final event = IntegrationEvent(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        integrationId: integrationId,
        type: type,
        timestamp: DateTime.now(),
        description: description,
        success: success,
        errorMessage: errorMessage,
        data: data,
      );
      
      events.add(event.toJson());
      
      // Keep only last 100 events per integration
      final filteredEvents = events.where((e) => e['integrationId'] != integrationId).toList();
      filteredEvents.addAll(events.where((e) => e['integrationId'] == integrationId).take(100));
      
      await _saveStorageData(_eventsKey, json.encode(filteredEvents));
    } catch (e) {
      debugPrint('Error logging integration event: $e');
    }
  }

  // Storage methods (placeholder - would use actual storage in real app)
  Future<String?> _getStorageData(String key) async {
    // Placeholder implementation
    return '';
  }

  Future<void> _saveStorageData(String key, String data) async {
    // Placeholder implementation
  }
}
