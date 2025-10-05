import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workout_tracker/models/exercise.dart';
import 'package:workout_tracker/providers/exercise_providers.dart';
import 'package:workout_tracker/widgets/common/loading_widget.dart';
import 'package:workout_tracker/widgets/common/error_widget.dart';
import 'package:workout_tracker/widgets/navigation/app_bar.dart';
import 'package:workout_tracker/widgets/exercise/exercise_card.dart';
import 'package:workout_tracker/widgets/exercise/filter_chips.dart';

/// Exercise library screen for browsing and searching exercises
class ExerciseLibraryScreen extends ConsumerStatefulWidget {
  final bool allowSelection;
  final Function(String)? onExerciseSelected;

  const ExerciseLibraryScreen({
    super.key,
    this.allowSelection = false,
    this.onExerciseSelected,
  });

  @override
  ConsumerState<ExerciseLibraryScreen> createState() => _ExerciseLibraryScreenState();
}

class _ExerciseLibraryScreenState extends ConsumerState<ExerciseLibraryScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _getTabs().length, vsync: this);
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  List<String> _getTabs() {
    return ['All', 'Strength', 'Cardio', 'HIIT', 'Flexibility'];
  }

  void _onSearchChanged() {
    setState(() {
      _searchQuery = _searchController.text;
    });
  }

  String _getCategoryFromTabIndex(int index) {
    switch (index) {
      case 1:
        return 'strength';
      case 2:
        return 'cardio';
      case 3:
        return 'hiit';
      case 4:
        return 'flexibility';
      default:
        return 'all';
    }
  }

  void _onCategoryChanged(String category) {
    final tabIndex = _getTabIndexFromCategory(category);
    if (tabIndex != _tabController.index) {
      _tabController.animateTo(tabIndex);
    }
  }

  int _getTabIndexFromCategory(String category) {
    switch (category.toLowerCase()) {
      case 'strength':
        return 1;
      case 'cardio':
        return 2;
      case 'hiit':
        return 3;
      case 'flexibility':
        return 4;
      default:
        return 0;
    }
  }

  void _onExerciseTapped(Exercise exercise) {
    if (widget.allowSelection && widget.onExerciseSelected != null) {
      widget.onExerciseSelected!(exercise.id);
      Navigator.pop(context);
    } else {
      Navigator.pushNamed(
        context,
        '/exercise_detail',
        arguments: exercise.id,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final exercisesState = ref.watch(filteredExercisesProvider(_searchQuery));
    final filterState = ref.watch(exerciseFilterProvider);

    return Scaffold(
      appBar: CustomAppBar(
        title: widget.allowSelection ? 'Select Exercise' : 'Exercise Library',
        bottom: TabBar(
          controller: _tabController,
          onTap: (index) {
            final category = _getCategoryFromTabIndex(index);
            ref.read(exerciseFilterProvider.notifier).setCategory(category);
          },
          tabs: _getTabs().map((tab) => Tab(text: tab)).toList(),
        ),
      ),
      body: Column(
        children: [
          // Search Bar
          Container(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search exercises...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),

          // Filter Chips
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: FilterChipsWidget(
              selectedMuscleGroups: filterState.muscleGroups,
              selectedEquipment: filterState.equipment,
              onMuscleGroupChanged: (muscleGroup) {
                ref.read(exerciseFilterProvider.notifier).toggleMuscleGroup(muscleGroup);
              },
              onEquipmentChanged: (equipment) {
                ref.read(exerciseFilterProvider.notifier).toggleEquipment(equipment);
              },
            ),
          ),

          // Exercise List
          Expanded(
            child: exercisesState.when(
              data: (exercises) {
                if (exercises.isEmpty) {
                  return _buildEmptyState(context);
                }

                return _buildExerciseList(exercises);
              },
              loading: () => const LoadingWidget(message: 'Loading exercises...'),
              error: (error, stack) => ErrorDisplayWidget(
                message: 'Failed to load exercises',
                details: error.toString(),
                onRetry: () => ref.refresh(exerciseLibraryProvider),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.fitness_center,
            size: 64,
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'No exercises found',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _searchQuery.isNotEmpty
                ? 'Try adjusting your search or filters'
                : 'Exercises will appear here once available',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
            ),
          ),
          if (_searchQuery.isNotEmpty) ...[
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: () {
                _searchController.clear();
                ref.read(exerciseFilterProvider.notifier).clearFilters();
              },
              child: const Text('Clear Filters'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildExerciseList(List<Exercise> exercises) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: exercises.length,
      itemBuilder: (context, index) {
        final exercise = exercises[index];
        return ExerciseCard(
          exercise: exercise,
          onTap: () => _onExerciseTapped(exercise),
        );
      },
    );
  }
}