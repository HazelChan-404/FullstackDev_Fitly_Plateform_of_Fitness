# Custom Exercise UI Technical Specifications

## Overview
This document provides detailed technical specifications for implementing the Custom Exercise UI components, including code structure, state management, and integration patterns.

## Component Architecture

### 1. Create Exercise Dialog

#### File: `workout_tracker/lib/features/workout/widgets/create_exercise_dialog.dart`

```dart
class CreateExerciseDialog extends StatefulWidget {
  final String? initialExerciseName;
  final Function(Exercise) onExerciseCreated;
  final String userId;

  const CreateExerciseDialog({
    super.key,
    this.initialExerciseName,
    required this.onExerciseCreated,
    required this.userId,
  });

  @override
  State<CreateExerciseDialog> createState() => _CreateExerciseDialogState();
}

class _CreateExerciseDialogState extends State<CreateExerciseDialog> {
  late ExerciseCreationForm _form;
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  bool _isSubmitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _form = ExerciseCreationForm();
    _nameController = TextEditingController(text: widget.initialExerciseName);
    _descriptionController = TextEditingController();
    
    if (widget.initialExerciseName != null) {
      _form.setName(widget.initialExerciseName!);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    if (!_form.isValid) return;

    setState(() {
      _isSubmitting = true;
      _error = null;
    });

    try {
      final provider = context.read<ExerciseProvider>();
      final success = await provider.createExercise(_form);
      
      if (success && mounted) {
        // Get the created exercise
        final exercise = await provider.getExerciseByName(_form.name);
        if (exercise != null) {
          widget.onExerciseCreated(exercise);
          Navigator.of(context).pop(exercise);
        }
      }
    } catch (e) {
      setState(() {
        _error = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        height: MediaQuery.of(context).size.height * 0.8,
        child: Column(
          children: [
            AppBar(
              title: Text(widget.initialExerciseName != null 
                  ? 'Create "${widget.initialExerciseName}"' 
                  : 'Create Custom Exercise'),
              leading: IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            Expanded(
              child: _buildForm(),
            ),
            _buildActions(),
          ],
        ),
      ),
    );
  }

  Widget _buildForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildNameField(),
          const SizedBox(height: 16),
          _buildCategorySelector(),
          const SizedBox(height: 16),
          _buildExerciseTypeDisplay(),
          const SizedBox(height: 16),
          _buildDescriptionField(),
          const SizedBox(height: 16),
          _buildInstructionsEditor(),
          const SizedBox(height: 16),
          _buildMuscleGroupSelector(),
          const SizedBox(height: 16),
          _buildEquipmentSelector(),
        ],
      ),
    );
  }

  Widget _buildNameField() {
    return TextFormField(
      controller: _nameController,
      decoration: InputDecoration(
        labelText: 'Exercise Name',
        hintText: 'Enter exercise name',
        errorText: _form.nameError,
        border: const OutlineInputBorder(),
      ),
      onChanged: (value) {
        _form.setName(value);
        setState(() {});
      },
    );
  }

  Widget _buildCategorySelector() {
    return ExerciseCategorySelector(
      selectedCategory: _form.category,
      onCategoryChanged: (category) {
        _form.setCategory(category);
        // Auto-select exercise type based on category
        _form.setExerciseType(_getDefaultExerciseTypeForCategory(category));
        setState(() {});
      },
    );
  }

  Widget _buildExerciseTypeDisplay() {
    return ExerciseTypeSelector(
      selectedType: _form.exerciseType,
      onTypeChanged: (type) {
        _form.setExerciseType(type);
        setState(() {});
      },
    );
  }

  Widget _buildDescriptionField() {
    return TextFormField(
      controller: _descriptionController,
      decoration: InputDecoration(
        labelText: 'Description',
        hintText: 'Describe the exercise',
        errorText: _form.descriptionError,
        border: const OutlineInputBorder(),
      ),
      maxLines: 3,
      onChanged: (value) {
        _form.setDescription(value);
        setState(() {});
      },
    );
  }

  Widget _buildInstructionsEditor() {
    return InstructionsEditor(
      instructions: _form.instructions,
      onChanged: (instructions) {
        _form.setInstructions(instructions);
        setState(() {});
      },
    );
  }

  Widget _buildMuscleGroupSelector() {
    return MuscleGroupSelector(
      selectedGroups: _form.muscleGroups,
      onChanged: (groups) {
        _form.setMuscleGroups(groups);
        setState(() {});
      },
    );
  }

  Widget _buildEquipmentSelector() {
    return EquipmentSelector(
      selectedEquipment: _form.equipment,
      onChanged: (equipment) {
        _form.setEquipment(equipment);
        setState(() {});
      },
    );
  }

  Widget _buildActions() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: ElevatedButton(
              onPressed: (_isSubmitting || !_form.isValid) ? null : _submitForm,
              child: _isSubmitting 
                  ? const CircularProgressIndicator()
                  : const Text('Create Exercise'),
            ),
          ),
        ],
      ),
    );
  }

  ExerciseType _getDefaultExerciseTypeForCategory(String category) {
    switch (category) {
      case 'strength':
      case 'crossfit':
        return ExerciseType.strength;
      case 'cardio':
        return ExerciseType.cardio;
      case 'bodyweight':
        return ExerciseType.bodyweight;
      case 'hiit':
      case 'circuit':
        return ExerciseType.hiit;
      case 'flexibility':
        return ExerciseType.bodyweight; // Default to bodyweight for flexibility
      default:
        return ExerciseType.strength;
    }
  }
}
```

