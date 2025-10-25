import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/integration_model.dart';
import '../../data/services/integration_service.dart';

/// Provider for available integrations
final availableIntegrationsProvider = FutureProvider<List<AppIntegration>>((ref) async {
  final service = IntegrationService();
  return await service.getAvailableIntegrations();
});

/// Provider for connected integrations
final connectedIntegrationsProvider = FutureProvider<List<AppIntegration>>((ref) async {
  final service = IntegrationService();
  return await service.getConnectedIntegrations();
});

/// Provider for integrations by category
final integrationsByCategoryProvider = Provider<Map<String, List<AppIntegration>>>((ref) {
  final availableAsync = ref.watch(availableIntegrationsProvider);
  
  final Map<String, List<AppIntegration>> categorized = {};
  
  // Initialize categories
  for (final category in IntegrationCategories.all) {
    categorized[category.id] = [];
  }
  
  // Add available integrations to categories
  final available = availableAsync.value ?? [];
  for (final integration in available) {
    if (!categorized.containsKey(integration.category.id)) {
      categorized[integration.category.id] = [];
    }
    categorized[integration.category.id]!.add(integration);
  }
  
  return categorized;
});

/// Provider for integration categories
final integrationCategoriesProvider = Provider<List<IntegrationCategory>>((ref) {
  return IntegrationCategories.all;
});

/// Notifier for managing integration operations
class IntegrationNotifier extends StateNotifier<AsyncValue<List<AppIntegration>>> {
  final IntegrationService _service;
  
  IntegrationNotifier(this._service) : super(const AsyncValue.loading()) {
    _loadIntegrations();
  }
  
  /// Load all integrations
  Future<void> _loadIntegrations() async {
    state = const AsyncValue.loading();
    
    try {
      final integrations = await _service.getConnectedIntegrations();
      state = AsyncValue.data(integrations);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }
  
  /// Connect to an integration
  Future<bool> connectIntegration(AppIntegration integration) async {
    try {
      // Show loading state
      final currentList = state.valueOrNull ?? [];
      final updatedList = [...currentList];
      
      // Add connecting integration to list
      final connectingIntegration = integration.copyWith(
        status: IntegrationStatus.connecting(),
      );
      
      final existingIndex = updatedList.indexWhere((i) => i.id == integration.id);
      if (existingIndex != -1) {
        updatedList[existingIndex] = connectingIntegration;
      } else {
        updatedList.add(connectingIntegration);
      }
      
      state = AsyncValue.data(updatedList);
      
      // Attempt connection
      final success = await _service.connectIntegration(integration);
      
      // Reload integrations to get updated state
      await _loadIntegrations();
      
      return success;
    } catch (error) {
      state = AsyncValue.error(error, StackTrace.current);
      return false;
    }
  }
  
  /// Disconnect from an integration
  Future<bool> disconnectIntegration(String integrationId) async {
    try {
      final success = await _service.disconnectIntegration(integrationId);
      
      if (success) {
        await _loadIntegrations();
      }
      
      return success;
    } catch (error) {
      state = AsyncValue.error(error, StackTrace.current);
      return false;
    }
  }
  
  /// Sync integration data
  Future<bool> syncIntegration(String integrationId) async {
    try {
      // Update integration to syncing state
      final currentList = state.valueOrNull ?? [];
      final updatedList = currentList.map((integration) {
        if (integration.id == integrationId) {
          return integration.copyWith(status: IntegrationStatus.connecting());
        }
        return integration;
      }).toList();
      
      state = AsyncValue.data(updatedList);
      
      // Perform sync
      final success = await _service.syncIntegration(integrationId);
      
      // Reload to get updated state
      await _loadIntegrations();
      
      return success;
    } catch (error) {
      state = AsyncValue.error(error, StackTrace.current);
      return false;
    }
  }
  
  /// Update integration permissions
  Future<bool> updatePermissions(
    String integrationId, 
    List<IntegrationPermission> permissions
  ) async {
    try {
      final success = await _service.updatePermissions(integrationId, permissions);
      
      if (success) {
        await _loadIntegrations();
      }
      
      return success;
    } catch (error) {
      state = AsyncValue.error(error, StackTrace.current);
      return false;
    }
  }
  
  /// Refresh integrations list
  Future<void> refresh() async {
    await _loadIntegrations();
  }
}

/// Provider for integration notifier
final integrationNotifierProvider = StateNotifierProvider<IntegrationNotifier, AsyncValue<List<AppIntegration>>>((ref) {
  final service = IntegrationService();
  return IntegrationNotifier(service);
});

/// Provider for specific integration
final integrationProvider = Provider.family<AppIntegration?, String>((ref, integrationId) {
  final integrationsAsync = ref.watch(connectedIntegrationsProvider);
  
  return integrationsAsync.when(
    data: (integrations) {
      try {
        return integrations.firstWhere((i) => i.id == integrationId);
      } catch (e) {
        return null;
      }
    },
    loading: () => null,
    error: (_, __) => null,
  );
});

/// Provider for integration sync settings
final integrationSyncSettingsProvider = FutureProvider.family<IntegrationSyncSettings?, String>((ref, integrationId) async {
  final service = IntegrationService();
  return await service.getSyncSettings(integrationId);
});

/// Notifier for managing sync settings
class SyncSettingsNotifier extends StateNotifier<AsyncValue<IntegrationSyncSettings?>> {
  final IntegrationService _service;
  final String integrationId;
  
