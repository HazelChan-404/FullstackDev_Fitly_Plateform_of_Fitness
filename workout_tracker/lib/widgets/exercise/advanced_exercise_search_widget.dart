import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workout_tracker/services/exercise_library.dart';
import 'package:workout_tracker/widgets/exercise/exercise_card.dart';

/// Advanced exercise search and filter widget
class AdvancedExerciseSearchWidget extends ConsumerStatefulWidget {
  /// Callback when exercise is selected
  final Function(Exercise) onExerciseSelected;

  /// Initial search criteria
  final ExerciseSearchCriteria? initialCriteria;

  /// Whether to show filters panel by default
  final bool showFiltersByDefault;

  /// Whether to allow multiple selection
  final bool allowMultipleSelection;

  /// Maximum number of selections allowed
  final int? maxSelections;

  const AdvancedExerciseSearchWidget({
    super.key,
    required this.onExerciseSelected,
    this.initialCriteria,
    this.showFiltersByDefault = false,
    this.allowMultipleSelection = false,
    this.maxSelections,
  });

  @override
  ConsumerState<AdvancedExerciseSearchWidget> createState() => _AdvancedExerciseSearchWidgetState();
}

class _AdvancedExerciseSearchWidgetState extends ConsumerState<AdvancedExerciseSearchWidget> {
  late TextEditingController _searchController;
  late FocusNode _searchFocusNode;
  ExerciseSearchCriteria _criteria = const ExerciseSearchCriteria();
  List<Exercise> _exercises = [];
  List<Exercise> _selectedExercises = [];
  List<String> _suggestions = [];
  bool _isLoading = false;
  bool _showFilters = false;
  bool _showSuggestions = false;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _searchFocusNode = FocusNode();
    _criteria = widget.initialCriteria ?? const ExerciseSearchCriteria();
    _showFilters = widget.showFiltersByDefault;
    _loadExercises();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadExercises() async {
    setState(() => _isLoading = true);

    try {
      final libraryService = ref.read(exerciseLibraryServiceProvider);
      final exercises = await libraryService.advancedSearchExercises(_criteria);

      setState(() {
        _exercises = exercises;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error searching exercises: $e')),
        );
      }
    }
  }

  Future<void> _onSearchChanged(String query) async {
    _criteria = _criteria.copyWith(query: query.isEmpty ? null : query);
    await _loadExercises();

    // Load suggestions if query is short
    if (query.length >= 2 && query.length <= 4) {
      _loadSuggestions(query);
    } else {
      setState(() => _suggestions = []);
    }
  }

  Future<void> _loadSuggestions(String query) async {
    try {
      final libraryService = ref.read(exerciseLibraryServiceProvider);
      final suggestions = await libraryService.getSearchSuggestions(query);
      setState(() => _suggestions = suggestions);
    } catch (e) {
      debugPrint('Error loading suggestions: $e');
    }
  }

  void _onSuggestionSelected(String suggestion) {
    _searchController.text = suggestion;
    _searchFocusNode.unfocus();
    _onSearchChanged(suggestion);
    setState(() => _showSuggestions = false);
  }

  void _onFilterChanged() {
    _loadExercises();
  }

  void _toggleFilters() {
    setState(() => _showFilters = !_showFilters);
  }

  void _onExerciseTapped(Exercise exercise) {
    if (widget.allowMultipleSelection) {
      _toggleExerciseSelection(exercise);
    } else {
      widget.onExerciseSelected(exercise);
    }
  }

  void _toggleExerciseSelection(Exercise exercise) {
    setState(() {
      if (_selectedExercises.contains(exercise)) {
        _selectedExercises.remove(exercise);
      } else {
        if (widget.maxSelections == null ||
            _selectedExercises.length < widget.maxSelections!) {
          _selectedExercises.add(exercise);
        }
      }
    });
  }

  void _onSortChanged(ExerciseSortBy? sortBy) {
    if (sortBy != null) {
      _criteria = _criteria.copyWith(sortBy: sortBy);
      _onFilterChanged();
    }
  }

