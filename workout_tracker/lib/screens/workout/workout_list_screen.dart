import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workout_tracker/providers/auth_providers.dart';
import 'package:workout_tracker/providers/workout_providers_mock.dart';
import 'package:workout_tracker/widgets/bottom_navigation.dart';
import 'package:workout_tracker/widgets/app_bar.dart';
import 'package:workout_tracker/widgets/loading_widget.dart';
import 'package:workout_tracker/widgets/error_widget.dart';
import 'package:workout_tracker/widgets/primary_button.dart';
import 'package:workout_tracker/widgets/text_button_widget.dart';

/// Main workout list screen with navigation
class WorkoutListScreen extends ConsumerStatefulWidget {
  const WorkoutListScreen({super.key});

  @override
  ConsumerState<WorkoutListScreen> createState() => _WorkoutListScreenState();
}

class _WorkoutListScreenState extends ConsumerState<WorkoutListScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider);

    if (currentUser == null) {
      // User not authenticated, will be handled by auth state
      return const Scaffold(
        body: LoadingWidget(message: 'Loading...'),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: _currentIndex,
          children: [
            _buildHomeTab(),
            _buildWorkoutsTab(),
            _buildExercisesTab(),
            _buildStatsTab(),
            _buildProfileTab(),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationWidget(
        currentIndex: _currentIndex,
        onIndexChanged: (index) => setState(() => _currentIndex = index),
      ),
    );
  }

  Widget _buildHomeTab() {
    return Column(
      children: [
        CustomAppBar(
          title: 'Workout Tracker',
          actions: [
            IconButton(
              icon: const Icon(Icons.notifications_outlined),
              onPressed: () => _showNotifications(context),
            ),
          ],
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildWelcomeSection(),
                const SizedBox(height: 24),
                _buildQuickActions(),
                const SizedBox(height: 24),
                _buildRecentWorkouts(),
                const SizedBox(height: 24),
                _buildWorkoutStreak(),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildWorkoutsTab() {
    return Column(
      children: [
        CustomAppBar(
          title: 'Workouts',
          actions: [
            IconButton(
              icon: const Icon(Icons.filter_list),
              onPressed: () => _showWorkoutFilters(context),
            ),
          ],
        ),
        Expanded(
          child: _buildWorkoutList(),
        ),
      ],
    );
  }

  Widget _buildExercisesTab() {
    return Column(
      children: [
        CustomAppBar(
          title: 'Exercises',
          actions: [
            IconButton(
              icon: const Icon(Icons.search),
              onPressed: () => _searchExercises(context),
            ),
          ],
        ),
        Expanded(
          child: _buildExerciseCategories(),
        ),
      ],
    );
  }

  Widget _buildStatsTab() {
    return Column(
      children: [
        CustomAppBar(
          title: 'Statistics',
          actions: [
            IconButton(
              icon: const Icon(Icons.date_range),
              onPressed: () => _selectDateRange(context),
            ),
          ],
        ),
        Expanded(
          child: _buildStatisticsContent(),
        ),
      ],
    );
  }

  Widget _buildProfileTab() {
    return Column(
      children: [
        CustomAppBar(
          title: 'Profile',
          actions: [
            IconButton(
              icon: const Icon(Icons.settings),
              onPressed: () => _openSettings(context),
            ),
          ],
        ),
        Expanded(
          child: _buildProfileContent(),
        ),
      ],
    );
  }

  Widget _buildWelcomeSection() {
    final currentUser = ref.watch(currentUserProvider);
    final userName = currentUser?.displayName ?? 'Athlete';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Theme.of(context).primaryColor,
            Theme.of(context).primaryColor.withOpacity(0.8),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Welcome back, $userName!',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Ready to crush your workout today?',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Colors.white.withOpacity(0.9),
            ),
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            text: 'Start New Workout',
            icon: const Icon(Icons.play_arrow),
            onPressed: () => _startNewWorkout(),
            isFullWidth: true,
            backgroundColor: Colors.white,
            foregroundColor: Theme.of(context).primaryColor,
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildQuickActionCard(
                context,
                Icons.fitness_center,
                'Active Workout',
                'Continue where you left off',
                () => _continueWorkout(),
                Theme.of(context).colorScheme.secondary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildQuickActionCard(
                context,
                Icons.history,
                'History',
                'View past workouts',
                () => _viewWorkoutHistory(),
                Theme.of(context).colorScheme.tertiary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildQuickActionCard(
                context,
                Icons.trending_up,
                'Progress',
                'Track your improvement',
                () => _viewProgress(),
                Colors.green,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildQuickActionCard(
                context,
                Icons.feedback,
                'Feedback',
                'Share your thoughts',
                () => _openFeedback(),
                Colors.orange,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickActionCard(
    BuildContext context,
    IconData icon,
    String title,
    String description,
    VoidCallback onTap,
    Color color,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: color.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              color: color,
              size: 24,
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              description,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onBackground.withOpacity(0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentWorkouts() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Recent Workouts',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButtonWidget(
              text: 'View All',
              onPressed: () => setState(() => _currentIndex = 1),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Consumer(
          builder: (context, ref, child) {
            final workoutHistory = ref.watch(workoutHistoryProvider(const WorkoutHistoryParams(limit: 3)));

            return workoutHistory.when(
              data: (workouts) {
                if (workouts.isEmpty) {
                  return _buildEmptyWorkoutHistory();
                }

                return Column(
                  children: workouts.map((workout) => _buildWorkoutCard(workout)).toList(),
                );
              },
              loading: () => const LoadingWidget(message: 'Loading workouts...'),
              error: (error, stack) => ErrorDisplayWidget(
                message: 'Failed to load workouts',
                details: error.toString(),
                onRetry: () => ref.refresh(workoutHistoryProvider(const WorkoutHistoryParams(limit: 3))),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildEmptyWorkoutHistory() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: Column(
        children: [
          Icon(
            Icons.fitness_center_outlined,
            size: 48,
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3),
          ),
          const SizedBox(height: 16),
          Text(
            'No workouts yet',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Start your first workout to begin tracking your fitness journey!',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            text: 'Start First Workout',
            onPressed: () => _startNewWorkout(),
          ),
        ],
      ),
    );
  }

  Widget _buildWorkoutCard(Workout workout) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: InkWell(
        onTap: () => _viewWorkoutDetails(workout),
        borderRadius: BorderRadius.circular(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  workout.name,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getStatusColor(workout.status).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    workout.status.toUpperCase(),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: _getStatusColor(workout.status),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  size: 16,
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                ),
                const SizedBox(width: 4),
                Text(
                  _formatDate(workout.startTime),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                  ),
                ),
                if (workout.duration != null) ...[
                  const SizedBox(width: 16),
                  Icon(
                    Icons.access_time,
                    size: 16,
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _formatDuration(workout.duration!),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _buildWorkoutStat('Exercises', '${workout.totalExercises}'),
                const SizedBox(width: 16),
                _buildWorkoutStat('Sets', '${workout.totalSets}'),
                const SizedBox(width: 16),
                _buildWorkoutStat('Volume', '${workout.totalVolume.toInt()} kg'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWorkoutStat(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
          ),
        ),
      ],
    );
  }

  Widget _buildWorkoutStreak() {
    return Consumer(
      builder: (context, ref, child) {
        final streakAsync = ref.watch(workoutStreakProvider);

        return streakAsync.when(
          data: (streak) {
            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.orange.shade400,
                    Colors.orange.shade600,
                  ],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.local_fire_department,
                    color: Colors.white,
                    size: 32,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${streak.currentStreak} Day Streak!',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Keep up the great work!',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.white.withOpacity(0.9),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    color: Colors.white.withOpacity(0.7),
                  ),
                ],
              ),
            );
          },
          loading: () => const LoadingWidget(),
          error: (error, stack) => const SizedBox.shrink(),
        );
      },
    );
  }

  Widget _buildWorkoutList() {
    return Consumer(
      builder: (context, ref, child) {
        final workoutHistory = ref.watch(workoutHistoryProvider(const WorkoutHistoryParams()));

        return workoutHistory.when(
          data: (workouts) {
            if (workouts.isEmpty) {
              return _buildEmptyWorkoutState();
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: workouts.length,
              itemBuilder: (context, index) {
                return _buildWorkoutCard(workouts[index]);
              },
            );
          },
          loading: () => const LoadingWidget(message: 'Loading workouts...'),
          error: (error, stack) => Center(
            child: ErrorDisplayWidget(
              message: 'Failed to load workouts',
              details: error.toString(),
              onRetry: () => ref.refresh(workoutHistoryProvider(const WorkoutHistoryParams())),
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyWorkoutState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.fitness_center_outlined,
              size: 64,
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3),
            ),
            const SizedBox(height: 24),
            Text(
              'No Workouts Yet',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Start your fitness journey by creating your first workout!',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            PrimaryButton(
              text: 'Start First Workout',
              icon: const Icon(Icons.play_arrow),
              onPressed: () => _startNewWorkout(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExerciseCategories() {
    // Placeholder for exercise categories
    return const Center(
      child: Text('Exercise Library - Coming Soon'),
    );
  }

  Widget _buildStatisticsContent() {
    // Placeholder for statistics
    return const Center(
      child: Text('Statistics - Coming Soon'),
    );
  }

  Widget _buildProfileContent() {
    return Consumer(
      builder: (context, ref, child) {
        final currentUser = ref.watch(currentUserProvider);
        final userPreferencesAsync = ref.watch(userPreferencesProvider);

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Profile Header
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Theme.of(context).primaryColor,
                      Theme.of(context).primaryColor.withOpacity(0.8),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 32,
                      backgroundColor: Colors.white,
                      backgroundImage: currentUser?.photoURL != null
                          ? NetworkImage(currentUser!.photoURL!)
                          : null,
                      child: currentUser?.photoURL == null
                          ? Icon(
                              Icons.person,
                              size: 32,
                              color: Theme.of(context).primaryColor,
                            )
                          : null,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            currentUser?.displayName ?? 'Athlete',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            currentUser?.email ?? '',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.white.withOpacity(0.9),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.white),
                      onPressed: () => _editProfile(),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Profile Options
              _buildProfileOption(
                context,
                Icons.person,
                'Personal Information',
                'Update your profile details',
                () => _editProfile(),
              ),
              _buildProfileOption(
                context,
                Icons.settings,
                'Settings',
                'App preferences and configurations',
                () => _openSettings(context),
              ),
              _buildProfileOption(
                context,
                Icons.download,
                'Export Data',
                'Download your workout data',
                () => _exportData(),
              ),
              _buildProfileOption(
                context,
                Icons.feedback,
                'Send Feedback',
                'Help us improve the app',
                () => _openFeedback(),
              ),
              _buildProfileOption(
                context,
                Icons.info,
                'About',
                'App version and information',
                () => _showAbout(context),
              ),
              _buildProfileOption(
                context,
                Icons.logout,
                'Sign Out',
                'Sign out of your account',
                () => _signOut(),
                isDestructive: true,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildProfileOption(
    BuildContext context,
    IconData icon,
    String title,
    String description,
    VoidCallback onTap, {
    bool isDestructive = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(
          icon,
          color: isDestructive
              ? Theme.of(context).colorScheme.error
              : Theme.of(context).primaryColor,
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: isDestructive
                ? Theme.of(context).colorScheme.error
                : null,
          ),
        ),
        subtitle: Text(
          description,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
          ),
        ),
        trailing: Icon(
          Icons.chevron_right,
          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
        ),
        onTap: onTap,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return Colors.green;
      case 'active':
        return Colors.blue;
      case 'paused':
        return Colors.orange;
      case 'discarded':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return 'Today';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  String _formatDuration(int seconds) {
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;

    if (hours > 0) {
      return '${hours}h ${minutes}m';
    } else {
      return '${minutes}m';
    }
  }

  void _startNewWorkout() {
    // Navigate to active workout screen
    setState(() => _currentIndex = 1); // Switch to workouts tab
    // TODO: Navigate to workout creation screen
  }

  void _continueWorkout() {
    // TODO: Continue existing workout
  }

  void _viewWorkoutHistory() {
    setState(() => _currentIndex = 1);
  }

  void _viewProgress() {
    setState(() => _currentIndex = 3);
  }

  void _openFeedback() {
    // TODO: Navigate to feedback screen
  }

  void _viewWorkoutDetails(Workout workout) {
    // TODO: Navigate to workout details
  }

  void _showWorkoutFilters(BuildContext context) {
    // TODO: Show workout filters
  }

  void _searchExercises(BuildContext context) {
    // TODO: Navigate to exercise search
  }

  void _selectDateRange(BuildContext context) {
    // TODO: Show date range picker
  }

  void _editProfile() {
    // TODO: Navigate to profile edit
  }

  void _openSettings(BuildContext context) {
    // TODO: Navigate to settings
  }

  void _exportData() {
    // TODO: Export user data
  }

  void _showAbout(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('About Workout Tracker'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Version: 1.0.0'),
            SizedBox(height: 8),
            Text('Track your fitness journey with comprehensive workout logging, progress tracking, and analytics.'),
            SizedBox(height: 16),
            Text('© 2024 Workout Tracker'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _signOut() {
    final authNotifier = ref.read(authNotifierProvider);
    authNotifier.signOut();
  }

  void _showNotifications(BuildContext context) {
    // TODO: Show notifications
  }
}