  SyncSettingsNotifier(this._service, this.integrationId) : super(const AsyncValue.loading()) {
    _loadSettings();
  }
  
  /// Load sync settings
  Future<void> _loadSettings() async {
    state = const AsyncValue.loading();
    
    try {
      final settings = await _service.getSyncSettings(integrationId);
      state = AsyncValue.data(settings);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }
  
  /// Update sync settings
  Future<bool> updateSettings(IntegrationSyncSettings settings) async {
    try {
      state = const AsyncValue.loading();
      
      final success = await _service.updateSyncSettings(integrationId, settings);
      
      if (success) {
        state = AsyncValue.data(settings);
      } else {
        state = AsyncValue.error('Failed to update settings', StackTrace.current);
      }
      
      return success;
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
      return false;
    }
  }
}

/// Provider for sync settings notifier
final syncSettingsNotifierProvider = StateNotifierProvider.family<SyncSettingsNotifier, AsyncValue<IntegrationSyncSettings?>, String>((ref, integrationId) {
  final service = IntegrationService();
  return SyncSettingsNotifier(service, integrationId);
});

/// Provider for integration analytics
final integrationAnalyticsProvider = FutureProvider.family<IntegrationAnalytics?, String>((ref, integrationId) async {
  final service = IntegrationService();
  return await service.getAnalytics(integrationId);
});

/// Provider for integration events
final integrationEventsProvider = FutureProvider.family<List<IntegrationEvent>, String>((ref, integrationId) async {
  final service = IntegrationService();
  return await service.getEvents(integrationId);
});

/// Provider for integration connection status
final integrationConnectionStatusProvider = Provider.family<IntegrationStatus, String>((ref, integrationId) {
  final integrationAsync = ref.watch(integrationProvider(integrationId));
  
  return integrationAsync.when(
    data: (integration) => integration?.status ?? IntegrationStatus.notConnected(),
    loading: () => IntegrationStatus.connecting(),
    error: (_, __) => IntegrationStatus.error(errorMessage: 'Failed to load integration'),
  );
});

/// Provider for supported integrations (platform-filtered)
final supportedIntegrationsProvider = Provider<List<AppIntegration>>((ref) {
  final availableAsync = ref.watch(availableIntegrationsProvider);
  final service = IntegrationService();
  
  return availableAsync.when(
    data: (integrations) => integrations
        .where((integration) => service.isIntegrationSupported(integration))
        .toList(),
    loading: () => [],
    error: (_, __) => [],
  );
});

/// Provider for integrations count by category
final integrationCountProvider = Provider<Map<String, int>>((ref) {
  final categorizedAsync = ref.watch(integrationsByCategoryProvider);
  
  final Map<String, int> counts = {};
  
  categorizedAsync.when(
    data: (categorized) {
      for (final entry in categorized.entries) {
        counts[entry.key] = entry.value.length;
      }
    },
    loading: () => {},
    error: (_, __) => {},
  );
  
  return counts;
});

/// Provider for connected integrations count
final connectedCountProvider = Provider<int>((ref) {
  final connectedAsync = ref.watch(connectedIntegrationsProvider);
  
  return connectedAsync.when(
    data: (integrations) => integrations.length,
    loading: () => 0,
    error: (_, __) => 0,
  );
});

/// Provider for social media integrations
final socialIntegrationsProvider = Provider<List<AppIntegration>>((ref) {
  final availableAsync = ref.watch(availableIntegrationsProvider);
  
  return availableAsync.when(
    data: (integrations) => integrations
        .where((integration) => integration.category.id == 'social')
        .toList(),
    loading: () => [],
    error: (_, __) => [],
  );
});

/// Provider for health integrations
final healthIntegrationsProvider = Provider<List<AppIntegration>>((ref) {
  final availableAsync = ref.watch(availableIntegrationsProvider);
  
  return availableAsync.when(
    data: (integrations) => integrations
        .where((integration) => integration.category.id == 'health')
        .toList(),
    loading: () => [],
    error: (_, __) => [],
  );
});

/// Provider for wearable integrations
final wearableIntegrationsProvider = Provider<List<AppIntegration>>((ref) {
  final availableAsync = ref.watch(availableIntegrationsProvider);
  
  return availableAsync.when(
    data: (integrations) => integrations
        .where((integration) => integration.category.id == 'wearable')
        .toList(),
    loading: () => [],
    error: (_, __) => [],
  );
});
