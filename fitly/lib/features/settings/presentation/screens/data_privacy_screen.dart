import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../widgets/shared/settings_card.dart';
import '../providers/data_export_provider.dart';
import '../../data/models/data_export_model.dart';
import '../../data/services/data_export_service.dart';

/// Data & Privacy screen
class DataPrivacyScreen extends ConsumerStatefulWidget {
  const DataPrivacyScreen({super.key});

  @override
  ConsumerState<DataPrivacyScreen> createState() => _DataPrivacyScreenState();
}

class _DataPrivacyScreenState extends ConsumerState<DataPrivacyScreen> {
  @override
  Widget build(BuildContext context) {
    final dataUsageAsync = ref.watch(dataUsageAnalyticsProvider);
    final exportFilesAsync = ref.watch(exportFilesProvider);
    final isLoading = ref.watch(dataOperationLoadingProvider);
    final progress = ref.watch(dataOperationProgressProvider);
    final currentOperation = ref.watch(dataOperationCurrentProvider);
    final exportResult = ref.watch(dataExportResultProvider);
    final importResult = ref.watch(dataImportResultProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Data & Privacy'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Data Usage Analytics
            SettingsCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Data Usage Analytics',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 16),
                  dataUsageAsync.when(
                    data: (analytics) => _buildDataUsageAnalytics(context, analytics),
                    loading: () => const CircularProgressIndicator(),
                    error: (error, stack) => Text('Error: $error'),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Data Export Section
            SettingsCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Export Data',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 16),
                  _buildExportOptions(context, ref),
                  const SizedBox(height: 16),
                  _buildExportButton(context, ref),
                ],
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Data Import Section
            SettingsCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Import Data',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 16),
                  _buildImportButton(context, ref),
                ],
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Export Files Section
            SettingsCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Exported Files',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 16),
                  _buildExportFilesList(context, ref, exportFilesAsync),
                ],
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Cloud Backup Section
            SettingsCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Cloud Backup',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 16),
                  _buildCloudBackupSection(context, ref),
                ],
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Data Retention Section
            SettingsCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Data Retention',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 16),
                  _buildDataRetentionSection(context, ref),
                ],
              ),
            ),
            
            if (isLoading) ...[
              const SizedBox(height: 16),
              SettingsCard(
                child: Column(
                  children: [
                    LinearProgressIndicator(value: progress),
                    const SizedBox(height: 8),
                    Text(currentOperation),
                  ],
                ),
              ),
            ],
            
            if (exportResult != null) ...[
              const SizedBox(height: 16),
              SettingsCard(
                child: _buildExportResult(context, exportResult),
              ),
            ],
            
            if (importResult != null) ...[
              const SizedBox(height: 16),
              SettingsCard(
                child: _buildImportResult(context, importResult),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDataUsageAnalytics(BuildContext context, DataUsageAnalytics analytics) {
    return Column(
      children: [
        _buildAnalyticsRow('Total Data Size', analytics.formattedDataSize),
        _buildAnalyticsRow('Workouts', '${analytics.totalWorkouts}'),
        _buildAnalyticsRow('Exercises', '${analytics.totalExercises}'),
        _buildAnalyticsRow('Measurements', '${analytics.totalMeasurements}'),
        _buildAnalyticsRow(
          'Last Export',
          DateFormat.yMd().add_jm().format(analytics.lastExport),
        ),
        const SizedBox(height: 16),
        Text(
          'Data Breakdown',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 8),
        ...analytics.categoryBreakdown.map(
          (category) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Expanded(child: Text(category.category)),
                Text('${category.recordCount} records'),
                const SizedBox(width: 8),
                Text('${category.percentageOfTotal.toStringAsFixed(1)}%'),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAnalyticsRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildExportOptions(BuildContext context, WidgetRef ref) {
    final config = ref.watch(dataExportConfigProvider);
    
    return Column(
      children: [
        // Format selection
        DropdownButtonFormField<ExportFormat>(
          value: config.format,
          decoration: const InputDecoration(
            labelText: 'Export Format',
            border: OutlineInputBorder(),
          ),
          items: const [
            DropdownMenuItem(
              value: ExportFormat.json(),
              child: Text('JSON'),
            ),
            DropdownMenuItem(
              value: ExportFormat.csv(),
              child: Text('CSV'),
            ),
          ],
          onChanged: (value) {
            if (value != null) {
              ref.read(dataExportConfigProvider.notifier).state = 
                  config.copyWith(format: value);
            }
          },
        ),
        
        const SizedBox(height: 12),
        
        // Data type checkboxes
        CheckboxListTile(
          title: const Text('Include Workouts'),
          value: config.includeWorkouts,
          onChanged: (value) {
            ref.read(dataExportConfigProvider.notifier).state = 
                config.copyWith(includeWorkouts: value ?? false);
          },
        ),
        
        CheckboxListTile(
          title: const Text('Include Exercises'),
          value: config.includeExercises,
          onChanged: (value) {
            ref.read(dataExportConfigProvider.notifier).state = 
                config.copyWith(includeExercises: value ?? false);
          },
        ),
        
        CheckboxListTile(
          title: const Text('Include User Profile'),
          value: config.includeUserProfile,
          onChanged: (value) {
            ref.read(dataExportConfigProvider.notifier).state = 
                config.copyWith(includeUserProfile: value ?? false);
          },
        ),
        
        CheckboxListTile(
          title: const Text('Include Measurements'),
          value: config.includeMeasurements,
          onChanged: (value) {
            ref.read(dataExportConfigProvider.notifier).state = 
                config.copyWith(includeMeasurements: value ?? false);
          },
        ),
        
        CheckboxListTile(
          title: const Text('Include Sensitive Data'),
          subtitle: const Text('Personal notes, health metrics'),
          value: config.includeSensitiveData,
          onChanged: (value) {
            ref.read(dataExportConfigProvider.notifier).state = 
                config.copyWith(includeSensitiveData: value ?? false);
          },
        ),
      ],
    );
  }

  Widget _buildExportButton(BuildContext context, WidgetRef ref) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () {
          final config = ref.read(dataExportConfigProvider);
          ref.read(dataExportNotifierProvider.notifier).exportData(config);
        },
        child: const Text('Export Data'),
      ),
    );
  }

  Widget _buildImportButton(BuildContext context, WidgetRef ref) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () {
          // TODO: Implement file picker
          _showImportDialog(context, ref);
        },
        child: const Text('Import Data'),
      ),
    );
  }

  Widget _buildExportFilesList(
    BuildContext context,
    WidgetRef ref,
    AsyncValue<List<FileInfo>> exportFilesAsync,
  ) {
    return exportFilesAsync.when(
      data: (files) {
        if (files.isEmpty) {
          return const Text('No exported files found');
        }
        
        return Column(
          children: files.map((file) => ListTile(
            title: Text(file.name),
            subtitle: Text(
              '${file.formattedSize} • ${DateFormat.yMd().add_jm().format(file.lastModified)}',
            ),
            trailing: IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () {
                _showDeleteConfirmation(context, ref, file.path);
              },
            ),
            onTap: () {
              // TODO: Implement share functionality
            },
          )).toList(),
        );
      },
      loading: () => const CircularProgressIndicator(),
      error: (error, stack) => Text('Error: $error'),
    );
  }

  Widget _buildCloudBackupSection(BuildContext context, WidgetRef ref) {
    final backupStatus = ref.watch(cloudBackupStatusProvider);
    
    return Column(
      children: [
        ListTile(
          leading: Icon(
            _getBackupStatusIcon(backupStatus),
            color: _getBackupStatusColor(backupStatus),
          ),
          title: Text(_getBackupStatusText(backupStatus)),
          subtitle: const Text('Cloud backup is coming soon'),
          trailing: const Icon(Icons.arrow_forward_ios),
          onTap: () {
            _showCloudBackupDialog(context, ref);
          },
        ),
        const SizedBox(height: 8),
        Text(
          'Note: Cloud backup features will be available in a future update.',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  Widget _buildDataRetentionSection(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(dataRetentionSettingsProvider);
    
    return Column(
      children: [
        ListTile(
          title: const Text('Auto-delete old records'),
          subtitle: const Text('Automatically remove old data to save space'),
          trailing: Switch(
            value: settings.autoDeleteOldRecords,
            onChanged: (value) {
              ref.read(dataRetentionSettingsProvider.notifier).state = 
                  settings.copyWith(autoDeleteOldRecords: value);
            },
          ),
        ),
        
        if (settings.autoDeleteOldRecords) ...[
          const SizedBox(height: 8),
          ListTile(
            title: Text('Workout retention: ${settings.workoutRetentionDays} days'),
            subtitle: Slider(
              value: settings.workoutRetentionDays.toDouble(),
              min: 30,
              max: 365,
              divisions: 11,
              onChanged: (value) {
                ref.read(dataRetentionSettingsProvider.notifier).state = 
                    settings.copyWith(workoutRetentionDays: value.round());
              },
            ),
          ),
          
          ListTile(
            title: Text('Measurement retention: ${settings.measurementRetentionDays} days'),
            subtitle: Slider(
              value: settings.measurementRetentionDays.toDouble(),
              min: 30,
              max: 365,
              divisions: 11,
              onChanged: (value) {
                ref.read(dataRetentionSettingsProvider.notifier).state = 
                    settings.copyWith(measurementRetentionDays: value.round());
              },
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildExportResult(BuildContext context, DataExportResult result) {
    return result.when(
      success: (filePath, fileSize, exportTime, recordCount) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.green),
              const SizedBox(width: 8),
              const Text('Export Successful', style: TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 8),
          Text('Records exported: $recordCount'),
          Text('File size: ${(fileSize / 1024).toStringAsFixed(1)} KB'),
          Text('Time: ${DateFormat.yMd().add_jm().format(exportTime)}'),
        ],
      ),
      failure: (errorMessage, exportTime) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.error, color: Colors.red),
              const SizedBox(width: 8),
              const Text('Export Failed', style: TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 8),
          Text('Error: $errorMessage'),
          Text('Time: ${DateFormat.yMd().add_jm().format(exportTime)}'),
        ],
      ),
      inProgress: (progress, currentOperation) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircularProgressIndicator(),
              const SizedBox(width: 8),
              Text(currentOperation),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(value: progress),
          Text('${(progress * 100).toStringAsFixed(1)}%'),
        ],
      ),
    );
  }

  Widget _buildImportResult(BuildContext context, DataImportResult result) {
    return result.when(
      success: (importedRecords, skippedRecords, errorRecords, warnings, importTime) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.green),
              const SizedBox(width: 8),
              const Text('Import Successful', style: TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 8),
          Text('Records imported: $importedRecords'),
          if (skippedRecords > 0) Text('Records skipped: $skippedRecords'),
          if (errorRecords > 0) Text('Records with errors: $errorRecords'),
          if (warnings.isNotEmpty) ...[
            const SizedBox(height: 4),
            const Text('Warnings:', style: TextStyle(fontWeight: FontWeight.bold)),
            ...warnings.map((warning) => Text('• $warning')),
          ],
          Text('Time: ${DateFormat.yMd().add_jm().format(importTime)}'),
        ],
      ),
      failure: (errorMessage, importTime, validationErrors) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.error, color: Colors.red),
              const SizedBox(width: 8),
              const Text('Import Failed', style: TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 8),
          Text('Error: $errorMessage'),
          if (validationErrors.isNotEmpty) ...[
            const SizedBox(height: 4),
            const Text('Validation Errors:', style: TextStyle(fontWeight: FontWeight.bold)),
            ...validationErrors.map((error) => Text('• $error')),
          ],
          Text('Time: ${DateFormat.yMd().add_jm().format(importTime)}'),
        ],
      ),
      inProgress: (progress, currentOperation) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircularProgressIndicator(),
              const SizedBox(width: 8),
              Text(currentOperation),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(value: progress),
          Text('${(progress * 100).toStringAsFixed(1)}%'),
        ],
      ),
    );
  }

  void _showImportDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Import Data'),
        content: const Text('File picker functionality will be implemented in a future update.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, WidgetRef ref, String filePath) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Export File'),
        content: const Text('Are you sure you want to delete this export file?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              ref.read(dataExportNotifierProvider.notifier).deleteExportFile(filePath);
              Navigator.of(context).pop();
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showCloudBackupDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cloud Backup'),
        content: const Text('Cloud backup features will be available in a future update. You will be able to automatically backup your data to secure cloud storage.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  IconData _getBackupStatusIcon(CloudBackupStatus status) {
    switch (status) {
      case CloudBackupStatus.notConfigured:
        return Icons.cloud_off;
      case CloudBackupStatus.configured:
        return Icons.cloud_queue;
      case CloudBackupStatus.syncing:
        return Icons.cloud_sync;
      case CloudBackupStatus.completed:
        return Icons.cloud_done;
      case CloudBackupStatus.error:
        return Icons.cloud_off;
    }
  }

  Color _getBackupStatusColor(CloudBackupStatus status) {
    switch (status) {
      case CloudBackupStatus.notConfigured:
        return Colors.grey;
      case CloudBackupStatus.configured:
        return Colors.blue;
      case CloudBackupStatus.syncing:
        return Colors.orange;
      case CloudBackupStatus.completed:
        return Colors.green;
      case CloudBackupStatus.error:
        return Colors.red;
    }
  }

  String _getBackupStatusText(CloudBackupStatus status) {
    switch (status) {
      case CloudBackupStatus.notConfigured:
        return 'Not Configured';
      case CloudBackupStatus.configured:
        return 'Configured';
      case CloudBackupStatus.syncing:
        return 'Syncing...';
      case CloudBackupStatus.completed:
        return 'Backup Complete';
      case CloudBackupStatus.error:
        return 'Backup Error';
    }
  }
}