### 2. Exercise Category Selector

#### File: `workout_tracker/lib/features/workout/widgets/exercise_category_selector.dart`

```dart
class ExerciseCategorySelector extends StatelessWidget {
  final String? selectedCategory;
  final Function(String) onCategoryChanged;

  const ExerciseCategorySelector({
    super.key,
    this.selectedCategory,
    required this.onCategoryChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Category',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 2.5,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
          ),
          itemCount: ExerciseCategory.values.length,
          itemBuilder: (context, index) {
            final category = ExerciseCategory.values[index];
            final isSelected = selectedCategory == category.name;
            
            return _CategoryCard(
              category: category,
              isSelected: isSelected,
              onTap: () => onCategoryChanged(category.name),
            );
          },
        ),
      ],
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final ExerciseCategory category;
  final bool isSelected;
  final VoidCallback onTap;

  const _CategoryCard({
    required this.category,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          color: isSelected 
              ? category.color.withOpacity(0.2)
              : Colors.grey.withOpacity(0.1),
          border: Border.all(
            color: isSelected ? category.color : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              category.icon,
              color: isSelected ? category.color : Colors.grey.shade600,
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              category.displayName,
              style: TextStyle(
                color: isSelected ? category.color : Colors.grey.shade700,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                fontSize: 12,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
```

### 3. Exercise Type Selector

#### File: `workout_tracker/lib/features/workout/widgets/exercise_type_selector.dart`

