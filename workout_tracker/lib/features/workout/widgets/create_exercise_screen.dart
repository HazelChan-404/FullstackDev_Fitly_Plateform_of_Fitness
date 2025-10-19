import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:workout_tracker/models/exercise.dart';
import 'package:workout_tracker/models/exercise_creation_form.dart';
import 'package:workout_tracker/providers/exercise_providers.dart';
import 'package:workout_tracker/providers/database_providers.dart';
import 'package:workout_tracker/features/workout/widgets/exercise_category_selector.dart';
import 'package:workout_tracker/features/workout/widgets/exercise_type_selector.dart';
import 'package:workout_tracker/features/workout/widgets/muscle_group_selector.dart';
import 'package:workout_tracker/features/workout/widgets/equipment_selector.dart';
import 'package:workout_tracker/features/workout/widgets/instructions_editor.dart';

/// Full-screen exercise creation screen
/// 
/// Provides a comprehensive, polished form for users to create custom exercises
/// with organized sections and improved UX.
class CreateExerciseScreen extends ConsumerStatefulWidget {
  final String? initialExerciseName;
  final Function(Exercise) onExerciseCreated;

  const CreateExerciseScreen({
    super.key,
    this.initialExerciseName,
    required this.onExerciseCreated,
  });

  @override
  ConsumerState<CreateExerciseScreen> createState() => _CreateExerciseScreenState();
}

