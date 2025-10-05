import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workout_tracker/models/exercise.dart';
import 'package:workout_tracker/providers/exercise_providers.dart';
import 'package:workout_tracker/widgets/navigation/app_bar.dart';
import 'package:workout_tracker/widgets/exercise/advanced_exercise_search_widget.dart';
import 'package:workout_tracker/screens/exercise/exercise_detail_screen.dart';

/// Enhanced exercise library screen with advanced search and filtering
class EnhancedExerciseLibraryScreen extends ConsumerStatefulWidget {
  /// Allow exercise selection mode
  final bool allowSelection;

  /// Callback when exercise is selected
  final Function(Exercise)? onExerciseSelected;

  /// Allow multiple selection
  final bool allowMultipleSelection;

  /// Maximum number of selections
  final int? maxSelections;

  const EnhancedExerciseLibraryScreen({
    super.key,
    this.allowSelection = false,
    this.onExerciseSelected,
    this.allowMultipleSelection = false,
    this.maxSelections,
  });

  @override
  ConsumerState<EnhancedExerciseLibraryScreen> createState() => _EnhancedExerciseLibraryScreenState();
}

class _EnhancedExerciseLibraryScreenState extends ConsumerState<EnhancedExerciseLibraryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedCategory = 'All';
  bool _showFavoritesOnly = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _getTabs().length, vsync: this);
    _tabController.addListener(_onTabChanged);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<Tab> _getTabs() {
    return [
      const Tab(text: 'All', icon: Icon(Icons.fitness_center)),
      const Tab(text: 'Favorites', icon: Icon(Icons.favorite)),
      const Tab(text: 'Recent', icon: Icon(Icons.history)),
      const Tab(text: 'Popular', icon: Icon(Icons.trending_up)),
    ];
  }

  void _onTabChanged() {
    if (_tabController.indexIsChanging) return;

    setState(() {
      switch (_tabController.index) {
        case 0:
          _selectedCategory = 'All';
          _showFavoritesOnly = false;
          break;
        case 1:
          _showFavoritesOnly = true;
          break;
        case 2:
          _selectedCategory = 'Recent';
          break;
        case 3:
          _selectedCategory = 'Popular';
          break;
      }
    });
  }

  void _onExerciseSelected(Exercise exercise) {
    if (widget.allowSelection && widget.onExerciseSelected != null) {
      widget.onExerciseSelected!(exercise);
      if (!widget.allowMultipleSelection) {
        Navigator.pop(context);
      }
    } else {
      // Navigate to exercise details
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ExerciseDetailScreen(exerciseId: exercise.id),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: CustomAppBar(
        title: 'Exercise Library',
        showBackButton: true,
        bottom: TabBar(
          controller: _tabController,
          tabs: _getTabs(),
          isScrollable: true,
          tabAlignment: TabAlignment.center,
        ),
        actions: [
          if (widget.allowSelection && widget.allowMultipleSelection)
            IconButton(
              onPressed: () {
                // Handle multiple selection completion
                Navigator.pop(context);
              },
              icon: const Icon(Icons.check),
              tooltip: 'Done',
            ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // All exercises tab
          _buildAllExercisesTab(),

          // Favorites tab
          _buildFavoritesTab(),

          // Recent tab
          _buildRecentTab(),

          // Popular tab
          _buildPopularTab(),
        ],
      ),
    );
  }

  Widget _buildAllExercisesTab() {
    ExerciseSearchCriteria initialCriteria = const ExerciseSearchCriteria();

    // Apply category filter if selected
    if (_selectedCategory != 'All' && _selectedCategory != 'Recent' && _selectedCategory != 'Popular') {
      initialCriteria = initialCriteria.copyWith(
        categories: [_selectedCategory.toLowerCase()],
      );
    }

    return AdvancedExerciseSearchWidget(
      onExerciseSelected: _onExerciseSelected,
      initialCriteria: initialCriteria,
      showFiltersByDefault: false,
      allowMultipleSelection: widget.allowMultipleSelection,
      maxSelections: widget.maxSelections,
    );
  }

  Widget _buildFavoritesTab() {
    final favoritesProvider = ref.watch(favoriteExercisesProvider);

    return favoritesProvider.when(
      data: (exercises) {
        if (exercises.isEmpty) {
          return _buildEmptyFavoritesState();
        }

        return _buildExerciseGrid(exercises);
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => _buildErrorState(error.toString()),
    );
  }

  Widget _buildRecentTab() {
    final recentExercises = ref.watch(recentlyUsedExercisesProvider);

    return recentExercises.when(
      data: (exercises) {
        if (exercises.isEmpty) {
          return _buildEmptyRecentState();
        }

        return _buildExerciseGrid(exercises);
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => _buildErrorState(error.toString()),
    );
  }

  Widget _buildPopularTab() {
    final popularExercises = ref.watch(popularExercisesProvider);

    return popularExercises.when(
      data: (exercises) {
        if (exercises.isEmpty) {
          return _buildEmptyPopularState();
        }

        return _buildExerciseGrid(exercises);
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => _buildErrorState(error.toString()),
    );
  }

  Widget _buildExerciseGrid(List<Exercise> exercises) {
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 1.2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final exercise = exercises[index];
                return _buildExerciseCard(exercise);
              },
              childCount: exercises.length,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildExerciseCard(Exercise exercise) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => _onExerciseSelected(exercise),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Exercise icon/image placeholder
              Container(
                height: 60,
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Icon(
                    _getExerciseIcon(exercise.category),
                    size: 32,
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
              ),

              const SizedBox(height: 8),

              // Exercise name
              Expanded(
                child: Text(
                  exercise.name,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),

              // Category and difficulty
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: colorScheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      exercise.category,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSecondaryContainer,
                        fontSize: 10,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    exercise.difficulty,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colorScheme.outline,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyFavoritesState() {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.favorite_border,
            size: 64,
            color: colorScheme.onSurface.withValues(alpha: 0.3),
          ),
          const SizedBox(height: 16),
          Text(
            'No favorite exercises',
            style: theme.textTheme.titleLarge?.copyWith(
              color: colorScheme.onSurface.withValues(alpha: 0.5),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add exercises to favorites to see them here',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurface.withValues(alpha: 0.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyRecentState() {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.history,
            size: 64,
            color: colorScheme.onSurface.withValues(alpha: 0.3),
          ),
          const SizedBox(height: 16),
          Text(
            'No recent exercises',
            style: theme.textTheme.titleLarge?.copyWith(
              color: colorScheme.onSurface.withValues(alpha: 0.5),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Start exercising to see your recent activities',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurface.withValues(alpha: 0.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyPopularState() {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.trending_up,
            size: 64,
            color: colorScheme.onSurface.withValues(alpha: 0.3),
          ),
          const SizedBox(height: 16),
          Text(
            'No popular exercises yet',
            style: theme.textTheme.titleLarge?.copyWith(
              color: colorScheme.onSurface.withValues(alpha: 0.5),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Popular exercises will appear here as you work out',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurface.withValues(alpha: 0.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String error) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 64,
            color: colorScheme.error,
          ),
          const SizedBox(height: 16),
          Text(
            'Something went wrong',
            style: theme.textTheme.titleLarge?.copyWith(
              color: colorScheme.error,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            error,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurface.withValues(alpha: 0.7),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => setState(() {}),
            child: const Text('Try Again'),
          ),
        ],
      ),
    );
  }

  IconData _getExerciseIcon(String category) {
    switch (category.toLowerCase()) {
      case 'strength':
        return Icons.fitness_center;
      case 'cardio':
        return Icons.directions_run;
      case 'bodyweight':
        return Icons.accessibility_new;
      case 'time_based':
        return Icons.timer;
      case 'flexibility':
        return Icons.self_improvement;
      default:
        return Icons.fitness_center;
    }
  }
}

/// Provider for recently used exercises
final recentlyUsedExercisesProvider = FutureProvider<List<Exercise>>((ref) async {
  final exerciseLibrary = ref.watch(exerciseLibraryServiceProvider);
  final allExercises = await exerciseLibrary.getAllExercises();

  // Sort by last used date and take recent ones
  final recentExercises = allExercises
      .where((e) => e.lastUsed != null)
      .toList()
    ..sort((a, b) => b.lastUsed!.compareTo(a.lastUsed!));

  return recentExercises.take(20).toList();
});

/// Provider for popular exercises
final popularExercisesProvider = FutureProvider<List<Exercise>>((ref) async {
  final exerciseLibrary = ref.watch(exerciseLibraryServiceProvider);
  final allExercises = await exerciseLibrary.getAllExercises();

  // Sort by usage count and take popular ones
  final popularExercises = allExercises
      .where((e) => e.usageCount > 0)
      .toList()
    ..sort((a, b) => b.usageCount.compareTo(a.usageCount));

  return popularExercises.take(20).toList();
});