  void _onSortDirectionChanged() {
    _criteria = _criteria.copyWith(sortAscending: !_criteria.sortAscending);
    _onFilterChanged();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      children: [
        // Search bar with filters toggle
        Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Search input
              TextField(
                controller: _searchController,
                focusNode: _searchFocusNode,
                decoration: InputDecoration(
                  hintText: 'Search exercises...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_searchController.text.isNotEmpty)
                        IconButton(
                          onPressed: () {
                            _searchController.clear();
                            _onSearchChanged('');
                          },
                          icon: const Icon(Icons.clear),
                        ),
                      IconButton(
                        onPressed: _toggleFilters,
                        icon: Icon(
                          _showFilters ? Icons.filter_list_off : Icons.filter_list,
                        ),
                      ),
                    ],
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: colorScheme.primary),
                  ),
                ),
                onChanged: _onSearchChanged,
                onTap: () {
                  if (_suggestions.isNotEmpty) {
                    setState(() => _showSuggestions = true);
                  }
                },
              ),

              // Search suggestions
              if (_showSuggestions && _suggestions.isNotEmpty) ...[
                const SizedBox(height: 8),
                Container(
                  height: 200,
                  decoration: BoxDecoration(
                    color: colorScheme.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: colorScheme.outline),
                  ),
                  child: ListView.builder(
                    itemCount: _suggestions.length,
                    itemBuilder: (context, index) {
                      final suggestion = _suggestions[index];
                      return ListTile(
                        dense: true,
                        leading: const Icon(Icons.search, size: 20),
                        title: Text(suggestion),
                        onTap: () => _onSuggestionSelected(suggestion),
                      );
                    },
                  ),
                ),
              ],

              // Sort options
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    Icons.sort,
                    size: 20,
                    color: colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Sort by:',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: ExerciseSortBy.values.map((sortBy) {
                          final isSelected = _criteria.sortBy == sortBy;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: FilterChip(
                              label: Text(_getSortByDisplayName(sortBy)),
                              selected: isSelected,
                              onSelected: (selected) {
                                if (selected) _onSortChanged(sortBy);
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: _onSortDirectionChanged,
                    icon: Icon(
                      _criteria.sortAscending
                          ? Icons.arrow_upward
                          : Icons.arrow_downward,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // Filters panel
        if (_showFilters) ...[
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colorScheme.surfaceVariant,
              borderRadius: BorderRadius.circular(12),
            ),
            child: ExerciseFiltersWidget(
              criteria: _criteria,
              onCriteriaChanged: (newCriteria) {
                _criteria = newCriteria;
                _onFilterChanged();
              },
            ),
          ),
          const SizedBox(height: 16),
        ],

        // Multiple selection summary
        if (widget.allowMultipleSelection && _selectedExercises.isNotEmpty) ...[
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colorScheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: colorScheme.primary.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.check_circle,
                  color: colorScheme.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${_selectedExercises.length} exercise${_selectedExercises.length == 1 ? '' : 's'} selected',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (_selectedExercises.isNotEmpty)
                  TextButton(
                    onPressed: () {
                      widget.onExerciseSelected(_selectedExercises.first);
                    },
                    child: const Text('Done'),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],

        // Results section
        Expanded(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _exercises.isEmpty
                  ? _buildEmptyState(context)
                  : _buildExerciseList(context),
        ),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: 64,
            color: colorScheme.onSurface.withValues(alpha: 0.3),
          ),
          const SizedBox(height: 16),
          Text(
            'No exercises found',
            style: theme.textTheme.titleLarge?.copyWith(
              color: colorScheme.onSurface.withValues(alpha: 0.5),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Try adjusting your search or filters',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurface.withValues(alpha: 0.5),
            ),
          ),
          const SizedBox(height: 16),
          TextButton.icon(
            onPressed: () {
              setState(() {
                _criteria = const ExerciseSearchCriteria();
                _searchController.clear();
                _selectedExercises.clear();
              });
              _loadExercises();
            },
            icon: const Icon(Icons.refresh),
            label: const Text('Clear all'),
          ),
        ],
      ),
    );
  }

  Widget _buildExerciseList(BuildContext context) {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: _exercises.length,
      itemBuilder: (context, index) {
        final exercise = _exercises[index];
        final isSelected = _selectedExercises.contains(exercise);

        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: ExerciseCard(
            exercise: exercise,
            onTap: () => _onExerciseTapped(exercise),
            trailing: widget.allowMultipleSelection
                ? Checkbox(
                    value: isSelected,
                    onChanged: (_) => _toggleExerciseSelection(exercise),
                  )
                : null,
            selected: isSelected,
          ),
        );
      },
    );
  }

  String _getSortByDisplayName(ExerciseSortBy sortBy) {
    switch (sortBy) {
      case ExerciseSortBy.name:
        return 'Name';
      case ExerciseSortBy.category:
        return 'Category';
      case ExerciseSortBy.difficulty:
        return 'Difficulty';
      case ExerciseSortBy.favorite:
        return 'Favorites';
      case ExerciseSortBy.recentlyUsed:
        return 'Recent';
      case ExerciseSortBy.mostUsed:
        return 'Popular';
    }
  }
}

/// Exercise filters widget
class ExerciseFiltersWidget extends StatefulWidget {
  final ExerciseSearchCriteria criteria;
  final Function(ExerciseSearchCriteria) onCriteriaChanged;

  const ExerciseFiltersWidget({
    super.key,
    required this.criteria,
    required this.onCriteriaChanged,
  });

  @override
  State<ExerciseFiltersWidget> createState() => _ExerciseFiltersWidgetState();
}

class _ExerciseFiltersWidgetState extends State<ExerciseFiltersWidget> {
  late List<String> _selectedCategories;
  late List<String> _selectedMuscleGroups;
  late List<String> _selectedEquipment;
  late List<ExerciseDifficulty> _selectedDifficulties;
  late bool? _requiresEquipment;