```dart
class ExerciseTypeSelector extends StatelessWidget {
  final ExerciseType selectedType;
  final Function(ExerciseType) onTypeChanged;

  const ExerciseTypeSelector({
    super.key,
    required this.selectedType,
    required this.onTypeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Exercise Type',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: selectedType.color.withOpacity(0.1),
            border: Border.all(color: selectedType.color),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Icon(
                selectedType.icon,
                color: selectedType.color,
                size: 24,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      selectedType.displayName,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: selectedType.color,
                      ),
                    ),
                    Text(
                      selectedType.description,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              PopupMenuButton<ExerciseType>(
                icon: Icon(Icons.edit, color: selectedType.color),
                onSelected: onTypeChanged,
                itemBuilder: (context) {
                  return ExerciseType.values.map((type) {
                    return PopupMenuItem(
                      value: type,
                      child: Row(
                        children: [
                          Icon(type.icon, color: type.color),
                          const SizedBox(width: 8),
                          Text(type.displayName),
                        ],
                      ),
                    );
                  }).toList();
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        _buildMeasurementIndicators(),
      ],
    );
  }

  Widget _buildMeasurementIndicators() {
    return Wrap(
      spacing: 8,
      children: [
        if (selectedType.usesWeight)
          _MeasurementChip(label: 'Weight', icon: Icons.fitness_center),
        if (selectedType.usesReps)
          _MeasurementChip(label: 'Reps', icon: Icons.repeat),
        if (selectedType.usesDuration)
          _MeasurementChip(label: 'Duration', icon: Icons.timer),
        if (selectedType.usesCalories)
          _MeasurementChip(label: 'Calories', icon: Icons.local_fire_department),
        if (selectedType.usesRounds)
          _MeasurementChip(label: 'Rounds', icon: Icons.loop),
        if (selectedType.usesWorkRest)
          _MeasurementChip(label: 'Intervals', icon: Icons.av_timer),
      ],
    );
  }
}

class _MeasurementChip extends StatelessWidget {
  final String label;
  final IconData icon;

  const _MeasurementChip({
    required this.label,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(icon, size: 16),
      label: Text(label),
      backgroundColor: Colors.blue.shade50,
      labelStyle: TextStyle(color: Colors.blue.shade700),
    );
  }
}
```

### 4. Muscle Group Selector

#### File: `workout_tracker/lib/features/workout/widgets/muscle_group_selector.dart`

```dart
class MuscleGroupSelector extends StatefulWidget {
  final List<String> selectedGroups;
  final Function(List<String>) onChanged;

  const MuscleGroupSelector({
    super.key,
    required this.selectedGroups,
    required this.onChanged,
  });

  @override
  State<MuscleGroupSelector> createState() => _MuscleGroupSelectorState();
}

class _MuscleGroupSelectorState extends State<MuscleGroupSelector> {
  final TextEditingController _customController = TextEditingController();
  final List<String> _availableGroups = [
    'chest', 'shoulders', 'triceps', 'biceps', 'back',
    'quadriceps', 'hamstrings', 'glutes', 'calves', 'abs',
    'core', 'cardio', 'full_body'
  ];

  @override
  void dispose() {
    _customController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Muscle Groups',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(
              '${widget.selectedGroups.length}/5 selected',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: _availableGroups.map((group) {
            final isSelected = widget.selectedGroups.contains(group);
            return FilterChip(
              label: Text(_formatGroupName(group)),
              selected: isSelected,
              onSelected: (selected) {
                final newGroups = List<String>.from(widget.selectedGroups);
                if (selected && newGroups.length < 5) {
                  newGroups.add(group);
                } else if (!selected) {
                  newGroups.remove(group);
                }
                widget.onChanged(newGroups);
              },
              backgroundColor: Colors.grey.shade100,
              selectedColor: Colors.blue.shade100,
              checkmarkColor: Colors.blue.shade700,
            );
          }).toList(),
        ),
        const SizedBox(height: 8),
        _buildCustomInput(),
      ],
    );
  }

  Widget _buildCustomInput() {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _customController,
            decoration: const InputDecoration(
              labelText: 'Custom muscle group',
              hintText: 'Enter custom group',
              border: OutlineInputBorder(),
            ),
            onSubmitted: (value) {
              if (value.trim().isNotEmpty && widget.selectedGroups.length < 5) {
                final newGroups = List<String>.from(widget.selectedGroups);
                if (!newGroups.contains(value.trim())) {
                  newGroups.add(value.trim());
                  widget.onChanged(newGroups);
                  _customController.clear();
                }
              }
            },
          ),
        ),
        const SizedBox(width: 8),
        IconButton(
          icon: const Icon(Icons.add),
          onPressed: () {
            final value = _customController.text.trim();
            if (value.isNotEmpty && widget.selectedGroups.length < 5) {
              final newGroups = List<String>.from(widget.selectedGroups);
              if (!newGroups.contains(value)) {
                newGroups.add(value);
                widget.onChanged(newGroups);
                _customController.clear();
              }
            }
          },
        ),
      ],
    );
  }

  String _formatGroupName(String group) {
    return group.split('_').map((word) => 
      word[0].toUpperCase() + word.substring(1)
    ).join(' ');
  }
}
```

