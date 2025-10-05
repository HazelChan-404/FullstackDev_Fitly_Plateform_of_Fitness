import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workout_tracker/providers/crash_recovery_providers.dart';

/// Crash Recovery Screen
///
/// Provides UI for managing crash recovery, data integrity checks,
/// and backup operations
class CrashRecoveryScreen extends ConsumerStatefulWidget {
  const CrashRecoveryScreen({super.key});

  @override
  ConsumerState<CrashRecoveryScreen> createState() => _CrashRecoveryScreenState();
}

class _CrashRecoveryScreenState extends ConsumerState<CrashRecoveryScreen> {
  @override
  void initState() {
    super.initState();
    // Initialize crash recovery when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(crashRecoveryInitializationProvider);
    });
  }

  @override
  Widget build(BuildContext context) {
    final crashRecoveryState = ref.watch(crashRecoveryNotifierProvider);
    final crashRecoveryStats = ref.watch(crashRecoveryStatsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Crash Recovery'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStatusCard(crashRecoveryState),
            const SizedBox(height: 16),
            _buildStatisticsCard(crashRecoveryStats),
            const SizedBox(height: 16),
            _buildActionButtons(crashRecoveryState),
            const SizedBox(height: 16),
            _buildRecoveryLog(),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusCard(CrashRecoveryState state) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  _getStatusIcon(state),
                  color: _getStatusColor(state),
                ),
                const SizedBox(width: 8),
                Text(
                  'Recovery Status',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              _getStatusMessage(state),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            if (state.isError) ...[
              const SizedBox(height: 8),
              Text(
                'Error: ${state.error ?? "Unknown error"}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatisticsCard(AsyncValue<CrashRecoveryStats> stats) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Recovery Statistics',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            stats.when(
              data: (data) => Column(
                children: [
                  _buildStatRow(
                    'Last Backup',
                    _formatDateTime(data.lastBackupTime),
                    data.isBackupOverdue ? Colors.orange : null,
                  ),
                  _buildStatRow(
                    'Backup Count',
                    '${data.backupCount}',
                    null,
                  ),
                  _buildStatRow(
                    'Last Integrity Check',
                    _formatDateTime(data.lastIntegrityCheck),
                    data.isIntegrityCheckOverdue ? Colors.orange : null,
                  ),
                  _buildStatRow(
                    'Recovery Service',
                    data.isRecoveryServiceActive ? 'Active' : 'Inactive',
                    data.isRecoveryServiceActive ? Colors.green : Colors.red,
                  ),
                ],
              ),
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (error, stack) => Text(
                'Failed to load statistics: $error',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatRow(String label, String value, Color? valueColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: valueColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(CrashRecoveryState state) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Recovery Actions',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ElevatedButton.icon(
                  onPressed: state.isLoading ? null : () => _performIntegrityCheck(),
                  icon: state.isChecking
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.security),
                  label: Text(state.isChecking ? 'Checking...' : 'Check Integrity'),
                ),
                ElevatedButton.icon(
                  onPressed: state.isLoading ? null : () => _createBackup(),
                  icon: state.isBackingUp
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.backup),
                  label: Text(state.isBackingUp ? 'Backing Up...' : 'Create Backup'),
                ),
                ElevatedButton.icon(
                  onPressed: state.isLoading ? null : () => _attemptRestoration(),
                  icon: state.isRestoring
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.restore),
                  label: Text(state.isRestoring ? 'Restoring...' : 'Restore Data'),
                ),
                if (state.isError)
                  OutlinedButton.icon(
                    onPressed: () => _clearError(),
                    icon: const Icon(Icons.clear),
                    label: const Text('Clear Error'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecoveryLog() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Recent Recovery Events',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            const Text(
              'Recovery logging helps track app stability and data integrity issues.',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 8),
            const Text(
              'Events would be displayed here in a full implementation.',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getStatusIcon(CrashRecoveryState state) {
    switch (state.status) {
      case CrashRecoveryStatus.initial:
        return Icons.info;
      case CrashRecoveryStatus.loading:
      case CrashRecoveryStatus.checking:
      case CrashRecoveryStatus.backingUp:
      case CrashRecoveryStatus.restoring:
        return Icons.hourglass_empty;
      case CrashRecoveryStatus.initialized:
      case CrashRecoveryStatus.healthy:
      case CrashRecoveryStatus.backupCompleted:
      case CrashRecoveryStatus.restorationCompleted:
        return Icons.check_circle;
      case CrashRecoveryStatus.integrityIssues:
      case CrashRecoveryStatus.restorationFailed:
        return Icons.warning;
      case CrashRecoveryStatus.error:
        return Icons.error;
    }
  }

  Color _getStatusColor(CrashRecoveryState state) {
    switch (state.status) {
      case CrashRecoveryStatus.initial:
      case CrashRecoveryStatus.loading:
      case CrashRecoveryStatus.checking:
      case CrashRecoveryStatus.backingUp:
      case CrashRecoveryStatus.restoring:
        return Colors.blue;
      case CrashRecoveryStatus.initialized:
      case CrashRecoveryStatus.healthy:
      case CrashRecoveryStatus.backupCompleted:
      case CrashRecoveryStatus.restorationCompleted:
        return Colors.green;
      case CrashRecoveryStatus.integrityIssues:
      case CrashRecoveryStatus.restorationFailed:
        return Colors.orange;
      case CrashRecoveryStatus.error:
        return Colors.red;
    }
  }

  String _getStatusMessage(CrashRecoveryState state) {
    return state.message ?? 'Unknown status';
  }

  String _formatDateTime(DateTime? dateTime) {
    if (dateTime == null) return 'Never';

    final now = DateTime.now();
    final difference = now.difference(dateTime);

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

  void _performIntegrityCheck() {
    ref.read(crashRecoveryNotifierProvider.notifier).performIntegrityCheck();
  }

  void _createBackup() {
    ref.read(crashRecoveryNotifierProvider.notifier).createBackup();
  }

  void _attemptRestoration() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Data Restoration'),
        content: const Text(
          'This will restore data from the most recent backup. '
          'Any unsaved changes may be lost. Continue?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              ref.read(crashRecoveryNotifierProvider.notifier).attemptRestoration();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
            ),
            child: const Text('Restore'),
          ),
        ],
      ),
    );
  }

  void _clearError() {
    ref.read(crashRecoveryNotifierProvider.notifier).clearError();
  }
}