  @override
  void initState() {
    super.initState();
    _selectedCategories = widget.criteria.categories?.toList() ?? [];
    _selectedMuscleGroups = widget.criteria.muscleGroups?.toList() ?? [];
    _selectedEquipment = widget.criteria.equipment?.toList() ?? [];
    _selectedDifficulties = widget.criteria.difficultyLevels?.toList() ?? [];
    _requiresEquipment = widget.criteria.requiresEquipment;
  }

  void _updateCriteria() {
    widget.onCriteriaChanged(
      widget.criteria.copyWith(
        categories: _selectedCategories.isEmpty ? null : _selectedCategories,
        muscleGroups: _selectedMuscleGroups.isEmpty ? null : _selectedMuscleGroups,
        equipment: _selectedEquipment.isEmpty ? null : _selectedEquipment,
        difficultyLevels: _selectedDifficulties.isEmpty ? null : _selectedDifficulties,
        requiresEquipment: _requiresEquipment,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final libraryService = ref.read(exerciseLibraryServiceProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Equipment requirement
        Row(
          children: [
            Expanded(
              child: FilterChip(
                label: const Text('Equipment Only'),
                selected: _requiresEquipment == true,
                onSelected: (selected) {
                  setState(() {
                    _requiresEquipment = selected ? true : null;
                  });
                  _updateCriteria();
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: FilterChip(
                label: const Text('Bodyweight Only'),
                selected: _requiresEquipment == false,
                onSelected: (selected) {
                  setState(() {
                    _requiresEquipment = selected ? false : null;
                  });
                  _updateCriteria();
                },
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        // Categories
        Text(
          'Categories',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: libraryService.getAllCategories().map((category) {
            final isSelected = _selectedCategories.contains(category.name);
            return FilterChip(
              label: Text(category.displayName),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  if (selected) {
                    _selectedCategories.add(category.name);
                  } else {
                    _selectedCategories.remove(category.name);
                  }
                });
                _updateCriteria();
              },
            );
          }).toList(),
        ),

        const SizedBox(height: 16),

        // Muscle Groups
        Text(
          'Muscle Groups',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: libraryService.getAllMuscleGroups().map((muscleGroup) {
            final isSelected = _selectedMuscleGroups.contains(muscleGroup);
            return FilterChip(
              label: Text(_getMuscleGroupDisplayName(muscleGroup)),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  if (selected) {
                    _selectedMuscleGroups.add(muscleGroup);
                  } else {
                    _selectedMuscleGroups.remove(muscleGroup);
                  }
                });
                _updateCriteria();
              },
            );
          }).toList(),
        ),

        const SizedBox(height: 16),

        // Equipment
        Text(
          'Equipment',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: libraryService.getAllEquipmentTypes().map((equipment) {
            final isSelected = _selectedEquipment.contains(equipment);
            return FilterChip(
              label: Text(_getEquipmentDisplayName(equipment)),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  if (selected) {
                    _selectedEquipment.add(equipment);
                  } else {
                    _selectedEquipment.remove(equipment);
                  }
                });
                _updateCriteria();
              },
            );
          }).toList(),
        ),

        const SizedBox(height: 16),

        // Difficulty levels
        Text(
          'Difficulty',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: ExerciseDifficulty.values.map((difficulty) {
            final isSelected = _selectedDifficulties.contains(difficulty);
            return FilterChip(
              label: Text(_getDifficultyDisplayName(difficulty)),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  if (selected) {
                    _selectedDifficulties.add(difficulty);
                  } else {
                    _selectedDifficulties.remove(difficulty);
                  }
                });
                _updateCriteria();
              },
            );
          }).toList(),
        ),

        // Clear filters button
        const SizedBox(height: 16),
        Center(
          child: TextButton(
            onPressed: () {
              setState(() {
                _selectedCategories.clear();
                _selectedMuscleGroups.clear();
                _selectedEquipment.clear();
                _selectedDifficulties.clear();
                _requiresEquipment = null;
              });
              _updateCriteria();
            },
            child: const Text('Clear All Filters'),
          ),
        ),
      ],
    );
  }

  String _getMuscleGroupDisplayName(String muscleGroup) {
    return muscleGroup.split('_').map((word) =>
      word[0].toUpperCase() + word.substring(1)
    ).join(' ');
  }

  String _getEquipmentDisplayName(String equipment) {
    return equipment.split('_').map((word) =>
      word[0].toUpperCase() + word.substring(1)
    ).join(' ');
  }

  String _getDifficultyDisplayName(ExerciseDifficulty difficulty) {
    switch (difficulty) {
      case ExerciseDifficulty.beginner:
        return 'Beginner';
      case ExerciseDifficulty.intermediate:
        return 'Intermediate';
      case ExerciseDifficulty.advanced:
        return 'Advanced';
      case ExerciseDifficulty.expert:
        return 'Expert';
    }
  }
}