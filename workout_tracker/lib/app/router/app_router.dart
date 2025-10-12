import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/navigation_provider.dart';

// Import pages (we'll create these as placeholder screens for now)
import '../../features/main/ui/main_page.dart';
import '../../features/diet/ui/diet_page.dart';
import '../../features/workout/ui/workout_page.dart';
import '../../features/settings/ui/settings_page.dart';
import '../../features/workout/screens/workout_session_screen.dart';

// GoRouter configuration
final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/main',
    debugLogDiagnostics: true,
    redirect: (context, state) {
      // Handle any global redirects here if needed
      return null;
    },
    routes: [
      // Bottom navigation routes
      ShellRoute(
        builder: (context, state, child) {
          return ScaffoldWithBottomNavBar(child: child);
        },
        routes: [
          GoRoute(
            path: '/main',
            name: 'main',
            builder: (context, state) => const MainPage(),
          ),
          GoRoute(
            path: '/diet',
            name: 'diet',
            builder: (context, state) => const DietPage(),
          ),
          GoRoute(
            path: '/workout',
            name: 'workout',
            builder: (context, state) => const WorkoutPage(),
          ),
          GoRoute(
            path: '/settings',
            name: 'settings',
            builder: (context, state) => const SettingsPage(),
          ),
        ],
      ),

      // Additional routes can be added here for detailed views
      // Workout session - full screen, no shell
      GoRoute(
        path: '/workout-session',
        name: 'workout_session',
        pageBuilder: (context, state) {
          final routineName = state.uri.queryParameters['routineName'];
          return MaterialPage(
            fullscreenDialog: true,
            child: WorkoutSessionScreen(routineName: routineName),
          );
        },
      ),
      GoRoute(
        path: '/workout/:id',
        name: 'workout_detail',
        builder: (context, state) {
          final workoutId = state.pathParameters['id']!;
          return WorkoutDetailPage(workoutId: workoutId);
        },
      ),
      GoRoute(
        path: '/diet/food-log',
        name: 'food_log',
        builder: (context, state) => const FoodLogPage(),
      ),
    ],
    errorBuilder: (context, state) => ErrorPage(error: state.error),
  );
});

// Bottom navigation shell widget
class ScaffoldWithBottomNavBar extends ConsumerWidget {
  const ScaffoldWithBottomNavBar({
    required this.child,
    super.key,
  });

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentTab = ref.watch(currentTabProvider);
    final tabConfig = ref.watch(tabConfigProvider);

    return Scaffold(
      appBar: _getAppBar(currentTab),
      body: child,
      floatingActionButton: _getFloatingActionButton(currentTab),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _getTabIndex(currentTab),
        onTap: (index) {
          final newTab = AppTab.values[index];
          ref.read(navigationProvider.notifier).changeTab(newTab);

          // Navigate to the corresponding route using context from build method
          context.go(_getTabPath(newTab));
        },
        type: BottomNavigationBarType.fixed,
        items: AppTab.values.map((tab) {
          final config = tabConfig[tab]!;
          final isSelected = currentTab == tab;
          return BottomNavigationBarItem(
            icon: Icon(isSelected ? config.activeIcon : config.icon),
            label: config.title,
          );
        }).toList(),
      ),
    );
  }

  PreferredSizeWidget? _getAppBar(AppTab tab) {
    switch (tab) {
      case AppTab.main:
        return AppBar(
          title: const Text('Fitness Tracker'),
          elevation: 0,
        );
      case AppTab.diet:
        return AppBar(
          title: const Text('Diet'),
          elevation: 0,
          actions: [
            IconButton(
              onPressed: () {
                // Search foods - will be implemented later
              },
              icon: const Icon(Icons.search),
            ),
            IconButton(
              onPressed: () {
                // Diet settings - will be implemented later
              },
              icon: const Icon(Icons.more_vert),
            ),
          ],
        );
      case AppTab.workout:
        return AppBar(
          title: const Text('Workout'),
          elevation: 0,
        );
      case AppTab.settings:
        return AppBar(
          title: const Text('Settings'),
          elevation: 0,
        );
    }
  }

  Widget? _getFloatingActionButton(AppTab tab) {
    switch (tab) {
      case AppTab.main:
        return FloatingActionButton.extended(
          onPressed: () {
            // Quick Entry - will be implemented later
          },
          icon: const Icon(Icons.add),
          label: const Text('Quick Entry'),
        );
      case AppTab.diet:
        return FloatingActionButton.extended(
          onPressed: () {
            // Add Food - will be implemented later
          },
          icon: const Icon(Icons.add),
          label: const Text('Add Food'),
        );
      case AppTab.workout:
        // No FAB for workout tab - using in-page button instead
        return null;
      case AppTab.settings:
        return null;
    }
  }

  int _getTabIndex(AppTab tab) {
    switch (tab) {
      case AppTab.main:
        return 0;
      case AppTab.diet:
        return 1;
      case AppTab.workout:
        return 2;
      case AppTab.settings:
        return 3;
    }
  }

  String _getTabPath(AppTab tab) {
    switch (tab) {
      case AppTab.main:
        return '/main';
      case AppTab.diet:
        return '/diet';
      case AppTab.workout:
        return '/workout';
      case AppTab.settings:
        return '/settings';
    }
  }
}

// Placeholder pages for routes that aren't implemented yet
class WorkoutDetailPage extends StatelessWidget {
  const WorkoutDetailPage({
    required this.workoutId,
    super.key,
  });

  final String workoutId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Workout $workoutId'),
      ),
      body: Center(
        child: Text('Workout Detail Page\nWorkout ID: $workoutId'),
      ),
    );
  }
}

class FoodLogPage extends StatelessWidget {
  const FoodLogPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Food Log'),
      ),
      body: const Center(
        child: Text('Food Log Page\n(Not implemented yet)'),
      ),
    );
  }
}

class ErrorPage extends StatelessWidget {
  const ErrorPage({
    required this.error,
    super.key,
  });

  final Exception? error;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Error'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            const Text(
              'Something went wrong',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            if (error != null)
              Text(
                error.toString(),
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red),
              ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.go('/main'),
              child: const Text('Go Home'),
            ),
          ],
        ),
      ),
    );
  }
}
