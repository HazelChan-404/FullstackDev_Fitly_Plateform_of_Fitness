import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workout_tracker/models/exercise.dart';
import 'package:workout_tracker/models/exercise_creation_form.dart';
import 'package:workout_tracker/providers/exercise_providers.dart';
import 'package:workout_tracker/features/workout/widgets/exercise_category_selector.dart';
import 'package:workout_tracker/features/workout/widgets/exercise_type_selector.dart';
import 'package:workout_tracker/features/workout/widgets/muscle_group_selector.dart';
import 'package:workout_tracker/features/workout/widgets/equipment_selector.dart';
import 'package:workout_tracker/features/workout/widgets/instructions_editor.dart';

/// Dialog for creating custom exercises
/// 
/// Provides a comprehensive form for users to create custom exercises
/// with category-based measurements and comprehensive validation.
class CreateExerciseDialog extends ConsumerStatefulWidget {
  final String? initialExerciseName;
  final Function(Exercise) onExerciseCreated;

  const CreateExerciseDialog({
    super.key,
    this.initialExerciseName,
    required this.onExerciseCreated,
  });

  @override
  ConsumerState<CreateExerciseDialog> createState() => _CreateExerciseDialogState();
}

class _CreateExerciseDialogState extends ConsumerState<CreateExerciseDialog> {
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
      final provider = ref.read(exerciseProviderProvider);
      final success = await provider.createExercise(_form);
      
      if (success && mounted) {
        // Get the created exercise
        final exercises = await provider.searchExercises(query: _form.name);
        final createdExercise = exercises.firstWhere(
          (exercise) => exercise.name.toLowerCase() == _form.name.toLowerCase(),
          orElse: () => throw Exception('Exercise not found after creation'),
        );
        
        widget.onExerciseCreated(createdExercise);
        Navigator.of(context).pop(createdExercise);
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
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.initialExerciseName != null
            ? 'Create "${widget.initialExerciseName}"'
            : 'Create Custom Exercise'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: _buildForm(),
      bottomNavigationBar: _buildActions(),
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
          if (_error != null) ...[
            const SizedBox(height: 16),
            _buildErrorMessage(),
          ],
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
        prefixIcon: const Icon(Icons.fitness_center),
      ),
      onChanged: (value) {
        _form.setName(value);
        setState(() {});
      },
      textCapitalization: TextCapitalization.words,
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
        prefixIcon: const Icon(Icons.description),
      ),
      maxLines: 3,
      onChanged: (value) {
        _form.setDescription(value);
        setState(() {});
      },
      textCapitalization: TextCapitalization.sentences,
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

  Widget _buildErrorMessage() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        border: Border.all(color: Colors.red.shade200),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: Colors.red.shade600),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _error!,
              style: TextStyle(color: Colors.red.shade600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActions() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: const Text('Cancel'),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ElevatedButton(
                onPressed: (_isSubmitting || !_form.isValid) ? null : _submitForm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade600,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Text('Create Exercise'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  ExerciseType _getDefaultExerciseTypeForCategory(String category) {
    switch (category.toLowerCase()) {
      case 'strength':
      case 'crossfit':
      case 'powerlifting':
        return ExerciseType.strength;
      case 'cardio':
      case 'endurance':
        return ExerciseType.cardio;
      case 'bodyweight':
      case 'calisthenics':
        return ExerciseType.bodyweight;
      case 'hiit':
      case 'circuit':
        return ExerciseType.hiit;
      case 'flexibility':
      case 'mobility':
      case 'stretching':
        return ExerciseType.bodyweight; // Default to bodyweight for flexibility
      case 'sports':
      case 'plyometric':
        return ExerciseType.strength; // Default to strength for sports
      default:
        return ExerciseType.strength;
    }
  }
}
