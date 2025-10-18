# Data Model Specification

## Enhanced Exercise Model

### Core Exercise Entity

```dart
class Exercise {
  // Primary identification
  final String id;
  final String name;
  
  // Classification
  final ExerciseCategory category;
  final ExerciseType exerciseType;
  
  // Descriptive information
  final String description;
  final List<String> instructions;
  final List<String> equipment;
  final List<String> muscleGroups;
  final List<String> images;
  
  // User-specific data
  final String? userNotes;
  
  // Creation and ownership
  final bool isUserCreated;
  final String? userId;  // null for default exercises
  
  // Timestamps
  final DateTime createdAt;
  final DateTime updatedAt;
  
  // Status
  final bool isActive;
  
  const Exercise({
    required this.id,
    required this.name,
    required this.category,
    required this.exerciseType,
    required this.description,
    required this.instructions,
    required this.equipment,
    required this.muscleGroups,
    required this.images,
    this.userNotes,
    required this.isUserCreated,
    this.userId,
    required this.createdAt,
    required this.updatedAt,
    required this.isActive,
  });
  
  // Factory constructors
  factory Exercise.defaultExercise({
    required String id,
    required String name,
    required ExerciseCategory category,
    required ExerciseType exerciseType,
    required String description,
    required List<String> instructions,
    required List<String> equipment,
    required List<String> muscleGroups,
    required List<String> images,
  }) {
    return Exercise(
      id: id,
      name: name,
      category: category,
      exerciseType: exerciseType,
      description: description,
      instructions: instructions,
      equipment: equipment,
      muscleGroups: muscleGroups,
      images: images,
      userNotes: null,
      isUserCreated: false,
      userId: null,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      isActive: true,
    );
  }
  
  factory Exercise.userExercise({
    required String id,
    required String name,
    required ExerciseCategory category,
    required ExerciseType exerciseType,
    required String description,
    required List<String> instructions,
    required List<String> equipment,
    required List<String> muscleGroups,
    required List<String> images,
    required String userId,
  }) {
    return Exercise(
      id: id,
      name: name,
      category: category,
      exerciseType: exerciseType,
      description: description,
      instructions: instructions,
      equipment: equipment,
      muscleGroups: muscleGroups,
      images: images,
      userNotes: null,
      isUserCreated: true,
      userId: userId,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      isActive: true,
    );
  }
  
  // Utility methods
  Exercise copyWith({
    String? id,
    String? name,
    ExerciseCategory? category,
    ExerciseType? exerciseType,
    String? description,
    List<String>? instructions,
    List<String>? equipment,
    List<String>? muscleGroups,
    List<String>? images,
    String? userNotes,
    bool? isUserCreated,
    String? userId,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isActive,
  }) {
    return Exercise(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      exerciseType: exerciseType ?? this.exerciseType,
      description: description ?? this.description,
      instructions: instructions ?? this.instructions,
      equipment: equipment ?? this.equipment,
      muscleGroups: muscleGroups ?? this.muscleGroups,
      images: images ?? this.images,
      userNotes: userNotes ?? this.userNotes,
      isUserCreated: isUserCreated ?? this.isUserCreated,
      userId: userId ?? this.userId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isActive: isActive ?? this.isActive,
    );
  }
  
  // Serialization
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category.name,
      'exerciseType': exerciseType.toJson,
      'description': description,
      'instructions': instructions,
      'equipment': equipment,
      'muscleGroups': muscleGroups,
      'images': images,
      'userNotes': userNotes,
      'isUserCreated': isUserCreated,
      'userId': userId,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'isActive': isActive,
    };
  }
  
  factory Exercise.fromJson(Map<String, dynamic> json) {
    return Exercise(
      id: json['id'],
      name: json['name'],
      category: ExerciseCategory.fromString(json['category']),
      exerciseType: ExerciseType.fromJson(json['exerciseType']),
      description: json['description'],
      instructions: List<String>.from(json['instructions']),
      equipment: List<String>.from(json['equipment']),
      muscleGroups: List<String>.from(json['muscleGroups']),
      images: List<String>.from(json['images']),
      userNotes: json['userNotes'],
      isUserCreated: json['isUserCreated'],
      userId: json['userId'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      isActive: json['isActive'],
    );
  }
}
```

