import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workout_tracker/database/app_database.dart';
import 'package:workout_tracker/models/exercise.dart';

class ExerciseSearchDialog extends ConsumerStatefulWidget {
  const ExerciseSearchDialog({super.key});

  @override
  ConsumerState<ExerciseSearchDialog> createState() => _ExerciseSearchDialogState();
}

class _ExerciseSearchDialogState extends ConsumerState<ExerciseSearchDialog> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String? _selectedCategory;
  String? _selectedExerciseType;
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

  List<Exercise> get _filteredExercises {
    // TODO: Get exercises from provider
    return [];
  }

  void _performSearch() {
    // TODO: Implement search with provider
  }

  void _clearFilters() {
    setState(() {
      _searchController.clear();
      _searchQuery = '';
      _selectedCategory = null;
      _selectedExerciseType = null;
      _isUserCreated = null;
    });
    // TODO: Clear search with provider
  }

  Widget _buildExerciseList() {
    // TODO: Replace with actual data from ExerciseProvider
    final exercises = _filteredExercises;
    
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
              'No exercises available',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.grey.shade600,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Database integration in progress',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey.shade500,
                  ),
            ),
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
          actions: [
            if (_searchQuery.isNotEmpty || _selectedCategory != null || 
                _selectedExerciseType != null || _isUserCreated != null)
              TextButton.icon(
                onPressed: _clearFilters,
                icon: const Icon(Icons.clear_all),
                label: const Text('Clear'),
              ),
          ],
        ),
        body: Column(
          children: [
            // Search and filters
            Padding(
              padding: const EdgeInsets.all(16),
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
                      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                    ),
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                      });
                      _performSearch();
                    },
                  ),
                  const SizedBox(height: 12),
                  
                  // Filter chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        // Category filter
                        FilterChip(
                          label: const Text('Category'),
                          selected: _selectedCategory != null,
                          onSelected: (selected) {
                            setState(() {
                              _selectedCategory = selected ? 'strength' : null;
                            });
                            _performSearch();
                          },
                          avatar: _selectedCategory != null 
                              ? const Icon(Icons.filter_list, size: 16)
                              : null,
                        ),
                        const SizedBox(width: 8),
                        
                        // Exercise type filter
                        FilterChip(
                          label: const Text('Type'),
                          selected: _selectedExerciseType != null,
                          onSelected: (selected) {
                            setState(() {
                              _selectedExerciseType = selected ? 'strength' : null;
                            });
                            _performSearch();
                          },
                          avatar: _selectedExerciseType != null 
                              ? const Icon(Icons.fitness_center, size: 16)
                              : null,
                        ),
                        const SizedBox(width: 8),
                        
                        // User-created filter
                        FilterChip(
                          label: const Text('My Exercises'),
                          selected: _isUserCreated == true,
                          onSelected: (selected) {
                            setState(() {
                              _isUserCreated = selected ? true : null;
                            });
                            _performSearch();
                          },
                          avatar: _isUserCreated == true 
                              ? const Icon(Icons.person, size: 16)
                              : null,
                        ),
                      ],
                    ),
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
  final Exercise exercise;
  final VoidCallback onTap;

  const _ExerciseListItem({
    required this.exercise,
    required this.onTap,
  });

  Color _getCategoryColor(String category) {
    try {
      final exerciseCategory = ExerciseCategory.fromString(category);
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
      final type = ExerciseType.fromJson(exerciseType);
      return type.icon;
    } catch (e) {
      return Icons.fitness_center;
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoryColor = _getCategoryColor(exercise.category);
    final exerciseType = ExerciseType.fromJson(exercise.exerciseType);
    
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
