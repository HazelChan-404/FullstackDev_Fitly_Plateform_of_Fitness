import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workout_tracker/providers/exercise_providers_mock.dart';
import 'package:workout_tracker/widgets/app_bar.dart';
import 'package:workout_tracker/widgets/bottom_navigation.dart';
import 'package:workout_tracker/widgets/loading_widget.dart';
import 'package:workout_tracker/widgets/error_widget.dart';
import 'package:workout_tracker/widgets/primary_button.dart';

/// Enhanced exercise library screen with search, filtering, and details
class ExerciseLibraryScreen extends ConsumerStatefulWidget {
  const ExerciseLibraryScreen({super.key});

  @override
  ConsumerState<ExerciseLibraryScreen> createState() => _ExerciseLibraryScreenState();
}

class _ExerciseLibraryScreenState extends ConsumerState<ExerciseLibraryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String? _selectedCategory;
  String? _selectedMuscleGroup;
  String? _selectedEquipment;
  bool _showFilters = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final searchParams = ExerciseSearchParams(
      searchQuery: _searchController.text.isEmpty ? null : _searchController.text,
      category: _selectedCategory,
      muscleGroup: _selectedMuscleGroup,
      equipment: _selectedEquipment,
    );

    final exercisesAsync = ref.watch(exerciseSearchProvider(searchParams));
    final categoriesAsync = ref.watch(exerciseCategoriesProvider);
    final muscleGroupsAsync = ref.watch(muscleGroupsProvider);
    final equipmentTypesAsync = ref.watch(equipmentTypesProvider);

    return Scaffold(
      appBar: AppAppBar(
        title: 'Exercise Library',
        actions: [
          IconButton(
            icon: Icon(_showFilters ? Icons.filter_list_off : Icons.filter_list),
            onPressed: () {
              setState(() {
                _showFilters = !_showFilters;
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Container(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search exercises...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (value) {
                setState(() {});
              },
            ),
          ),

          // Filters section
          if (_showFilters) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Filters',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  _buildFilterSection(
                    context,
                    'Category',
                    categoriesAsync,
                    _selectedCategory,
                    (value) => setState(() => _selectedCategory = value),
                  ),
                  const SizedBox(height: 12),
                  _buildFilterSection(
                    context,
                    'Muscle Group',
                    muscleGroupsAsync,
                    _selectedMuscleGroup,
                    (value) => setState(() => _selectedMuscleGroup = value),
                  ),
                  const SizedBox(height: 12),
                  _buildFilterSection(
                    context,
                    'Equipment',
                    equipmentTypesAsync,
                    _selectedEquipment,
                    (value) => setState(() => _selectedEquipment = value),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            setState(() {
                              _selectedCategory = null;
                              _selectedMuscleGroup = null;
                              _selectedEquipment = null;
                            });
                          },
                          child: const Text('Clear Filters'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Divider(),
          ],

          // Active filters display
          if (_hasActiveFilters()) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Wrap(
                spacing: 8,
                children: [
                  if (_selectedCategory != null)
                    _buildFilterChip(
                      context,
                      _selectedCategory!,
                      () => setState(() => _selectedCategory = null),
                    ),
                  if (_selectedMuscleGroup != null)
                    _buildFilterChip(
                      context,
                      _selectedMuscleGroup!,
                      () => setState(() => _selectedMuscleGroup = null),
                    ),
                  if (_selectedEquipment != null)
                    _buildFilterChip(
                      context,
                      _selectedEquipment!,
                      () => setState(() => _selectedEquipment = null),
                    ),
                ],
              ),
            ),
            const Divider(),
          ],

          // Exercise list
          Expanded(
            child: exercisesAsync.when(
              data: (exercises) => _buildExerciseList(context, exercises),
              loading: () => const LoadingWidget(message: 'Loading exercises...'),
              error: (error, stackTrace) => AppErrorWidget(
                message: error.toString(),
                onRetry: () => ref.refresh(exerciseSearchProvider(searchParams)),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: const AppBottomNavigation(currentIndex: 1),
    );
  }

  Widget _buildFilterSection(
    BuildContext context,
    String title,
    List<String> options,
    String? selectedValue,
    Function(String?) onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: options.map((option) {
            final isSelected = selectedValue == option;
            return FilterChip(
              label: Text(option),
              selected: isSelected,
              onSelected: (selected) {
                onChanged(selected ? option : null);
              },
              backgroundColor: Colors.grey[200],
              selectedColor: Theme.of(context).primaryColor.withValues(alpha: 0.2),
              checkmarkColor: Theme.of(context).primaryColor,
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildFilterChip(BuildContext context, String label, VoidCallback onDeleted) {
    return InputChip(
      label: Text(label),
      deleteIcon: const Icon(Icons.close, size: 16),
      onDeleted: onDeleted,
      backgroundColor: Theme.of(context).primaryColor.withValues(alpha: 0.1),
      deleteIconColor: Theme.of(context).primaryColor,
      labelStyle: TextStyle(
        color: Theme.of(context).primaryColor,
        fontSize: 12,
      ),
    );
  }

  bool _hasActiveFilters() {
    return _selectedCategory != null ||
        _selectedMuscleGroup != null ||
        _selectedEquipment != null;
  }

  Widget _buildExerciseList(BuildContext context, List<SimpleExercise> exercises) {
    if (exercises.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.sports,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'No exercises found',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Try adjusting your search or filters',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            if (_hasActiveFilters()) ...[
              const SizedBox(height: 24),
              PrimaryButton(
                text: 'Clear Filters',
                onPressed: () {
                  setState(() {
                    _selectedCategory = null;
                    _selectedMuscleGroup = null;
                    _selectedEquipment = null;
                  });
                },
              ),
            ],
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: exercises.length,
      itemBuilder: (context, index) {
        final exercise = exercises[index];
        return _buildExerciseCard(context, exercise);
      },
    );
  }

  Widget _buildExerciseCard(BuildContext context, SimpleExercise exercise) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _showExerciseDetails(context, exercise),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      exercise.name,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _getCategoryColor(exercise.category).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      exercise.category.toUpperCase(),
                      style: TextStyle(
                        color: _getCategoryColor(exercise.category),
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                exercise.description,
                style: Theme.of(context).textTheme.bodyMedium,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    Icons.fitness_center,
                    size: 16,
                    color: Colors.grey[600],
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      exercise.muscleGroups.join(', '),
                      style: Theme.of(context).textTheme.bodySmall,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (exercise.equipment != null) ...[
                    Icon(
                      Icons.hardware,
                      size: 16,
                      color: Colors.grey[600],
                    ),
                    const SizedBox(width: 4),
                    Text(
                      exercise.equipment!,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'strength':
        return Colors.blue;
      case 'cardio':
        return Colors.red;
      case 'core':
        return Colors.green;
      case 'flexibility':
        return Colors.purple;
      case 'balance':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  void _showExerciseDetails(BuildContext context, SimpleExercise exercise) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.8,
        maxChildSize: 0.95,
        builder: (context, scrollController) => Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      exercise.name,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _getCategoryColor(exercise.category).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      exercise.category.toUpperCase(),
                      style: TextStyle(
                        color: _getCategoryColor(exercise.category),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                exercise.description,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 16),
              Text(
                'Instructions',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                exercise.instructions,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 16),
              _buildDetailSection(
                context,
                'Muscle Groups',
                exercise.muscleGroups,
                Icons.fitness_center,
              ),
              if (exercise.equipment != null) ...[
                const SizedBox(height: 16),
                _buildDetailSection(
                  context,
                  'Equipment',
                  [exercise.equipment!],
                  Icons.hardware,
                ),
              ],
              const SizedBox(height: 16),
              const Spacer(),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Close'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('${exercise.name} added to workout!'),
                            backgroundColor: Colors.green,
                          ),
                        );
                      },
                      child: const Text('Add to Workout'),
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

  Widget _buildDetailSection(BuildContext context, String title, List<String> items, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              icon,
              size: 20,
              color: Theme.of(context).primaryColor,
            ),
            const SizedBox(width: 8),
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: items.map((item) {
            return Chip(
              label: Text(item),
              backgroundColor: Colors.grey[200],
              labelStyle: Theme.of(context).textTheme.bodySmall,
            );
          }).toList(),
        ),
      ],
    );
  }
}