### 5. Equipment Selector

#### File: `workout_tracker/lib/features/workout/widgets/equipment_selector.dart`

```dart
class EquipmentSelector extends StatefulWidget {
  final List<String> selectedEquipment;
  final Function(List<String>) onChanged;

  const EquipmentSelector({
    super.key,
    required this.selectedEquipment,
    required this.onChanged,
  });

  @override
  State<EquipmentSelector> createState() => _EquipmentSelectorState();
}

class _EquipmentSelectorState extends State<EquipmentSelector> {
  final TextEditingController _customController = TextEditingController();
  final List<String> _availableEquipment = [
    'none', 'barbell', 'dumbbells', 'bench', 'squat_rack',
    'pull_up_bar', 'dip_bars', 'kettlebell', 'resistance_bands',
    'medicine_ball', 'jump_rope', 'stationary_bike', 'treadmill',
    'elliptical', 'rowing_machine', 'yoga_mat', 'foam_roller',
    'timer', 'outdoor_bike'
  ];

  @override
  void dispose() {
    _customController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Equipment',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: _availableEquipment.map((equipment) {
            final isSelected = widget.selectedEquipment.contains(equipment);
            return FilterChip(
              label: Text(_formatEquipmentName(equipment)),
              selected: isSelected,
              onSelected: (selected) {
                final newEquipment = List<String>.from(widget.selectedEquipment);
                if (selected) {
                  newEquipment.add(equipment);
                } else {
                  newEquipment.remove(equipment);
                }
                widget.onChanged(newEquipment);
              },
              backgroundColor: Colors.grey.shade100,
              selectedColor: Colors.green.shade100,
              checkmarkColor: Colors.green.shade700,
            );
          }).toList(),
        ),
        const SizedBox(height: 8),
        _buildCustomInput(),
      ],
    );
  }

  Widget _buildCustomInput() {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _customController,
            decoration: const InputDecoration(
              labelText: 'Custom equipment',
              hintText: 'Enter custom equipment',
              border: OutlineInputBorder(),
            ),
            onSubmitted: (value) {
              if (value.trim().isNotEmpty) {
                final newEquipment = List<String>.from(widget.selectedEquipment);
                if (!newEquipment.contains(value.trim())) {
                  newEquipment.add(value.trim());
                  widget.onChanged(newEquipment);
                  _customController.clear();
                }
              }
            },
          ),
        ),
        const SizedBox(width: 8),
        IconButton(
          icon: const Icon(Icons.add),
          onPressed: () {
            final value = _customController.text.trim();
            if (value.isNotEmpty) {
              final newEquipment = List<String>.from(widget.selectedEquipment);
              if (!newEquipment.contains(value)) {
                newEquipment.add(value);
                widget.onChanged(newEquipment);
                _customController.clear();
              }
            }
          },
        ),
      ],
    );
  }

  String _formatEquipmentName(String equipment) {
    return equipment.split('_').map((word) => 
      word[0].toUpperCase() + word.substring(1)
    ).join(' ');
  }
}
```

### 6. Instructions Editor

#### File: `workout_tracker/lib/features/workout/widgets/instructions_editor.dart`

