import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/settings_provider.dart';
import '../providers/user_profile_provider.dart';
import '../widgets/shared/settings_card.dart';
import '../widgets/shared/user_avatar.dart';
import 'user_profile_screen.dart';
import 'measurement_preferences_screen.dart';
import 'notifications_screen.dart';
import 'data_privacy_screen.dart';
import 'appearance_screen.dart';
import 'advanced_settings_screen.dart';

/// Main settings screen
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  @override
  void initState() {
    super.initState();
    // Initialize settings when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeSettings();
    });
  }

  Future<void> _initializeSettings() async {
    try {
      // Load settings first
      await ref.read(settingsInitializerProvider.future);
      
      // After settings are loaded, sync user profile
      final settings = ref.read(settingsProvider).settings;
      if (settings != null) {
        ref.read(userProfileProvider.notifier).initializeFromSettings(settings.userProfile);
      }
    } catch (e) {
      // Handle initialization error silently, let the error state show in UI
    }
  }

  @override
  Widget build(BuildContext context) {
    final settingsState = ref.watch(settingsProvider);
    final userProfile = ref.watch(currentUserProfileProvider);
    final isLoading = settingsState.isLoading;
    final error = settingsState.error;

    // Ensure user profile sync is active
    ref.watch(userProfileSyncProvider);

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          await ref.read(settingsProvider.notifier).loadSettings();
        },
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : error != null
                ? _buildErrorState(error)
                : _buildSettingsContent(userProfile),
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              'Settings Error',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              error,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.error,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                ref.read(settingsProvider.notifier).loadSettings();
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsContent(userProfile) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // User Profile Card
          _buildUserProfileCard(userProfile),
          const SizedBox(height: 24),
          
          // Settings Categories
          _buildSettingsCategories(),
        ],
      ),
    );
  }

  Widget _buildUserProfileCard(userProfile) {
    return SettingsCard(
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const UserProfileScreen()),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              UserAvatar(
                imageUrl: userProfile?.profilePictureUrl,
                name: userProfile?.name ?? 'User',
                size: 60,
                useGravatar: userProfile?.useGravatar ?? false,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      userProfile?.name ?? 'Guest User',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      userProfile?.email ?? 'Not signed in',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).textTheme.bodySmall?.color,
                      ),
                    ),
                    if (userProfile != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Level 5 • ${_formatWorkoutCount(127)} workouts',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: Theme.of(context).iconTheme.color?.withOpacity(0.5),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSettingsCategories() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Preferences',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        
        // User Profile
        SettingsCard(
          child: ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text('User Profile'),
            subtitle: const Text('Personal information and fitness goals'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const UserProfileScreen()),
              );
            },
          ),
        ),
        
        // Measurement Preferences
        SettingsCard(
          child: ListTile(
            leading: const Icon(Icons.straighten),
            title: const Text('Measurement Preferences'),
            subtitle: const Text('Units, formats, and display settings'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const MeasurementPreferencesScreen()),
              );
            },
          ),
        ),
        
        // Notifications
        SettingsCard(
          child: ListTile(
            leading: const Icon(Icons.notifications_outlined),
            title: const Text('Notifications & Reminders'),
            subtitle: const Text('Workout reminders and achievement alerts'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const NotificationsScreen()),
              );
            },
          ),
        ),
        
        const SizedBox(height: 24),
        
        Text(
          'Privacy & Security',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        
        // Data & Privacy
        SettingsCard(
          child: ListTile(
            leading: const Icon(Icons.lock_outline),
            title: const Text('Data & Privacy'),
            subtitle: const Text('Export data, privacy controls'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const DataPrivacyScreen()),
              );
            },
          ),
        ),
        
        // Appearance & Accessibility
        SettingsCard(
          child: ListTile(
            leading: const Icon(Icons.palette_outlined),
            title: const Text('Appearance & Accessibility'),
            subtitle: const Text('Theme, fonts, and accessibility options'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AppearanceScreen()),
              );
            },
          ),
        ),
        
        const SizedBox(height: 24),
        
        Text(
          'Advanced',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        
        // Advanced Settings
        SettingsCard(
          child: ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: const Text('Advanced Settings'),
            subtitle: const Text('Reset options and developer settings'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AdvancedSettingsScreen()),
              );
            },
          ),
        ),
      ],
    );
  }

  String _formatWorkoutCount(int count) {
    if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}k';
    }
    return count.toString();
  }
}
