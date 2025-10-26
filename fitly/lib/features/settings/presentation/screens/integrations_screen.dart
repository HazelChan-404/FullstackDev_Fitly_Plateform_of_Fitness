import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/integration_provider.dart';
import '../widgets/shared/settings_card.dart';
import '../../data/models/integration_model.dart';

/// Integrations & Connected Apps screen
class IntegrationsScreen extends ConsumerStatefulWidget {
  const IntegrationsScreen({super.key});

  @override
  ConsumerState<IntegrationsScreen> createState() => _IntegrationsScreenState();
}

class _IntegrationsScreenState extends ConsumerState<IntegrationsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(integrationCategoriesProvider);
    final connectedCount = ref.watch(connectedCountProvider);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Integrations & Connected Apps'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: [
            for (final category in categories)
              Tab(
                text: category.name,
                icon: Icon(_getIconDataForIconName(category.icon)),
              ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.read(integrationNotifierProvider.notifier).refresh();
            },
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildCategoryView(context, IntegrationCategories.health),
          _buildCategoryView(context, IntegrationCategories.social),
          _buildCategoryView(context, IntegrationCategories.wearable),
          _buildCategoryView(context, IntegrationCategories.productivity),
          _buildCategoryView(context, IntegrationCategories.music),
        ],
      ),
    );
  }

  Widget _buildCategoryView(BuildContext context, IntegrationCategory category) {
    final integrationsAsync = ref.watch(integrationsByCategoryProvider);
    
    final categorized = integrationsAsync.value ?? {};
    final categoryIntegrations = categorized[category.id] ?? [];
    
    if (categoryIntegrations.isEmpty) {
      return _buildEmptyCategoryView(context, category);
    }
    
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  category.name,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  category.description,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final integration = categoryIntegrations[index];
              return _buildIntegrationCard(context, integration);
            },
            childCount: categoryIntegrations.length,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyCategoryView(BuildContext context, IntegrationCategory category) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _getIconDataForIconName(category.icon),
              size: 64,
              color: Theme.of(context).colorScheme.outline,
            ),
            const SizedBox(height: 16),
            Text(
              'No ${category.name.toLowerCase()} integrations available',
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Check back later for new integrations in this category.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIntegrationCard(BuildContext context, AppIntegration integration) {
    final statusAsync = ref.watch(integrationConnectionStatusProvider(integration.id));
    
    return statusAsync.when(
      data: (status) => SettingsCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Integration icon
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: integration.isComingSoon 
                        ? Colors.grey 
                        : Theme.of(context).colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _getIconDataForIconName(integration.icon),
                    color: integration.isComingSoon 
                        ? Colors.white54 
                        : Theme.of(context).colorScheme.onPrimaryContainer,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                
                // Integration info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              integration.name,
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          if (integration.premium)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.amber,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                'PRO',
                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          if (integration.isComingSoon)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.blue,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                'SOON',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        integration.description,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 12),
            
            // Status indicator
            _buildStatusIndicator(context, status),
            
            const SizedBox(height: 12),
            
            // Features list
            if (integration.features.isNotEmpty) ...[
              Text(
                'Features:',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 4),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: integration.features.map((feature) => Chip(
                  label: Text(
                    feature,
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                  )).toList(),
              ),
            ],
            
            const SizedBox(height: 16),
            
            // Action buttons
            Row(
              children: [
                Expanded(
                  child: _buildActionButton(context, integration, status),
                ),
                const SizedBox(width: 12),
                if (integration.privacyPolicyUrl.isNotEmpty)
                  OutlinedButton(
                    onPressed: () => _launchUrl(integration.privacyPolicyUrl),
                    child: const Text('Privacy'),
                  ),
                const SizedBox(width: 8),
                if (integration.supportUrl.isNotEmpty)
                  OutlinedButton(
                    onPressed: () => _launchUrl(integration.supportUrl),
                    child: const Text('Support'),
                  ),
              ],
            ),
          ],
        ),
      ),
      loading: () => SettingsCard(
        child: _buildSkeletonCard(context),
      ),
      error: (_, __) => SettingsCard(
        child: Center(
          child: Text(
            'Failed to load status',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      ),
    );
  }

  Widget _buildStatusIndicator(BuildContext context, IntegrationStatus status) {
    Color statusColor;
    String statusText;
    IconData statusIcon;
    
    switch (status) {
      case IntegrationStatus.connected():
        statusColor = Colors.green;
        statusText = 'Connected';
        statusIcon = Icons.check_circle;
        break;
      case IntegrationStatus.connecting():
        statusColor = Colors.orange;
        statusText = 'Connecting...';
        statusIcon = Icons.sync;
        break;
      case IntegrationStatus.error():
        statusColor = Colors.red;
        statusText = 'Connection Error';
        statusIcon = Icons.error;
        break;
      case IntegrationStatus.notConnected():
      default:
        statusColor = Colors.grey;
        statusText = 'Not Connected';
        statusIcon = Icons.link_off;
        break;
    }
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: statusColor.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(statusIcon, size: 16, color: statusColor),
          const SizedBox(width: 8),
          Text(
            statusText,
            style: TextStyle(
              color: statusColor,
              fontWeight: FontWeight.w500,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(BuildContext context, AppIntegration integration, IntegrationStatus status) {
    if (integration.isComingSoon) {
      return ElevatedButton(
        onPressed: null,
        child: Text(integration.comingSoonText),
      );
    }
    
    switch (status) {
      case IntegrationStatus.connected():
        return ElevatedButton.icon(
          onPressed: () => _showIntegrationDetails(context, integration),
          icon: const Icon(Icons.settings),
          label: const Text('Configure'),
        );
      case IntegrationStatus.connecting():
        return ElevatedButton.icon(
          onPressed: null,
          icon: const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          label: const Text('Connecting...'),
        );
      case IntegrationStatus.error():
        return ElevatedButton.icon(
          onPressed: () => _retryConnection(context, integration),
          icon: const Icon(Icons.refresh),
          label: const Text('Retry'),
        );
      case IntegrationStatus.notConnected():
      default:
        return ElevatedButton.icon(
          onPressed: () => _connectToIntegration(context, integration),
          icon: const Icon(Icons.link),
          label: const Text('Connect'),
        );
    }
  }

  Widget _buildSkeletonCard(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceVariant,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    height: 16,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceVariant,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    width: 100,
                    height: 12,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceVariant,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          height: 32,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceVariant,
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ],
    );
  }

  Future<void> _connectToIntegration(BuildContext context, AppIntegration integration) async {
    if (integration.permissions.isNotEmpty) {
      final granted = await _showPermissionsDialog(context, integration);
      if (!granted) return;
    }
    
    final notifier = ref.read(integrationNotifierProvider.notifier);
    final success = await notifier.connectIntegration(integration);
    
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Successfully connected to ${integration.name}'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to connect to ${integration.name}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _retryConnection(BuildContext context, AppIntegration integration) async {
    await _connectToIntegration(context, integration);
  }

  Future<void> _showIntegrationDetails(BuildContext context, AppIntegration integration) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => _buildIntegrationDetailsSheet(context, integration),
    );
  }

  Future<bool> _showPermissionsDialog(BuildContext context, AppIntegration integration) async {
    bool allGranted = true;
    final List<IntegrationPermission> updatedPermissions = [];
    
    for (final permission in integration.permissions) {
      final shouldGrant = !permission.required;
      final granted = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('${integration.name} Permissions'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                permission.description,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              if (permission.details != null) ...[
                const SizedBox(height: 8),
                Text(
                  permission.details!,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
          actions: [
            if (!permission.required)
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Deny'),
              ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Allow'),
            ),
          ],
        ),
      );
      
      updatedPermissions.add(permission.copyWith(granted: granted));
      if (permission.required && !granted) allGranted = false;
    }
    
    if (allGranted) {
      final notifier = ref.read(integrationNotifierProvider.notifier);
      await notifier.updatePermissions(integration.id, updatedPermissions);
    }
    
    return allGranted;
  }

  Widget _buildIntegrationDetailsSheet(BuildContext context, AppIntegration integration) {
    return DraggableScrollableSheet(
      minChildSize: 0.5,
      maxChildSize: 0.9,
      initialChildSize: 0.7,
      builder: (context, scrollController) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: Theme.of(context).colorScheme.outline,
                    width: 1,
                  ),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      _getIconDataForIconName(integration.icon),
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          integration.name,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        Text(
                          integration.description,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            
            // Content
            Expanded(
              child: ListView(
                controller: scrollController,
                padding: const EdgeInsets.all(16),
                children: [
                  // Sync Settings
                  _buildSyncSettingsSection(context, integration),
                  
                  const SizedBox(height: 16),
                  
                  // Permissions
                  _buildPermissionsSection(context, integration),
                  
                  const SizedBox(height: 16),
                  
                  // Analytics
                  _buildAnalyticsSection(context, integration),
                  
                  const SizedBox(height: 16),
                  
                  // Actions
                  _buildActionsSection(context, integration),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSyncSettingsSection(BuildContext context, AppIntegration integration) {
    return SettingsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Sync Settings',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          SwitchListTile(
            title: const Text('Auto Sync'),
            subtitle: const Text('Automatically sync data'),
            value: true, // TODO: Get from sync settings
            onChanged: (value) {
              // TODO: Update sync settings
            },
          ),
          SwitchListTile(
            title: const Text('Sync Over WiFi Only'),
            subtitle: const Text('Only sync when connected to WiFi'),
            value: true, // TODO: Get from sync settings
            onChanged: (value) {
              // TODO: Update sync settings
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPermissionsSection(BuildContext context, AppIntegration integration) {
    return SettingsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Permissions',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          for (final permission in integration.permissions)
            ListTile(
              leading: Icon(
                permission.granted ? Icons.check_circle : Icons.radio_button_unchecked,
                color: permission.granted ? Colors.green : Colors.grey,
              ),
              title: Text(permission.name),
              subtitle: Text(permission.description),
              trailing: permission.required
                  ? Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'Required',
                        style: TextStyle(
                          color: Colors.red,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    )
                  : TextButton(
                      onPressed: () {
                        // TODO: Toggle permission
                      },
                      child: Text(permission.granted ? 'Remove' : 'Grant'),
                    ),
            ),
        ],
      ),
    );
  }

  Widget _buildAnalyticsSection(BuildContext context, AppIntegration integration) {
    return SettingsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Analytics',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          ListTile(
            leading: const Icon(Icons.sync),
            title: const Text('Last Sync'),
            subtitle: Text('2 hours ago'), // TODO: Get from analytics
          ),
          ListTile(
            leading: const Icon(Icons.data_usage),
            title: const Text('Data Synced'),
            subtitle: Text('1,234 items'), // TODO: Get from analytics
          ),
          ListTile(
            leading: const Icon(Icons.history),
            title: const Text('Sync History'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              // TODO: Show sync history
            },
          ),
        ],
      ),
    );
  }

  Widget _buildActionsSection(BuildContext context, AppIntegration integration) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Actions',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () async {
                  final success = await ref
                      .read(integrationNotifierProvider.notifier)
                      .syncIntegration(integration.id);
                  
                  if (success) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Sync completed successfully')),
                    );
                  }
                },
                icon: const Icon(Icons.sync),
                label: const Text('Sync Now'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () async {
                  final success = await ref
                      .read(integrationNotifierProvider.notifier)
                      .disconnectIntegration(integration.id);
                  
                  if (success) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Disconnected from ${integration.name}')),
                    );
                  }
                },
                icon: const Icon(Icons.link_off),
                label: const Text('Disconnect'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  IconData _getIconDataForIconName(String iconName) {
    switch (iconName) {
      case 'favorite':
        return Icons.favorite;
      case 'share':
        return Icons.share;
      case 'watch':
        return Icons.watch;
      case 'calendar_today':
        return Icons.calendar_today;
      case 'music_note':
        return Icons.music_note;
      case 'apple':
        return Icons.apple;
      case 'fitness_center':
        return Icons.fitness_center;
      case 'facebook':
        return Icons.facebook;
      case 'camera_alt':
        return Icons.camera_alt;
      case 'directions_bike':
        return Icons.directions_bike;
      default:
        return Icons.apps;
    }
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }
}
