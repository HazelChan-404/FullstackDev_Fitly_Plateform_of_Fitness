import 'package:workout_tracker/models/exercise.dart';

/// Exercise creation form model with validation
/// 
/// Handles form state and validation for creating new custom exercises
class ExerciseCreationForm {
  String name;
  ExerciseType exerciseType;
  String category;
  List<String> equipment;
  String description;
  List<String> instructions;
  List<String> muscleGroups;

  ExerciseCreationForm({
    this.name = '',
    this.exerciseType = ExerciseType.strength,
    this.category = '',
    this.equipment = const [],
    this.description = '',
    this.instructions = const [],
    this.muscleGroups = const [],
  });

  // Validation
  bool get isValid => name.isNotEmpty && 
                     category.isNotEmpty && 
                     !hasErrors &&
                     _isValidNameLength() &&
                     _isValidCategory();

  String? get nameError {
    if (name.isEmpty) return 'Exercise name is required';
    if (name.length < 2) return 'Exercise name must be at least 2 characters';
    if (name.length > 100) return 'Exercise name must be less than 100 characters';
    if (!RegExp(r'^[a-zA-Z0-9\s\-]+$').hasMatch(name)) {
      return 'Exercise name can only contain letters, numbers, spaces, and hyphens';
    }
    return null;
  }

  String? get categoryError {
    if (category.isEmpty) return 'Category is required';
    try {
      ExerciseCategory.fromString(category);
      return null;
    } catch (e) {
      return 'Invalid category selected';
    }
  }

  String? get descriptionError {
    if (description.isEmpty) return 'Description is required';
    if (description.length > 500) return 'Description must be less than 500 characters';
    return null;
  }

  String? get instructionsError {
    if (instructions.isEmpty) return 'At least one instruction is required';
    if (instructions.length > 10) return 'Maximum 10 instructions allowed';
    
    for (int i = 0; i < instructions.length; i++) {
      final instruction = instructions[i];
      if (instruction.isEmpty) return 'Instruction ${i + 1} cannot be empty';
      if (instruction.length > 200) return 'Instruction ${i + 1} must be less than 200 characters';
    }
    return null;
  }

  String? get muscleGroupsError {
    if (muscleGroups.isEmpty) return 'At least one muscle group is required';
    if (muscleGroups.length > 5) return 'Maximum 5 muscle groups allowed';
    
    for (int i = 0; i < muscleGroups.length; i++) {
      final muscleGroup = muscleGroups[i];
      if (muscleGroup.isEmpty) return 'Muscle group ${i + 1} cannot be empty';
      if (muscleGroup.length > 50) return 'Muscle group ${i + 1} must be less than 50 characters';
    }
    return null;
  }

  Map<String, String?> get errors => {
    'name': nameError,
    'category': categoryError,
    'description': descriptionError,
    'instructions': instructionsError,
    'muscleGroups': muscleGroupsError,
  };

  bool get hasErrors => errors.values.any((error) => error != null);

  // Private validation helpers
  bool _isValidNameLength() => name.length >= 2 && name.length <= 100;
  
  bool _isValidCategory() {
    try {
      ExerciseCategory.fromString(category);
      return true;
    } catch (e) {
      return false;
    }
  }

  // Utility methods
  void reset() {
    name = '';
    exerciseType = ExerciseType.strength;
    category = '';
    equipment = [];
    description = '';
    instructions = [];
    muscleGroups = [];
  }

  ExerciseCreationForm copyWith({
    String? name,
    ExerciseType? exerciseType,
    String? category,
    List<String>? equipment,
    String? description,
    List<String>? instructions,
    List<String>? muscleGroups,
  }) {
    return ExerciseCreationForm(
      name: name ?? this.name,
      exerciseType: exerciseType ?? this.exerciseType,
      category: category ?? this.category,
      equipment: equipment ?? this.equipment,
      description: description ?? this.description,
      instructions: instructions ?? this.instructions,
      muscleGroups: muscleGroups ?? this.muscleGroups,
    );
  }

  // Form field setters with validation
  void setName(String value) {
    name = value.trim();
  }

  void setExerciseType(ExerciseType value) {
    exerciseType = value;
  }

  void setCategory(String value) {
    category = value;
  }

  void setEquipment(List<String> value) {
    equipment = value.where((item) => item.isNotEmpty).toList();
  }

  void setDescription(String value) {
    description = value.trim();
  }

  void setInstructions(List<String> value) {
    instructions = value.where((item) => item.isNotEmpty).toList();
  }

  void setMuscleGroups(List<String> value) {
    muscleGroups = value.where((item) => item.isNotEmpty).toList();
  }

  // Add methods for managing list fields
  void addEquipment(String item) {
    if (item.isNotEmpty && !equipment.contains(item)) {
      equipment = [...equipment, item];
    }
  }

  void removeEquipment(String item) {
    equipment = equipment.where((e) => e != item).toList();
  }

  void addInstruction(String item) {
    if (item.isNotEmpty && instructions.length < 10) {
      instructions = [...instructions, item];
    }
  }

  void removeInstruction(int index) {
    if (index >= 0 && index < instructions.length) {
      instructions = [...instructions]..removeAt(index);
    }
  }

  void updateInstruction(int index, String value) {
    if (index >= 0 && index < instructions.length) {
      instructions = [...instructions]..[index] = value.trim();
    }
  }

  void addMuscleGroup(String item) {
    if (item.isNotEmpty && !muscleGroups.contains(item) && muscleGroups.length < 5) {
      muscleGroups = [...muscleGroups, item];
    }
  }

  void removeMuscleGroup(String item) {
    muscleGroups = muscleGroups.where((mg) => mg != item).toList();
  }

  // Validation summary for debugging
  String get validationSummary {
    final buffer = StringBuffer();
    buffer.writeln('Form Validation Summary:');
    buffer.writeln('  Name: $name ${nameError != null ? "($nameError)" : "✓"}');
    buffer.writeln('  Category: $category ${categoryError != null ? "($categoryError)" : "✓"}');
    buffer.writeln('  Exercise Type: ${exerciseType.name} ✓');
    buffer.writeln('  Description: ${description.isNotEmpty ? "✓" : "Required"} ${descriptionError != null ? "($descriptionError)" : ""}');
    buffer.writeln('  Instructions: ${instructions.length} items ${instructionsError != null ? "($instructionsError)" : "✓"}');
    buffer.writeln('  Muscle Groups: ${muscleGroups.length} items ${muscleGroupsError != null ? "($muscleGroupsError)" : "✓"}');
    buffer.writeln('  Equipment: ${equipment.length} items ✓');
    buffer.writeln('  Overall Valid: $isValid');
    return buffer.toString();
  }

  @override
  String toString() {
    return 'ExerciseCreationForm(name: "$name", category: "$category", exerciseType: $exerciseType, isValid: $isValid)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ExerciseCreationForm &&
        other.name == name &&
        other.exerciseType == exerciseType &&
        other.category == category &&
        other.description == description &&
        other.equipment.length == equipment.length &&
        other.instructions.length == instructions.length &&
        other.muscleGroups.length == muscleGroups.length;
  }

  @override
  int get hashCode {
    return Object.hash(
      name,
      exerciseType,
      category,
      description,
      equipment.length,
      instructions.length,
      muscleGroups.length,
    );
  }
}
