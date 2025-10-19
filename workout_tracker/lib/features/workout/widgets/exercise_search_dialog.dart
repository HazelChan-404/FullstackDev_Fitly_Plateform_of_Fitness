import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workout_tracker/database/app_database.dart';
import 'package:workout_tracker/models/exercise.dart' as models;
import 'package:workout_tracker/providers/exercise_providers.dart';
import 'package:workout_tracker/features/workout/widgets/custom_exercise_dialog.dart';

class ExerciseSearchDialog extends ConsumerStatefulWidget {
  const ExerciseSearchDialog({super.key});

  @override
  ConsumerState<ExerciseSearchDialog> createState() => _ExerciseSearchDialogState();
}

class _ExerciseSearchDialogState extends ConsumerState<ExerciseSearchDialog> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String? _selectedCategory;
  bool? _isUserCreated;

  @override
  void initState() {
    super.initState();
    // Load exercises when dialog opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // TODO: Initialize and load exercises
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<models.Exercise> get _filteredExercises {
    final exerciseState = ref.read(exerciseFilterNotifierProvider);

    List<models.Exercise> exercises = exerciseState.filteredExercises;

    // Apply category filter
    if (_selectedCategory != null) {
      exercises = exercises.where((e) => e.category == _selectedCategory).toList();
    }

    // Apply user-created filter
    if (_isUserCreated != null) {
      exercises = exercises.where((e) => e.isUserCreated == _isUserCreated).toList();
    }

    return exercises;
  }

  void _performSearch() {
    final filterNotifier = ref.read(exerciseFilterNotifierProvider.notifier);

    // Update search query in the filter notifier
    if (_searchQuery.isNotEmpty) {
      filterNotifier.updateSearchQuery(_searchQuery);
    }

    // Apply category filter if selected
    if (_selectedCategory != null) {
      filterNotifier.updateCategories([_selectedCategory!]);
    }

    // Trigger UI update
    setState(() {});
  }

  void _clearFilters() {
    setState(() {
      _searchController.clear();
      _searchQuery = '';
      _selectedCategory = null;
      _isUserCreated = null;
    });

    // Clear filters in the notifier
    final filterNotifier = ref.read(exerciseFilterNotifierProvider.notifier);
    filterNotifier.clearFilters();
  }

  void _showCreateExerciseDialog() async {
    final exercise = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => CustomExerciseDialog(
          initialExerciseName: _searchQuery.isNotEmpty ? _searchQuery : null,
          onExerciseCreated: (exercise) {
            // Callback not used in full-screen mode, return via Navigator.pop
          },
        ),
        fullscreenDialog: true,
      ),
    );

    // If an exercise was created, close the search dialog and return it
    if (exercise != null && mounted) {
      Navigator.of(context).pop(exercise);
    }
  }

  Widget _buildExerciseList() {
    final exerciseState = ref.watch(exerciseFilterNotifierProvider);
    final exercises = _filteredExercises;
    
    // Show loading state
    if (exerciseState.isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }
    
    // Show error state
    if (exerciseState.error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              'Error loading exercises',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.red.shade600,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              exerciseState.error!,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.red.shade500,
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }
    
    // Show empty state
    if (exercises.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 64,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              'No exercises found',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.grey.shade600,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              exerciseState.hasActiveFilters 
                  ? 'Try adjusting your filters'
                  : 'No exercises available in the database',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey.shade500,
                  ),
            ),
            if (_searchQuery.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                'Create "$_searchQuery" as a new exercise?',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.blue.shade600,
                      fontWeight: FontWeight.w500,
                    ),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: () => _showCreateExerciseDialog(),
                icon: const Icon(Icons.add),
                label: const Text('Create Exercise'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade600,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
              ),
            ] else if (!exerciseState.hasActiveFilters) ...[
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => _showCreateExerciseDialog(),
                icon: const Icon(Icons.add),
                label: const Text('Create New Exercise'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade600,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
              ),
            ],
          ],
        ),
      );
    }
    
    return ListView.builder(
      itemCount: exercises.length,
      itemBuilder: (context, index) {
        final exercise = exercises[index];
        return _ExerciseListItem(
          exercise: exercise,
          onTap: () {
            Navigator.pop(context, exercise);
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog.fullscreen(
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Add Exercise'),
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.pop(context),
          ),
          toolbarHeight: 48, // Reduced from 56 to make banner smaller
          titleSpacing: 8, // Reduced title spacing
          actions: [
            if (_searchQuery.isNotEmpty || _selectedCategory != null || _isUserCreated != null)
              TextButton.icon(
                onPressed: _clearFilters,
                icon: const Icon(Icons.clear_all),
                label: const Text('Clear'),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8), // Reduced padding
                  minimumSize: const Size(0, 32), // Smaller minimum size
                ),
              ),
          ],
        ),
        body: Column(
          children: [
            // Search and filters
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 6), // Reduced vertical padding
              child: Column(
                children: [
                  // Search bar
                  TextField(
                    controller: _searchController,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.black87,
                      fontWeight: FontWeight.w500,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Search exercises...',
                      hintStyle: TextStyle(
                        color: Colors.grey.shade500,
                        fontSize: 16,
                      ),
                      prefixIcon: Icon(Icons.search, color: Colors.blue.shade700),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: Icon(Icons.clear, color: Colors.grey.shade600),
                              onPressed: () {
                                setState(() {
                                  _searchController.clear();
                                  _searchQuery = '';
                                });
                                _performSearch();
                              },
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.blue.shade400, width: 2),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.blue.shade300, width: 2),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.blue.shade600, width: 2.5),
                      ),
                      filled: true,
                      fillColor: Colors.blue.shade50,
                      contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16), // Reduced vertical padding
                    ),
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                      });
                      _performSearch();
                    },
                  ),
                  const SizedBox(height: 4), // Reduced from 8 to 4

                  // Filter chips (multi-row wrap)
                  Wrap(
                    spacing: 4, // Reduced from 6 to 4
                    runSpacing: 4, // Reduced from 6 to 4
                    children: [
                      // My Exercises filter
                      FilterChip(
                        label: const Text('My Exercises'),
                        selected: _isUserCreated == true,
                        onSelected: (selected) {
                          setState(() {
                            _isUserCreated = selected ? true : null;
                          });
                          _performSearch();
                        },
                        backgroundColor: Colors.grey.shade100,
                        selectedColor: Colors.purple.shade100,
                        checkmarkColor: Colors.purple.shade700,
                        avatar: _isUserCreated == true
                            ? Icon(Icons.person, size: 14, color: Colors.purple.shade700)
                            : null,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        labelStyle: const TextStyle(fontSize: 12),
                      ),

                      // Strength filter
                      FilterChip(
                        label: const Text('Strength'),
                        selected: _selectedCategory == 'strength',
                        onSelected: (selected) {
                          setState(() {
                            _selectedCategory = selected ? 'strength' : null;
                          });
                          _performSearch();
                        },
                        backgroundColor: Colors.blue.shade50,
                        selectedColor: Colors.blue.shade100,
                        checkmarkColor: Colors.blue.shade700,
                        avatar: _selectedCategory == 'strength'
                            ? Icon(Icons.fitness_center, size: 14, color: Colors.blue.shade700)
                            : null,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        labelStyle: const TextStyle(fontSize: 12),
                      ),

                      // Cardio filter
                      FilterChip(
                        label: const Text('Cardio'),
                        selected: _selectedCategory == 'cardio',
                        onSelected: (selected) {
                          setState(() {
                            _selectedCategory = selected ? 'cardio' : null;
                          });
                          _performSearch();
                        },
                        backgroundColor: Colors.pink.shade50,
                        selectedColor: Colors.pink.shade100,
                        checkmarkColor: Colors.pink.shade700,
                        avatar: _selectedCategory == 'cardio'
                            ? Icon(Icons.directions_run, size: 14, color: Colors.pink.shade700)
                            : null,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        labelStyle: const TextStyle(fontSize: 12),
                      ),

                      // Bodyweight filter
                      FilterChip(
                        label: const Text('Bodyweight'),
                        selected: _selectedCategory == 'bodyweight',
                        onSelected: (selected) {
                          setState(() {
                            _selectedCategory = selected ? 'bodyweight' : null;
                          });
                          _performSearch();
                        },
                        backgroundColor: Colors.purple.shade50,
                        selectedColor: Colors.purple.shade100,
                        checkmarkColor: Colors.purple.shade700,
                        avatar: _selectedCategory == 'bodyweight'
                            ? Icon(Icons.accessibility_new, size: 14, color: Colors.purple.shade700)
                            : null,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        labelStyle: const TextStyle(fontSize: 12),
                      ),

                      // Flexibility filter
                      FilterChip(
                        label: const Text('Flexibility'),
                        selected: _selectedCategory == 'flexibility',
                        onSelected: (selected) {
                          setState(() {
                            _selectedCategory = selected ? 'flexibility' : null;
                          });
                          _performSearch();
                        },
                        backgroundColor: Colors.teal.shade50,
                        selectedColor: Colors.teal.shade100,
                        checkmarkColor: Colors.teal.shade700,
                        avatar: _selectedCategory == 'flexibility'
                            ? Icon(Icons.self_improvement, size: 14, color: Colors.teal.shade700)
                            : null,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        labelStyle: const TextStyle(fontSize: 12),
                      ),

                      // HIIT filter
                      FilterChip(
                        label: const Text('HIIT'),
                        selected: _selectedCategory == 'hiit',
                        onSelected: (selected) {
                          setState(() {
                            _selectedCategory = selected ? 'hiit' : null;
                          });
                          _performSearch();
                        },
                        backgroundColor: Colors.orange.shade50,
                        selectedColor: Colors.orange.shade100,
                        checkmarkColor: Colors.orange.shade700,
                        avatar: _selectedCategory == 'hiit'
                            ? Icon(Icons.electric_bolt, size: 14, color: Colors.orange.shade700)
                            : null,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        labelStyle: const TextStyle(fontSize: 12),
                      ),

                      // Circuit filter
                      FilterChip(
                        label: const Text('Circuit'),
                        selected: _selectedCategory == 'circuit',
                        onSelected: (selected) {
                          setState(() {
                            _selectedCategory = selected ? 'circuit' : null;
                          });
                          _performSearch();
                        },
                        backgroundColor: Colors.green.shade50,
                        selectedColor: Colors.green.shade100,
                        checkmarkColor: Colors.green.shade700,
                        avatar: _selectedCategory == 'circuit'
                            ? Icon(Icons.loop, size: 14, color: Colors.green.shade700)
                            : null,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        labelStyle: const TextStyle(fontSize: 12),
                      ),

                      // CrossFit filter
                      FilterChip(
                        label: const Text('CrossFit'),
                        selected: _selectedCategory == 'crossfit',
                        onSelected: (selected) {
                          setState(() {
                            _selectedCategory = selected ? 'crossfit' : null;
                          });
                          _performSearch();
                        },
                        backgroundColor: Colors.red.shade50,
                        selectedColor: Colors.red.shade100,
                        checkmarkColor: Colors.red.shade700,
                        avatar: _selectedCategory == 'crossfit'
                            ? Icon(Icons.sports_gymnastics, size: 14, color: Colors.red.shade700)
                            : null,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        labelStyle: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            // Exercise list
            Expanded(
              child: _buildExerciseList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExerciseListItem extends StatelessWidget {
  final models.Exercise exercise;
  final VoidCallback onTap;

  const _ExerciseListItem({
    required this.exercise,
    required this.onTap,
  });

  Color _getCategoryColor(String category) {
    try {
      final exerciseCategory = models.ExerciseCategory.fromString(category);
      return exerciseCategory.color;
    } catch (e) {
      return Colors.grey;
    }
  }

  IconData _getEquipmentIcon(String? equipment) {
    if (equipment == null || equipment == '[]') {
      return Icons.accessibility_new;
    }
    
    // Parse equipment JSON array and get first item
    try {
      final equipmentList = equipment.split(',').first;
      final firstEquipment = equipmentList.replaceAll('[', '').replaceAll(']', '').replaceAll('"', '').trim();
      
      switch (firstEquipment.toLowerCase()) {
        case 'barbell':
          return Icons.fitness_center;
        case 'dumbbell':
          return Icons.fitness_center;
        case 'machine':
          return Icons.precision_manufacturing;
        case 'cable':
          return Icons.cable;
        case 'bodyweight':
        case 'none':
          return Icons.accessibility_new;
        case 'stationary_bike':
          return Icons.pedal_bike;
        case 'treadmill':
          return Icons.directions_run;
        case 'elliptical':
          return Icons.sync;
        case 'rower':
          return Icons.rowing;
        case 'pull_up_bar':
          return Icons.horizontal_rule;
        case 'yoga_mat':
          return Icons.self_improvement;
        case 'timer':
          return Icons.timer;
        default:
          return Icons.fitness_center;
      }
    } catch (e) {
      return Icons.fitness_center;
    }
  }

  IconData _getExerciseTypeIcon(String exerciseType) {
    try {
      final type = models.ExerciseType.fromJson(exerciseType);
      return type.icon;
    } catch (e) {
      return Icons.fitness_center;
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoryColor = _getCategoryColor(exercise.category);
    final exerciseType = models.ExerciseType.fromJson(exercise.exerciseType);
    
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Exercise icon
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: categoryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  _getEquipmentIcon(exercise.equipment),
                  color: categoryColor,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              
              // Exercise info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            exercise.name,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                        ),
                        if (exercise.isUserCreated == true) ...[
                          Icon(
                            Icons.person,
                            size: 16,
                            color: Colors.blue.shade600,
                          ),
                          const SizedBox(width: 4),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        // Category chip
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: categoryColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            exercise.category,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: categoryColor,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        
                        // Exercise type icon and name
                        Icon(
                          _getExerciseTypeIcon(exercise.exerciseType),
                          size: 16,
                          color: Colors.grey.shade600,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          exerciseType.displayName,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Colors.grey.shade600,
                              ),
                        ),
                      ],
                    ),
                    if (exercise.description.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        exercise.description,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey.shade500,
                            ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              
              // Add button
              Icon(
                Icons.add_circle,
                color: Colors.green.shade600,
                size: 28,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