```dart
class InstructionsEditor extends StatefulWidget {
  final List<String> instructions;
  final Function(List<String>) onChanged;

  const InstructionsEditor({
    super.key,
    required this.instructions,
    required this.onChanged,
  });

  @override
  State<InstructionsEditor> createState() => _InstructionsEditorState();
}

class _InstructionsEditorState extends State<InstructionsEditor> {
  late List<TextEditingController> _controllers;

  @override
  void initState() {
    super.initState();
    _controllers = widget.instructions.map((instruction) {
      return TextEditingController(text: instruction);
    }).toList();
    
    // Ensure at least one instruction field
    if (_controllers.isEmpty) {
      _controllers.add(TextEditingController());
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Instructions',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(
              '${widget.instructions.length}/10 steps',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        const SizedBox(height: 8),
        ..._controllers.asMap().entries.map((entry) {
          final index = entry.key;
          final controller = entry.value;
          
          return _buildInstructionField(index, controller);
        }).toList(),
        if (_controllers.length < 10)
          _buildAddInstructionButton(),
      ],
    );
  }

  Widget _buildInstructionField(int index, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: Colors.blue.shade100,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '${index + 1}',
                style: TextStyle(
                  color: Colors.blue.shade700,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: controller,
              decoration: InputDecoration(
                hintText: 'Step ${index + 1}',
                border: const OutlineInputBorder(),
                counterText: '${controller.text.length}/200',
                suffixIcon: _controllers.length > 1
                    ? IconButton(
                        icon: const Icon(Icons.remove_circle_outline),
                        onPressed: () => _removeInstruction(index),
                      )
                    : null,
              ),
              maxLength: 200,
              maxLines: 2,
              onChanged: (value) => _updateInstructions(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddInstructionButton() {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: OutlinedButton.icon(
        onPressed: _addInstruction,
        icon: const Icon(Icons.add),
        label: const Text('Add Step'),
      ),
    );
  }

  void _addInstruction() {
    if (_controllers.length < 10) {
      setState(() {
        _controllers.add(TextEditingController());
      });
      _updateInstructions();
    }
  }

  void _removeInstruction(int index) {
    if (_controllers.length > 1) {
      setState(() {
        _controllers[index].dispose();
        _controllers.removeAt(index);
      });
      _updateInstructions();
    }
  }

  void _updateInstructions() {
    final instructions = _controllers
        .map((controller) => controller.text.trim())
        .where((text) => text.isNotEmpty)
        .toList();
    widget.onChanged(instructions);
  }
}
```

## Search Dialog Integration

### Modified Exercise Search Dialog

#### File: `workout_tracker/lib/features/workout/widgets/exercise_search_dialog.dart` (Modifications)

```dart
// Add this method to the _ExerciseSearchDialogState class

Widget _buildEmptyStateWithCreateOption() {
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
          'No exercises found for "${_searchQuery}"',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Colors.grey.shade600,
              ),
        ),
        const SizedBox(height: 8),
        Text(
          exerciseState.hasActiveFilters 
              ? 'Try adjusting your filters'
              : 'Create a new exercise',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey.shade500,
              ),
        ),
        const SizedBox(height: 24),
        if (!exerciseState.hasActiveFilters && _searchQuery.isNotEmpty)
          ElevatedButton.icon(
            onPressed: () => _openCreateExerciseDialog(),
            icon: const Icon(Icons.add),
            label: Text('Create "${_searchQuery}"'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue.shade600,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
      ],
    ),
  );
}

Future<void> _openCreateExerciseDialog() async {
  final result = await showDialog<Exercise>(
    context: context,
    builder: (context) => CreateExerciseDialog(
      initialExerciseName: _searchQuery,
      userId: 'current_user_id', // Get from provider
      onExerciseCreated: (exercise) {
        // Exercise will be handled by the dialog result
      },
    ),
  );

  if (result != null) {
    Navigator.pop(context, result);
  }
}

// Modify the _buildExerciseList method:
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
  
  // Show empty state with create option
  if (exercises.isEmpty) {
    return _buildEmptyStateWithCreateOption();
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
```

## State Management Integration

### Provider Setup