class _CreateExerciseScreenState extends ConsumerState<CreateExerciseScreen>
    with TickerProviderStateMixin {
  late ExerciseCreationForm _form;
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late PageController _pageController;
  late TabController _tabController;
  bool _isSubmitting = false;
  String? _error;
  int _currentStep = 0;

  static const List<String> _stepTitles = [
    'Basic Info',
    'Category & Type',
    'Details',
    'Target Areas',
    'Review',
  ];

  @override
  void initState() {
    super.initState();
    _form = ExerciseCreationForm();
    _nameController = TextEditingController(text: widget.initialExerciseName);
    _descriptionController = TextEditingController();
    _pageController = PageController();
    _tabController = TabController(length: _stepTitles.length, vsync: this);
    
    if (widget.initialExerciseName != null) {
      _form.setName(widget.initialExerciseName!);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _pageController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    if (!_form.isValid) return;

    setState(() {
      _isSubmitting = true;
      _error = null;
    });

    try {
      final database = ref.read(databaseProvider);
      final exerciseId = const Uuid().v4();
      
      // Create the custom exercise
      await database.exerciseDao.createCustomExercise(
        id: exerciseId,
        name: _form.name,
        category: _form.category!,
        exerciseType: _form.exerciseType!.name,
        description: _form.description,
        instructions: _form.instructions,
        muscleGroups: _form.muscleGroups,
        equipment: _form.equipment.isEmpty ? null : _form.equipment,
        images: null,
        userId: 'current_user', // TODO: Get actual user ID
      );
      
      if (mounted) {
        // Get the created exercise
        final createdExercise = await database.exerciseDao.getExerciseById(exerciseId);
        if (createdExercise != null) {
          final exerciseModel = Exercise.fromTableData(createdExercise);
          widget.onExerciseCreated(exerciseModel);
          Navigator.of(context).pop(exerciseModel);
        } else {
          throw Exception('Exercise not found after creation');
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

  void _nextStep() {
    if (_currentStep < _stepTitles.length - 1) {
      setState(() {
        _currentStep++;
      });
      _pageController.animateToPage(
        _currentStep,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() {
        _currentStep--;
      });
      _pageController.animateToPage(
        _currentStep,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _goToStep(int step) {
    setState(() {
      _currentStep = step;
    });
    _pageController.animateToPage(
      step,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: Text(
          widget.initialExerciseName != null 
              ? 'Create "${widget.initialExerciseName}"' 
              : 'Create Custom Exercise',
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.grey.shade800,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: Colors.blue.shade600,
          labelColor: Colors.blue.shade600,
          unselectedLabelColor: Colors.grey.shade500,
          tabs: _stepTitles.map((title) => Tab(text: title)).toList(),
          onTap: _goToStep,
        ),
        actions: [
          TextButton(
            onPressed: _isSubmitting || !_form.isValid ? null : _submitForm,
            child: _isSubmitting 
                ? const SizedBox(
                    height: 16,
                    width: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                    ),
                  )
                : Text(
                    'Create',
                    style: TextStyle(
                      color: _form.isValid ? Colors.blue.shade600 : Colors.grey,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildProgressIndicator(),
          Expanded(
            child: PageView(
              controller: _pageController,
              onPageChanged: (index) {
                setState(() {
                  _currentStep = index;
                });
                _tabController.animateTo(index);
              },
              children: [
                _buildBasicInfoStep(),
                _buildCategoryTypeStep(),
                _buildDetailsStep(),
                _buildTargetAreasStep(),
                _buildReviewStep(),
              ],
            ),
          ),
          _buildNavigationButtons(),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
      color: Colors.white,
      child: Row(
        children: List.generate(
          _stepTitles.length,
          (index) => Expanded(
            child: Container(
              margin: EdgeInsets.only(
                right: index < _stepTitles.length - 1 ? 8 : 0,
              ),
              height: 4,
              decoration: BoxDecoration(
                color: index <= _currentStep 
                    ? Colors.blue.shade600 
                    : Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBasicInfoStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(
            'Basic Information',
            'Let\'s start with the essentials',
            Icons.info_outline,
          ),
          const SizedBox(height: 24),
          _buildNameField(),
          const SizedBox(height: 24),
          _buildDescriptionField(),
          const SizedBox(height: 32),
          _buildTipsCard([
            'Use a clear, descriptive name',
            'Include the primary muscle group or movement type',
            'Keep it concise but informative',
          ]),
        ],
      ),
    );
  }

  Widget _buildCategoryTypeStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(
            'Category & Type',
            'Choose the right classification',
            Icons.category,
          ),
          const SizedBox(height: 24),
          _buildCategorySelector(),
          const SizedBox(height: 32),
          _buildExerciseTypeDisplay(),
          const SizedBox(height: 32),
          _buildTipsCard([
            'Category determines the exercise group',
            'Type affects how measurements are tracked',
            'You can change these later if needed',
          ]),
        ],
      ),
    );
  }

  Widget _buildDetailsStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(
            'Exercise Details',
            'Provide clear instructions',
            Icons.format_list_bulleted,
          ),
          const SizedBox(height: 24),
          _buildInstructionsEditor(),
          const SizedBox(height: 32),
          _buildTipsCard([
            'Be specific and clear in your instructions',
            'Include step-by-step guidance',
            'Mention proper form and technique',
          ]),
        ],
      ),
    );
  }

  Widget _buildTargetAreasStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(
            'Target Areas',
            'Specify muscle groups and equipment',
            Icons.fitness_center,
          ),
          const SizedBox(height: 24),
          _buildMuscleGroupSelector(),
          const SizedBox(height: 32),
          _buildEquipmentSelector(),
          const SizedBox(height: 32),
          _buildTipsCard([
            'Select all primary muscle groups targeted',
            'Include secondary muscles if applicable',
            'Be honest about equipment requirements',
          ]),
        ],
      ),
    );
  }

  Widget _buildReviewStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(
            'Review & Create',
            'Check your exercise details',
            Icons.check_circle_outline,
          ),
          const SizedBox(height: 24),
          _buildReviewCard(),
          const SizedBox(height: 24),
          if (_error != null) _buildErrorMessage(),
          const SizedBox(height: 24),
          _buildCreateButton(),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, String subtitle, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: Colors.blue.shade600,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade800,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTipsCard(List<String> tips) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.lightbulb_outline,
                color: Colors.blue.shade600,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Pro Tips',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Colors.blue.shade600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...tips.map((tip) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.check_circle_outline,
                  color: Colors.blue.shade400,
                  size: 16,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    tip,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildNameField() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextFormField(
        controller: _nameController,
        decoration: InputDecoration(
          labelText: 'Exercise Name',
          hintText: 'Enter exercise name',
          errorText: _form.nameError,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.white,
          prefixIcon: const Icon(Icons.fitness_center),
          contentPadding: const EdgeInsets.all(16),
        ),
        onChanged: (value) {
          _form.setName(value);
          setState(() {});
        },
        textCapitalization: TextCapitalization.words,
        style: const TextStyle(fontSize: 16),
      ),
    );
  }

  Widget _buildDescriptionField() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextFormField(
        controller: _descriptionController,
        decoration: InputDecoration(
          labelText: 'Description',
          hintText: 'Describe the exercise',
          errorText: _form.descriptionError,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.white,
          prefixIcon: const Icon(Icons.description),
          contentPadding: const EdgeInsets.all(16),
        ),
        maxLines: 4,
        onChanged: (value) {
          _form.setDescription(value);
          setState(() {});
        },
        textCapitalization: TextCapitalization.sentences,
        style: const TextStyle(fontSize: 16),
      ),
    );
  }

  Widget _buildCategorySelector() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ExerciseCategorySelector(
        selectedCategory: _form.category,
        onCategoryChanged: (category) {
          _form.setCategory(category);
          // Auto-select exercise type based on category
          _form.setExerciseType(_getDefaultExerciseTypeForCategory(category));
          setState(() {});
        },
      ),
    );
  }

  Widget _buildExerciseTypeDisplay() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ExerciseTypeSelector(
        selectedType: _form.exerciseType,
        onTypeChanged: (type) {
          _form.setExerciseType(type);
          setState(() {});
        },
      ),
    );
  }

  Widget _buildInstructionsEditor() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InstructionsEditor(
        instructions: _form.instructions,
        onChanged: (instructions) {
          _form.setInstructions(instructions);
          setState(() {});
        },
      ),
    );
  }

  Widget _buildMuscleGroupSelector() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: MuscleGroupSelector(
        selectedGroups: _form.muscleGroups,
        onChanged: (groups) {
          _form.setMuscleGroups(groups);
          setState(() {});
        },
      ),
    );
  }

  Widget _buildEquipmentSelector() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: EquipmentSelector(
        selectedEquipment: _form.equipment,
        onChanged: (equipment) {
          _form.setEquipment(equipment);
          setState(() {});
        },
      ),
    );
  }

  Widget _buildReviewCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Exercise Summary',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade800,
            ),
          ),
          const SizedBox(height: 16),
          _buildReviewItem('Name', _form.name),
          _buildReviewItem('Category', _form.category ?? 'Not selected'),
          _buildReviewItem('Type', _form.exerciseType?.name ?? 'Not selected'),
          if (_form.description.isNotEmpty)
            _buildReviewItem('Description', _form.description),
          if (_form.instructions.isNotEmpty)
            _buildReviewItem('Instructions', '${_form.instructions.length} step(s)'),
          if (_form.muscleGroups.isNotEmpty)
            _buildReviewItem('Muscle Groups', _form.muscleGroups.join(', ')),
          if (_form.equipment.isNotEmpty)
            _buildReviewItem('Equipment', _form.equipment.join(', ')),
        ],
      ),
    );
  }

  Widget _buildReviewItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: Colors.grey.shade800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorMessage() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red.shade200),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: Colors.red.shade600),
          const SizedBox(width: 12),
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

  Widget _buildCreateButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: (_isSubmitting || !_form.isValid) ? null : _submitForm,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue.shade600,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 2,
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
            : const Text(
                'Create Exercise',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }

  Widget _buildNavigationButtons() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          if (_currentStep > 0)
            Expanded(
              child: OutlinedButton(
                onPressed: _isSubmitting ? null : _previousStep,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Previous',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          if (_currentStep > 0 && _currentStep < _stepTitles.length - 1)
            const SizedBox(width: 16),
          if (_currentStep < _stepTitles.length - 1)
            Expanded(
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _nextStep,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade600,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 2,
                ),
                child: const Text(
                  'Next',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ),
        ],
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
        return ExerciseType.bodyweight;
      case 'sports':
      case 'plyometric':
        return ExerciseType.strength;
      default:
        return ExerciseType.strength;
    }
  }
}