### Exercise Type Enum

```dart
enum ExerciseType {
  strength,      // Uses reps + weight
  bodyweight,    // Uses reps only
  cardio,        // Uses duration + calories
  hiit;          // Uses rounds + work/rest intervals
  
  String get displayName {
    switch (this) {
      case ExerciseType.strength:
        return 'Strength / Resistance';
      case ExerciseType.bodyweight:
        return 'Bodyweight';
      case ExerciseType.cardio:
        return 'Cardio';
      case ExerciseType.hiit:
        return 'HIIT';
    }
  }
  
  String get description {
    switch (this) {
      case ExerciseType.strength:
        return 'Track sets, reps, and weight for resistance exercises';
      case ExerciseType.bodyweight:
        return 'Track reps and sets for bodyweight movements';
      case ExerciseType.cardio:
        return 'Track duration, distance, and calories';
      case ExerciseType.hiit:
        return 'Track intervals, work/rest periods, and rounds';
    }
  }
  
  String get toJson {
    switch (this) {
      case ExerciseType.strength:
        return 'strength';
      case ExerciseType.bodyweight:
        return 'bodyweight';
      case ExerciseType.cardio:
        return 'cardio';
      case ExerciseType.hiit:
        return 'hiit';
    }
  }
  
  static ExerciseType fromJson(String json) {
    switch (json) {
      case 'strength':
        return ExerciseType.strength;
      case 'bodyweight':
        return ExerciseType.bodyweight;
      case 'cardio':
        return ExerciseType.cardio;
      case 'hiit':
        return ExerciseType.hiit;
      default:
        return ExerciseType.strength;
    }
  }
  
  // Determine which UI components to show
  bool get usesWeight => this == ExerciseType.strength;
  bool get usesReps => this == ExerciseType.strength || this == ExerciseType.bodyweight;
  bool get usesDuration => this == ExerciseType.cardio;
  bool get usesCalories => this == ExerciseType.cardio;
  bool get usesRounds => this == ExerciseType.hiit;
  bool get usesWorkRest => this == ExerciseType.hiit;
  
  // Icon for UI
  IconData get icon {
    switch (this) {
      case ExerciseType.strength:
        return Icons.fitness_center;
      case ExerciseType.bodyweight:
        return Icons.accessibility_new;
      case ExerciseType.cardio:
        return Icons.directions_run;
      case ExerciseType.hiit:
        return Icons.electric_bolt;
    }
  }
  
  // Color for UI
  Color get color {
    switch (this) {
      case ExerciseType.strength:
        return Colors.blue;
      case ExerciseType.bodyweight:
        return Colors.purple;
      case ExerciseType.cardio:
        return Colors.pink;
      case ExerciseType.hiit:
        return Colors.orange;
    }
  }
}
```

### Enhanced Exercise Category

