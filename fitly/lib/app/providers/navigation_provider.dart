import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';

// Navigation state models based on data-model.md
enum AppTab { main, diet, workout, settings }

enum QuickEntryType { food, snack, workout, weight }

class NavigationState {
  final AppTab currentTab;
  final bool isQuickEntryVisible;
  final QuickEntryType? selectedQuickEntryType;
  final List<String> navigationStack;

  NavigationState({
    required this.currentTab,
    this.isQuickEntryVisible = false,
    this.selectedQuickEntryType,
    this.navigationStack = const [],
  });

  NavigationState copyWith({
    AppTab? currentTab,
    bool? isQuickEntryVisible,
    QuickEntryType? selectedQuickEntryType,
    List<String>? navigationStack,
  }) {
    return NavigationState(
      currentTab: currentTab ?? this.currentTab,
      isQuickEntryVisible: isQuickEntryVisible ?? this.isQuickEntryVisible,
      selectedQuickEntryType: selectedQuickEntryType ?? this.selectedQuickEntryType,
      navigationStack: navigationStack ?? this.navigationStack,
    );
  }
}

class NavigationNotifier extends StateNotifier<NavigationState> {
  NavigationNotifier() : super(NavigationState(currentTab: AppTab.main));

  void changeTab(AppTab newTab) {
    state = state.copyWith(currentTab: newTab);
  }

  void showQuickEntry() {
    state = state.copyWith(isQuickEntryVisible: true);
  }

  void hideQuickEntry() {
    state = state.copyWith(
      isQuickEntryVisible: false,
      selectedQuickEntryType: null,
    );
  }

  void selectQuickEntryType(QuickEntryType type) {
    state = state.copyWith(selectedQuickEntryType: type);
  }

  void navigateToRoute(String route) {
    final newStack = [...state.navigationStack, route];
    state = state.copyWith(navigationStack: newStack);
  }

  void goBack() {
    if (state.navigationStack.isNotEmpty) {
      final newStack = state.navigationStack.take(state.navigationStack.length - 1).toList();
      state = state.copyWith(navigationStack: newStack);
    }
  }

  void resetToTab(AppTab tab) {
    state = NavigationState(currentTab: AppTab.main);
    changeTab(tab);
  }
}

// Navigation providers
final navigationProvider = StateNotifierProvider<NavigationNotifier, NavigationState>((ref) {
  return NavigationNotifier();
});

final currentTabProvider = Provider<AppTab>((ref) {
  return ref.watch(navigationProvider).currentTab;
});

final isQuickEntryVisibleProvider = Provider<bool>((ref) {
  return ref.watch(navigationProvider).isQuickEntryVisible;
});

final selectedQuickEntryTypeProvider = Provider<QuickEntryType?>((ref) {
  return ref.watch(navigationProvider).selectedQuickEntryType;
});

// Tab configuration provider
final tabConfigProvider = Provider<Map<AppTab, TabConfig>>((ref) {
  return {
    AppTab.main: TabConfig(
      title: 'Main',
      icon: Icons.home_outlined,
      activeIcon: Icons.home,
    ),
    AppTab.diet: TabConfig(
      title: 'Diet',
      icon: Icons.restaurant_outlined,
      activeIcon: Icons.restaurant,
    ),
    AppTab.workout: TabConfig(
      title: 'Workout',
      icon: Icons.fitness_center_outlined,
      activeIcon: Icons.fitness_center,
    ),
    AppTab.settings: TabConfig(
      title: 'Settings',
      icon: Icons.settings_outlined,
      activeIcon: Icons.settings,
    ),
  };
});

class TabConfig {
  final String title;
  final IconData icon;
  final IconData activeIcon;

  TabConfig({
    required this.title,
    required this.icon,
    required this.activeIcon,
  });
}

// Quick entry configuration provider
final quickEntryConfigProvider = Provider<Map<QuickEntryType, QuickEntryConfig>>((ref) {
  return {
    QuickEntryType.food: QuickEntryConfig(
      title: 'Food',
      icon: Icons.restaurant,
      color: const Color(0xFFFF9800),
    ),
    QuickEntryType.snack: QuickEntryConfig(
      title: 'Snack',
      icon: Icons.cookie,
      color: const Color(0xFF795548),
    ),
    QuickEntryType.workout: QuickEntryConfig(
      title: 'Workout',
      icon: Icons.fitness_center,
      color: const Color(0xFF4CAF50),
    ),
    QuickEntryType.weight: QuickEntryConfig(
      title: 'Weight',
      icon: Icons.monitor_weight,
      color: const Color(0xFF2196F3),
    ),
  };
});

class QuickEntryConfig {
  final String title;
  final IconData icon;
  final Color color;

  QuickEntryConfig({
    required this.title,
    required this.icon,
    required this.color,
  });
}