import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workout_tracker/screens/workout/workout_list_screen_simple.dart';
import 'package:workout_tracker/screens/exercise/exercise_library_screen.dart';
import 'package:workout_tracker/screens/stats/statistics_screen.dart';
import 'package:workout_tracker/screens/feedback/feedback_screen.dart';

/// Main navigation screen for the Workout Tracker app.
class MainScreen extends ConsumerStatefulWidget {
  /// Creates the main screen widget.
  const MainScreen({super.key});

  @override
  ConsumerState<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends ConsumerState<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const WorkoutListScreen(),
    const ExerciseLibraryScreen(),
    const StatisticsScreen(),
    const FeedbackScreen(),
  ];

  final List<BottomNavigationBarItem> _bottomNavItems = [
    const BottomNavigationBarItem(
      icon: Icon(Icons.fitness_center),
      label: 'Workouts',
    ),
    const BottomNavigationBarItem(
      icon: Icon(Icons.sports),
      label: 'Exercises',
    ),
    const BottomNavigationBarItem(
      icon: Icon(Icons.bar_chart),
      label: 'Statistics',
    ),
    const BottomNavigationBarItem(
      icon: Icon(Icons.feedback),
      label: 'Feedback',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        items: _bottomNavItems,
        selectedItemColor: Theme.of(context).colorScheme.primary,
        unselectedItemColor: Colors.grey,
      ),
    );
  }
}