```dart
enum ExerciseCategory {
  strength,
  cardio,
  bodyweight,
  flexibility,
  hiit,
  circuit,
  crossfit;
  
  String get displayName {
    switch (this) {
      case ExerciseCategory.strength:
        return 'Strength';
      case ExerciseCategory.cardio:
        return 'Cardio';
      case ExerciseCategory.bodyweight:
        return 'Bodyweight';
      case ExerciseCategory.flexibility:
        return 'Flexibility';
      case ExerciseCategory.hiit:
        return 'HIIT';
      case ExerciseCategory.circuit:
        return 'Circuit Training';
      case ExerciseCategory.crossfit:
        return 'CrossFit';
    }
  }
  
  static ExerciseCategory fromString(String value) {
    return ExerciseCategory.values.firstWhere(
      (e) => e.name == value,
      orElse: () => ExerciseCategory.strength,
    );
  }
  
  // Icon for UI
  IconData get icon {
    switch (this) {
      case ExerciseCategory.strength:
        return Icons.fitness_center;
      case ExerciseCategory.cardio:
        return Icons.directions_run;
      case ExerciseCategory.bodyweight:
        return Icons.accessibility_new;
      case ExerciseCategory.flexibility:
        return Icons.self_improvement;
      case ExerciseCategory.hiit:
        return Icons.electric_bolt;
      case ExerciseCategory.circuit:
        return Icons.loop;
      case ExerciseCategory.crossfit:
        return Icons.sports_gymnastics;
    }
  }
  
  // Color for UI
  Color get color {
    switch (this) {
      case ExerciseCategory.strength:
        return Colors.blue;
      case ExerciseCategory.cardio:
        return Colors.pink;
      case ExerciseCategory.bodyweight:
        return Colors.purple;
      case ExerciseCategory.flexibility:
        return Colors.teal;
      case ExerciseCategory.hiit:
        return Colors.orange;
      case ExerciseCategory.circuit:
        return Colors.green;
      case ExerciseCategory.crossfit:
        return Colors.red;
    }
  }
}
```

### Exercise Creation Form Model

```dart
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
  bool get isValid => name.isNotEmpty && category.isNotEmpty;
  
  String? get nameError {
    if (name.isEmpty) return 'Exercise name is required';
    if (name.length < 2) return 'Exercise name must be at least 2 characters';
    if (name.length > 100) return 'Exercise name must be less than 100 characters';
    return null;
  }
  
  String? get categoryError {
    if (category.isEmpty) return 'Category is required';
    return null;
  }
  
  Map<String, String?> get errors => {
    'name': nameError,
    'category': categoryError,
  };
  
  bool get hasErrors => errors.values.any((error) => error != null);
  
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
}
```

### Database Table Schema

```sql
CREATE TABLE exercises (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  category TEXT NOT NULL, -- ExerciseCategory enum as string
  exercise_type TEXT NOT NULL, -- ExerciseType enum as string
  description TEXT NOT NULL,
  instructions TEXT NOT NULL, -- JSON array
  equipment TEXT, -- JSON array
  muscle_groups TEXT NOT NULL, -- JSON array
  images TEXT NOT NULL, -- JSON array
  user_notes TEXT, -- User's personal notes
  is_user_created INTEGER DEFAULT 0, -- 0 = default, 1 = user created
  user_id TEXT, -- NULL for default exercises, user ID for custom
  created_at INTEGER NOT NULL, -- Unix timestamp
  updated_at INTEGER NOT NULL, -- Unix timestamp
  is_active INTEGER DEFAULT 1 -- For soft deletion
);

-- Indexes for performance
CREATE INDEX idx_exercises_category ON exercises(category);
CREATE INDEX idx_exercises_type ON exercises(exercise_type);
CREATE INDEX idx_exercises_user_id ON exercises(user_id);
CREATE INDEX idx_exercises_active ON exercises(is_active);
CREATE INDEX idx_exercises_name ON exercises(name);
```

### Data Validation Rules

#### Exercise Name
- Required field
- Minimum 2 characters
- Maximum 100 characters
- Must be unique per user (for custom exercises)
- No special characters except hyphens and spaces

#### Category
- Required field
- Must be valid ExerciseCategory enum value
- Case-insensitive comparison

#### Exercise Type
- Required field
- Must be valid ExerciseType enum value
- Determines UI input fields shown

#### Equipment
- Optional field
- JSON array format
- Each equipment item must be valid equipment type

#### Instructions
- Required field
- JSON array format
- Each instruction must be non-empty string
- Maximum 10 instructions

#### Muscle Groups
- Required field
- JSON array format
- Must contain valid muscle group names
- Maximum 5 muscle groups

#### User ID
- Required for user-created exercises
- Must be valid user identifier
- NULL for default exercises

#### Timestamps
- Required fields
- Unix timestamp format
- Automatically managed by database
