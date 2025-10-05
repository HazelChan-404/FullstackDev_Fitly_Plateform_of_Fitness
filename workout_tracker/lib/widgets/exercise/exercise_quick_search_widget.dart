import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workout_tracker/providers/exercise_providers.dart';
import 'package:workout_tracker/models/exercise.dart';
import 'package:workout_tracker/widgets/exercise/exercise_card.dart';

/// Quick search widget for exercise selection with shortcuts
class ExerciseQuickSearchWidget extends ConsumerStatefulWidget {
  /// Callback when exercise is selected
  final Function(Exercise) onExerciseSelected;

  /// Placeholder text for search
  final String? placeholder;

  /// Maximum number of quick suggestions
  final int maxSuggestions;

  /// Whether to show popular searches
  final bool showPopularSearches;

  const ExerciseQuickSearchWidget({
    super.key,
    required this.onExerciseSelected,
    this.placeholder = 'Quick search exercises...',
    this.maxSuggestions = 5,
    this.showPopularSearches = true,
  });

  @override
  ConsumerState<ExerciseQuickSearchWidget> createState() => _ExerciseQuickSearchWidgetState();
}

class _ExerciseQuickSearchWidgetState extends ConsumerState<ExerciseQuickSearchWidget> {
  late TextEditingController _searchController;
  late FocusNode _focusNode;
  List<Exercise> _suggestions = [];
  List<String> _popularSearches = [];
  bool _showSuggestions = false;
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _focusNode = FocusNode();
    _loadPopularSearches();
    _focusNode.addListener(_onFocusChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _loadPopularSearches() async {
    if (!widget.showPopularSearches) return;

    try {
      final popularSearches = await ref.read(popularSearchesProvider.future);
      setState(() {
        _popularSearches = popularSearches;
      });
    } catch (e) {
      debugPrint('Error loading popular searches: $e');
    }
  }

  void _onFocusChanged() {
    setState(() {
      _showSuggestions = _focusNode.hasFocus || _searchController.text.isNotEmpty;
    });
  }

  Future<void> _onSearchChanged(String query) async {
    if (query.isEmpty) {
      setState(() {
        _suggestions.clear();
        _showSuggestions = false;
      });
      return;
    }

    setState(() {
      _isSearching = true;
    });

    try {
      final searchResults = await ref.read(exerciseSearchProvider(query).future);
      setState(() {
        _suggestions = searchResults.take(widget.maxSuggestions).toList();
        _showSuggestions = true;
        _isSearching = false;
      });
    } catch (e) {
      setState(() {
        _isSearching = false;
      });
    }
  }

  void _onSuggestionSelected(Exercise exercise) {
    widget.onExerciseSelected(exercise);
    _searchController.clear();
    _focusNode.unfocus();
    setState(() {
      _suggestions.clear();
      _showSuggestions = false;
    });
  }

  void _onPopularSearchSelected(String searchQuery) {
    _searchController.text = searchQuery;
    _focusNode.unfocus();
    _onSearchChanged(searchQuery);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Search input
        TextField(
          controller: _searchController,
          focusNode: _focusNode,
          decoration: InputDecoration(
            hintText: widget.placeholder,
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _searchController.text.isNotEmpty
                ? IconButton(
                    onPressed: () {
                      _searchController.clear();
                      setState(() {
                        _suggestions.clear();
                        _showSuggestions = false;
                      });
                    },
                    icon: const Icon(Icons.clear),
                  )
                : null,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: colorScheme.primary),
            ),
          ),
          onChanged: _onSearchChanged,
        ),

        // Suggestions overlay
        if (_showSuggestions) ...[
          const SizedBox(height: 8),
          _buildSuggestionsOverlay(context),
        ],

        // Popular searches
        if (widget.showPopularSearches && _suggestions.isEmpty && !_isSearching) ...[
          const SizedBox(height: 16),
          _buildPopularSearches(context),
        ],
      ],
    );
  }

  Widget _buildSuggestionsOverlay(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (_isSearching) {
      return Container(
        height: 120,
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: colorScheme.outline),
        ),
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_suggestions.isEmpty && _searchController.text.isNotEmpty) {
      return Container(
        height: 120,
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: colorScheme.outline),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.search_off,
                size: 32,
                color: colorScheme.onSurface.withValues(alpha: 0.5),
              ),
              const SizedBox(height: 8),
              Text(
                'No exercises found',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurface.withValues(alpha: 0.5),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      constraints: const BoxConstraints(maxHeight: 300),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colorScheme.outline),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListView.builder(
        shrinkWrap: true,
        itemCount: _suggestions.length,
        itemBuilder: (context, index) {
          final exercise = _suggestions[index];
          return ListTile(
            dense: true,
            leading: CircleAvatar(
              backgroundColor: colorScheme.primaryContainer,
              child: Icon(
                _getExerciseIcon(exercise.category),
                size: 20,
                color: colorScheme.onPrimaryContainer,
              ),
            ),
            title: Text(exercise.name),
            subtitle: Text(
              '${exercise.category} • ${exercise.difficulty}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
            trailing: exercise.isFavorite
                ? Icon(
                    Icons.favorite,
                    size: 16,
                    color: Colors.red,
                  )
                : null,
            onTap: () => _onSuggestionSelected(exercise),
          );
        },
      ),
    );
  }

  Widget _buildPopularSearches(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (_popularSearches.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.trending_up,
              size: 20,
              color: colorScheme.onSurface.withValues(alpha: 0.7),
            ),
            const SizedBox(width: 8),
            Text(
              'Popular Searches',
              style: theme.textTheme.titleSmall?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: _popularSearches.map((searchTerm) {
            return ActionChip(
              label: Text(searchTerm),
              onPressed: () => _onPopularSearchSelected(searchTerm),
              avatar: const Icon(Icons.search, size: 16),
            );
          }).toList(),
        ),
      ],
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

/// Compact exercise selector for workout creation
class CompactExerciseSelector extends ConsumerWidget {
  /// Callback when exercise is selected
  final Function(Exercise) onExerciseSelected;

  /// Recently used exercises limit
  final int recentLimit;

  const CompactExerciseSelector({
    super.key,
    required this.onExerciseSelected,
    this.recentLimit = 3,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Quick search
        ExerciseQuickSearchWidget(
          onExerciseSelected: onExerciseSelected,
          placeholder: 'Add exercise...',
          maxSuggestions: 3,
        ),

        const SizedBox(height: 16),

        // Recent exercises
        ref.watch(recentlyUsedExercisesProvider).when(
          data: (recentExercises) {
            if (recentExercises.isEmpty) {
              return const SizedBox.shrink();
            }

            final limitedRecent = recentExercises.take(recentLimit).toList();

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.history,
                      size: 20,
                      color: colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Recent Exercises',
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: colorScheme.onSurface.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: limitedRecent.map((exercise) {
                    return ActionChip(
                      label: Text(exercise.name),
                      onPressed: () => onExerciseSelected(exercise),
                      avatar: CircleAvatar(
                        backgroundColor: colorScheme.primaryContainer,
                        radius: 12,
                        child: Icon(
                          _getExerciseIcon(exercise.category),
                          size: 14,
                          color: colorScheme.onPrimaryContainer,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            );
          },
          loading: () => const SizedBox.shrink(),
          error: (_, __) => const SizedBox.shrink(),
        ),
      ],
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