import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/cloud_backup_provider.dart' as providers;
import '../../data/models/cloud_backup_model.dart';
import '../../data/services/cloud_backup_service.dart';
import '../../../../themes/app_colors.dart';

class CloudBackupScreen extends ConsumerStatefulWidget {
  const CloudBackupScreen({super.key});

  @override
  ConsumerState<CloudBackupScreen> createState() => _CloudBackupScreenState();
}

class _CloudBackupScreenState extends ConsumerState<CloudBackupScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(cloudBackupProvider.notifier).initialize();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(cloudBackupProvider);
    final provider = ref.read(cloudBackupProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cloud Backup'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.cloud_upload), text: 'Backup'),
            Tab(icon: Icon(Icons.history), text: 'History'),
            Tab(icon: Icon(Icons.settings), text: 'Settings'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: state.isAnyOperationInProgress ? null : () {
              provider.refreshData();
            },
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildBackupTab(state, provider),
          _buildHistoryTab(state, provider),
          _buildSettingsTab(state, provider),
        ],
      ),
    );
  }

  Widget _buildBackupTab(CloudBackupState state, providers.CloudBackupProvider provider) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildComingSoonBanner(),
          const SizedBox(height: 16),
          _buildBackupStatusCard(state, provider),
          const SizedBox(height: 16),
          _buildBackupActions(state, provider),
          const SizedBox(height: 16),
          _buildRestoreSection(state, provider),
        ],
      ),
    );
  }

  Widget _buildHistoryTab(CloudBackupState state, providers.CloudBackupProvider provider) {
    return Column(
      children: [
        _buildComingSoonBanner(),
        Expanded(
          child: state.backupHistory?.isEmpty ?? true
              ? _buildEmptyHistory()
              : _buildBackupHistory(state, provider),
        ),
      ],
    );
  }

  Widget _buildSettingsTab(CloudBackupState state, providers.CloudBackupProvider provider) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildComingSoonBanner(),
          const SizedBox(height: 16),
          _buildProviderSelection(state, provider),
          const SizedBox(height: 16),
          _buildBackupFrequency(state, provider),
          const SizedBox(height: 16),
          _buildDataCategories(state, provider),
          const SizedBox(height: 16),
          _buildSecuritySettings(state, provider),
          const SizedBox(height: 16),
          _buildConnectionTest(state, provider),
        ],
      ),
    );
  }

  Widget _buildComingSoonBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.primary.withOpacity(0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.schedule, color: Colors.white, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Coming Soon',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Cloud backup functionality will be available in next update. You can explore the interface and features now.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackupStatusCard(CloudBackupState state, providers.CloudBackupProvider provider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  state.isBackupEnabled ? Icons.cloud_done : Icons.cloud_off,
                  color: state.isBackupEnabled ? AppColors.success : AppColors.error,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        state.isBackupEnabled ? 'Backup Enabled' : 'Backup Disabled',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        state.operationStatusText,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: state.isBackupEnabled,
                  onChanged: state.isAnyOperationInProgress ? null : (value) {
                    provider.toggleAutomaticBackup();
                  },
                ),
              ],
            ),
            if (state.isBackupInProgress) ...[
              const SizedBox(height: 16),
              LinearProgressIndicator(
                value: state.backupProgressPercentage,
                backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
                valueColor: AlwaysStoppedAnimation(AppColors.primary),
              ),
              const SizedBox(height: 8),
              Text(
                '${(state.backupProgressPercentage * 100).toInt()}% - ${state.currentOperationText}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    'Last Backup',
                    state.formattedLastBackup,
                    Icons.history,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    'Next Backup',
                    state.formattedNextBackup,
                    Icons.schedule,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: AppColors.primary),
              const SizedBox(width: 4),
              Text(
                title,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackupActions(CloudBackupState state, providers.CloudBackupProvider provider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Backup Actions',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: state.isAnyOperationInProgress ? null : () {
                  _showBackupDialog(provider);
                },
                icon: const Icon(Icons.backup),
                label: Text(state.isBackupInProgress ? 'Backup in Progress...' : 'Start Manual Backup'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: state.isAnyOperationInProgress ? null : () {
                  _showRestoreDialog(provider);
                },
                icon: const Icon(Icons.restore),
                label: const Text('Restore from Backup'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRestoreSection(CloudBackupState state, providers.CloudBackupProvider provider) {
    if (!state.isRestoreInProgress) return const SizedBox.shrink();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.restore, color: AppColors.primary),
                const SizedBox(width: 8),
                Text(
                  'Restoring Backup',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            LinearProgressIndicator(
              value: state.restoreProgressPercentage,
              backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
              valueColor: AlwaysStoppedAnimation(AppColors.primary),
            ),
            const SizedBox(height: 8),
            Text(
              '${(state.restoreProgressPercentage * 100).toInt()}% - ${state.currentOperationText}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  provider.cancelRestore();
                },
                child: const Text('Cancel Restore'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyHistory() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.history,
            size: 64,
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3),
          ),
          const SizedBox(height: 16),
          Text(
            'No Backup History',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Your backup history will appear here once you start creating backups.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildBackupHistory(CloudBackupState state, providers.CloudBackupProvider provider) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: state.backupHistory?.length ?? 0,
      itemBuilder: (context, index) {
        final backup = state.backupHistory![index];
        return _buildBackupHistoryItem(backup, provider);
      },
    );
  }

  Widget _buildBackupHistoryItem(CloudBackupEntry backup, providers.CloudBackupProvider provider) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: backup.isSuccessful ? AppColors.success : AppColors.error,
          child: Icon(
            backup.isSuccessful ? Icons.check : Icons.close,
            color: Colors.white,
            size: 20,
          ),
        ),
        title: Text(
          backup.fileName,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Created: ${_formatDateTime(backup.createdAt)}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (backup.completedAt != null)
              Text(
                'Completed: ${_formatDateTime(backup.completedAt!)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            Text(
              'Size: ${_formatFileSize(backup.sizeBytes)}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            switch (value) {
              case 'restore':
                _showRestoreDialog(provider, backupId: backup.id);
                break;
              case 'delete':
                _showDeleteBackupDialog(backup, provider);
                break;
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'restore',
              child: Row(
                children: [
                  Icon(Icons.restore, size: 16),
                  SizedBox(width: 8),
                  Text('Restore'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete, size: 16, color: Colors.red),
                  SizedBox(width: 8),
                  Text('Delete', style: TextStyle(color: Colors.red)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProviderSelection(CloudBackupState state, providers.CloudBackupProvider provider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Cloud Provider',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            if (state.availableProviders?.isNotEmpty ?? false)
              DropdownButtonFormField<String>(
                value: state.currentProvider?.id,
                decoration: const InputDecoration(
                  labelText: 'Select Provider',
                  border: OutlineInputBorder(),
                ),
                items: state.availableProviders!.map((provider) {
                  return DropdownMenuItem(
                    value: provider.id,
                    child: Row(
                      children: [
                        Icon(
                          _getProviderIcon(provider.id),
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                provider.name,
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                              if (!provider.isAvailable)
                                Text(
                                  'Coming Soon',
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        if (provider.isPremium)
                          Icon(Icons.star, color: Colors.amber, size: 16),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: state.isAnyOperationInProgress ? null : (value) {
                  if (value != null) {
                    provider.selectProvider(value);
                  }
                },
              ),
            if (state.currentProvider != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      state.currentProvider!.description,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        if (state.currentProvider!.maxStorageGB > 0)
                          Text(
                            'Storage: ${state.currentProvider!.currentStorageGB}/${state.currentProvider!.maxStorageGB} GB',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        const Spacer(),
                        if (state.currentProvider!.supportsEncryption)
                          Icon(Icons.lock, size: 16, color: AppColors.success),
                        const SizedBox(width: 4),
                        if (state.currentProvider!.supportsCompression)
                          Icon(Icons.compress, size: 16, color: AppColors.success),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBackupFrequency(CloudBackupState state, providers.CloudBackupProvider provider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Backup Frequency',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<CloudBackupFrequency>(
              value: state.currentConfig?.frequency,
              decoration: const InputDecoration(
                labelText: 'Frequency',
                border: OutlineInputBorder(),
              ),
              items: CloudBackupFrequency.values.map((frequency) {
                return DropdownMenuItem(
                  value: frequency,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        frequency.displayName,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        frequency.description,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                );
              }).toList(),
              onChanged: state.isAnyOperationInProgress ? null : (value) {
                if (value != null) {
                  provider.updateFrequency(value);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDataCategories(CloudBackupState state, providers.CloudBackupProvider provider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Data Categories',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            CheckboxListTile(
              title: const Text('Workout Data'),
              subtitle: const Text('Exercises, sets, reps, and workout history'),
              value: state.currentConfig?.includeWorkouts ?? false,
              onChanged: state.isAnyOperationInProgress ? null : (value) {
                // Toggle workout data category
              },
            ),
            CheckboxListTile(
              title: const Text('Personal Records'),
              subtitle: const Text('Personal bests and achievements'),
              value: state.currentConfig?.includeMeasurements ?? false,
              onChanged: state.isAnyOperationInProgress ? null : (value) {
                // Toggle personal records category
              },
            ),
            CheckboxListTile(
              title: const Text('Settings'),
              subtitle: const Text('App preferences and configurations'),
              value: false, // TODO: Implement settings category
              onChanged: state.isAnyOperationInProgress ? null : (value) {
                // Toggle settings category
              },
            ),
            CheckboxListTile(
              title: const Text('User Profile'),
              subtitle: const Text('Profile information and preferences'),
              value: state.currentConfig?.includeUserProfile ?? false,
              onChanged: state.isAnyOperationInProgress ? null : (value) {
                // Toggle user profile category
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSecuritySettings(CloudBackupState state, providers.CloudBackupProvider provider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Security Settings',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('Encrypt Backups'),
              subtitle: const Text('Protect your data with encryption'),
              value: state.currentConfig?.encryptBackups ?? false,
              onChanged: state.isAnyOperationInProgress ? null : (value) {
                // Toggle encryption
              },
            ),
            SwitchListTile(
              title: const Text('Compress Backups'),
              subtitle: const Text('Reduce backup file size'),
              value: state.currentConfig?.compressBackups ?? false,
              onChanged: state.isAnyOperationInProgress ? null : (value) {
                // Toggle compression
              },
            ),
            ListTile(
              title: const Text('Retention Days'),
              subtitle: Text('Keep backups for ${state.currentConfig?.retentionDays ?? 30} days'),
              trailing: const Icon(Icons.chevron_right),
              onTap: state.isAnyOperationInProgress ? null : () {
                _showRetentionDaysDialog(provider);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConnectionTest(CloudBackupState state, providers.CloudBackupProvider provider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Connection Test',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            if (state.connectionTestResult != null) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: state.connectionTestResult!.isConnected
                      ? AppColors.success.withOpacity(0.1)
                      : AppColors.error.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          state.connectionTestResult!.isConnected
                              ? Icons.check_circle
                              : Icons.error,
                          color: state.connectionTestResult!.isConnected
                              ? AppColors.success
                              : AppColors.error,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          state.connectionTestStatus,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: state.connectionTestResult!.isConnected
                                ? AppColors.success
                                : AppColors.error,
                          ),
                        ),
                      ],
                    ),
                    if (state.connectionTestResult!.isConnected) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Quality: ${state.connectionQuality}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      Text(
                        'Latency: ${state.connectionTestResult!.formattedLatency}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      Text(
                        'Upload: ${state.connectionTestResult!.formattedUploadSpeed}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      Text(
                        'Download: ${state.connectionTestResult!.formattedDownloadSpeed}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ] else ...[
                      const SizedBox(height: 8),
                      Text(
                        state.connectionTestResult!.errorMessage ?? 'Connection failed',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.error,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: state.isTestingConnection || state.isAnyOperationInProgress ? null : () {
                  provider.testConnection();
                },
                icon: state.isTestingConnection
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.network_check),
                label: Text(state.isTestingConnection ? 'Testing...' : 'Test Connection'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showBackupDialog(providers.CloudBackupProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Start Backup'),
        content: const Text(
          'This will create a backup of your selected data categories and upload it to cloud. The process may take a few minutes.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              provider.startManualBackup().listen(null);
            },
            child: const Text('Start Backup'),
          ),
        ],
      ),
    );
  }

  void _showRestoreDialog(providers.CloudBackupProvider provider, {String? backupId}) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Restore from Backup'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Restoring from backup will replace your current data. This action cannot be undone.',
            ),
            const SizedBox(height: 16),
            const Text(
              'Choose restore options:',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            CheckboxListTile(
              title: const Text('Overwrite existing data'),
              subtitle: const Text('Replace current data with backup data'),
              value: false,
              onChanged: (value) {
                // Handle checkbox change
              },
            ),
            CheckboxListTile(
              title: const Text('Restore settings'),
              subtitle: const Text('Include app settings in restore'),
              value: true,
              onChanged: (value) {
                // Handle checkbox change
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              final restoreConfig = CloudBackupRestoreConfig(
                backupId: backupId ?? 'latest',
                overwriteExisting: true,
              );
              provider.restoreFromBackup(restoreConfig).listen(null);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            child: const Text('Restore'),
          ),
        ],
      ),
    );
  }

  void _showDeleteBackupDialog(CloudBackupEntry backup, providers.CloudBackupProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Backup'),
        content: Text(
          'Are you sure you want to delete "${backup.fileName}"? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              provider.deleteBackup(backup.id);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showRetentionDaysDialog(providers.CloudBackupProvider provider) {
    final TextEditingController controller = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Retention Days'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Set how many days to keep backups. Set to 0 to keep backups indefinitely.',
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Days',
                border: OutlineInputBorder(),
                hintText: 'Enter number of days',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final days = int.tryParse(controller.text) ?? 30;
              Navigator.pop(context);
              // Update retention days
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  IconData _getProviderIcon(String providerId) {
    switch (providerId) {
      case 'icloud':
        return Icons.cloud;
      case 'google_drive':
        return Icons.cloud_circle;
      case 'dropbox':
        return Icons.cloud_queue;
      case 'onedrive':
        return Icons.cloud_upload;
      default:
        return Icons.cloud;
    }
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}

/// Provider for cloud backup functionality
final cloudBackupProvider = StateNotifierProvider<providers.CloudBackupProvider, CloudBackupState>((ref) {
  return providers.CloudBackupProvider(CloudBackupService());
});