```dart
// Add to workout_tracker/lib/providers/exercise_providers.dart

final exerciseProviderProvider = Provider<ExerciseProvider>((ref) {
  final database = ref.watch(databaseProvider);
  final userId = ref.watch(currentUserIdProvider);
  return ExerciseProvider(database, userId!);
});

final exerciseCreateProvider = StateNotifierProvider<ExerciseCreateNotifier, ExerciseCreateState>((ref) {
  final exerciseProvider = ref.watch(exerciseProviderProvider);
  return ExerciseCreateNotifier(exerciseProvider);
});

class ExerciseCreateNotifier extends StateNotifier<ExerciseCreateState> {
  final ExerciseProvider _provider;
  
  ExerciseCreateNotifier(this._provider) : super(const ExerciseCreateState.initial());

  Future<void> createExercise(ExerciseCreationForm form) async {
    state = state.copyWith(isCreating: true, error: null);
    
    try {
      final success = await _provider.createExercise(form);
      if (success) {
        state = state.copyWith(isCreating: false, isCreated: true);
      } else {
        state = state.copyWith(isCreating: false, error: 'Failed to create exercise');
      }
    } catch (e) {
      state = state.copyWith(isCreating: false, error: e.toString());
    }
  }

  void reset() {
    state = const ExerciseCreateState.initial();
  }
}

class ExerciseCreateState {
  final bool isCreating;
  final bool isCreated;
  final String? error;

  const ExerciseCreateState._({
    this.isCreating = false,
    this.isCreated = false,
    this.error,
  });

  const ExerciseCreateState.initial() : this._();

  ExerciseCreateState copyWith({
    bool? isCreating,
    bool? isCreated,
    String? error,
  }) {
    return ExerciseCreateState._(
      isCreating: isCreating ?? this.isCreating,
      isCreated: isCreated ?? this.isCreated,
      error: error,
    );
  }
}
```

## Testing Strategy

### Widget Test Example

```dart
// File: test/widgets/create_exercise_dialog_test.dart

void main() {
  testWidgets('Create exercise dialog validates form correctly', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CreateExerciseDialog(
            initialExerciseName: 'Test Exercise',
            userId: 'test-user',
            onExerciseCreated: (exercise) {},
          ),
        ),
      ),
    );

    // Verify dialog opens with pre-filled name
    expect(find.text('Create "Test Exercise"'), findsOneWidget);
    expect(find.byType(TextFormField), findsWidgets);
    
    // Try to submit without filling required fields
    await tester.tap(find.text('Create Exercise'));
    await tester.pump();
    
    // Should show validation errors
    expect(find.text('Category is required'), findsOneWidget);
    
    // Fill category
    await tester.tap(find.text('Strength'));
    await tester.pump();
    
    // Fill description
    await tester.enterText(find.ancestor(
      of: find.text('Description'),
      matching: find.byType(TextFormField),
    ), 'Test description');
    await tester.pump();
    
    // Add instruction
    await tester.enterText(find.ancestor(
      of: find.text('Step 1'),
      matching: find.byType(TextFormField),
    ), 'Test instruction');
    await tester.pump();
    
    // Add muscle group
    await tester.tap(find.text('Chest'));
    await tester.pump();
    
    // Now submit should be enabled
    expect(find.byType(ElevatedButton), findsOneWidget);
    expect(tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed, isNotNull);
  });
}
```

## Performance Considerations

### Form Optimization
- Use `TextEditingController` efficiently
- Dispose controllers properly
- Implement debounced validation
- Use `const` widgets where possible

### List Optimization
- Use `ListView.builder` for long lists
- Implement proper item extent calculations
- Use `AutomaticKeepAliveClientMixin` for complex list items

### Memory Management
- Dispose streams and controllers
- Use `ValueNotifier` for simple state
- Implement proper cleanup in `dispose()` methods

## Accessibility Considerations

### Screen Reader Support
- Add semantic labels for all interactive elements
- Use `Tooltip` for icon buttons
- Implement proper focus management

### Keyboard Navigation
- Ensure all form fields are keyboard accessible
- Implement proper tab order
- Add keyboard shortcuts for common actions

### Visual Accessibility
- Use sufficient color contrast
- Scale text properly
- Provide haptic feedback where appropriate

This technical specification provides the foundation for implementing a robust, user-friendly Custom Exercise feature that integrates seamlessly with the existing app architecture.
