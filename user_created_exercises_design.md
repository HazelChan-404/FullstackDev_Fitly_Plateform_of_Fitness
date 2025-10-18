# User-Created Exercises Design Analysis & Implementation Plan

## Current Design Analysis

### Why Exercise Library is Stored as JSON

**Current Approach:**
```json
// exercise_library.json - Static file
{
  "exercises": [
    {
      "id": "bench_press",
      "name": "Bench Press", 
      "category": "strength",
      "equipment": ["barbell", "bench"]
    }
  ]
}
```

**Reasons for JSON Storage:**
1. **Simple Initialization:** Easy to load default exercises on app startup
2. **Version Control:** Changes can be tracked in git
3. **No Setup Required:** Works without database migrations
4. **Static Reference:** Provides base exercise library for all users

**Problems with Current Approach:**
1. **Read-Only:** Users cannot add/modify exercises
2. **Static:** Requires app update to add new exercises
3. **Limited:** Only 5 exercises currently
4. **Inflexible:** No user-specific exercises

## Proposed Design for User-Created Exercises

### 1. Database Schema Enhancement

**Current Exercise Table:**
```sql
-- Current limited structure
CREATE TABLE exercises (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  category TEXT NOT NULL,
  equipment TEXT,
  description TEXT,
  instructions TEXT,
  muscle_groups TEXT
);
```

**Enhanced Exercise Table:**
```sql
-- Enhanced for user-created exercises
CREATE TABLE exercises (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  category TEXT NOT NULL,
  equipment TEXT,
  description TEXT,
  instructions TEXT,
  muscle_groups TEXT,
  exercise_type TEXT NOT NULL, -- strength, bodyweight, cardio, hiit
  is_user_created INTEGER DEFAULT 0, -- 0 = default, 1 = user created
  user_id TEXT, -- NULL for default exercises, user ID for custom
  created_at INTEGER DEFAULT (strftime('%s', 'now')),
  updated_at INTEGER DEFAULT (strftime('%s', 'now')),
  is_active INTEGER DEFAULT 1 -- For soft deletion
);
```

### 2. Exercise Type System

**Unify UI and Database Exercise Types:**
```dart
// Move this to database/model layer
enum ExerciseType {
  strength,      // reps + weight
  bodyweight,    // reps only  
  cardio,        // duration + calories
  hiit,          // rounds + work/rest intervals
}

extension ExerciseTypeExtension on ExerciseType {
  String get displayName {
    switch (this) {
      case ExerciseType.strength: return 'Strength / Resistance';
      case ExerciseType.bodyweight: return 'Bodyweight';
      case ExerciseType.cardio: return 'Cardio';
      case ExerciseType.hiit: return 'HIIT';
    }
  }
  
  String get toJson {
    switch (this) {
      case ExerciseType.strength: return 'strength';
      case ExerciseType.bodyweight: return 'bodyweight';
      case ExerciseType.cardio: return 'cardio';
      case ExerciseType.hiit: return 'hiit';
    }
  }
  
  static ExerciseType fromJson(String json) {
    switch (json) {
      case 'strength': return ExerciseType.strength;
      case 'bodyweight': return ExerciseType.bodyweight;
      case 'cardio': return ExerciseType.cardio;
      case 'hiit': return ExerciseType.hiit;
      default: return ExerciseType.strength;
    }
  }
}
```

### 3. Migration Strategy

**Phase 1: Database Migration**
```dart
// Migration to add new columns
ALTER TABLE exercises ADD COLUMN exercise_type TEXT DEFAULT 'strength';
ALTER TABLE exercises ADD COLUMN is_user_created INTEGER DEFAULT 0;
ALTER TABLE exercises ADD COLUMN user_id TEXT;
ALTER TABLE exercises ADD COLUMN created_at INTEGER DEFAULT (strftime('%s', 'now'));
ALTER TABLE exercises ADD COLUMN updated_at INTEGER DEFAULT (strftime('%s', 'now'));
ALTER TABLE exercises ADD COLUMN is_active INTEGER DEFAULT 1;

// Update existing exercises with proper types
UPDATE exercises SET exercise_type = 'strength' WHERE category IN ('strength');
UPDATE exercises SET exercise_type = 'bodyweight' WHERE category IN ('bodyweight');
UPDATE exercises SET exercise_type = 'cardio' WHERE category IN ('cardio');
UPDATE exercises SET exercise_type = 'hiit' WHERE category IN ('hiit');
```

**Phase 2: Data Loading**
```dart
class ExerciseLoader {
  static Future<void> loadDefaultExercises(Database db) async {
    // Load from JSON only if database is empty
    final existingExercises = await db.exerciseDao.getAllExercises();
    if (existingExercises.isEmpty) {
      final jsonExercises = await loadFromJson('assets/data/exercise_library.json');
      for (final exercise in jsonExercises) {
        await db.exerciseDao.insertExercise(Exercise(
          id: exercise['id'],
          name: exercise['name'],
          category: exercise['category'],
          equipment: jsonEncode(exercise['equipment'] ?? []),
          exerciseType: _mapCategoryToType(exercise['category']),
          isUserCreated: false,
          userId: null,
        ));
      }
    }
  }
  
  static ExerciseType _mapCategoryToType(String category) {
    switch (category.toLowerCase()) {
      case 'cardio': return ExerciseType.cardio;
      case 'bodyweight': return ExerciseType.bodyweight;
      case 'strength': return ExerciseType.strength;
      default: return ExerciseType.strength;
    }
  }
}
```

### 4. User Interface Components

**A. Exercise Creation Dialog**
```dart
class CreateExerciseDialog extends StatefulWidget {
  const CreateExerciseDialog({super.key});

  @override
  State<CreateExerciseDialog> createState() => _CreateExerciseDialogState();
}

class _CreateExerciseDialogState extends State<CreateExerciseDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _instructionsController = TextEditingController();
  
  ExerciseType _selectedType = ExerciseType.strength;
  String _selectedCategory = 'Strength';
  List<String> _selectedEquipment = [];
  List<String> _selectedMuscleGroups = [];
  
  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        width: 600,
        height: 700,
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Header
            Row(
              children: [
                Icon(Icons.fitness_center, size: 32),
                const SizedBox(width: 12),
                Text('Create Custom Exercise', 
                  style: Theme.of(context).textTheme.headlineSmall),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 24),
            
            // Form
            Expanded(
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      // Exercise Name
                      TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'Exercise Name *',
                          hintText: 'e.g., Treadmill Running',
                        ),
                        validator: (value) => value?.isEmpty ?? true 
                          ? 'Required' : null,
                      ),
                      const SizedBox(height: 16),
                      
                      // Exercise Type
                      DropdownButtonFormField<ExerciseType>(
                        value: _selectedType,
                        decoration: const InputDecoration(
                          labelText: 'Exercise Type *',
                        ),
                        items: ExerciseType.values.map((type) => 
                          DropdownMenuItem(
                            value: type,
                            child: Text(type.displayName),
                          )
                        ).toList(),
                        onChanged: (value) => setState(() {
                          _selectedType = value!;
                        }),
                      ),
                      const SizedBox(height: 16),
                      
                      // Category
                      TextFormField(
                        controller: TextEditingController(text: _selectedCategory),
                        decoration: const InputDecoration(
                          labelText: 'Category *',
                          hintText: 'e.g., Chest, Legs, Cardio',
                        ),
                        onChanged: (value) => _selectedCategory = value,
                      ),
                      const SizedBox(height: 16),
                      
                      // Equipment
                      ExerciseEquipmentSelector(
                        selectedEquipment: _selectedEquipment,
                        onChanged: (equipment) => setState(() {
                          _selectedEquipment = equipment;
                        }),
                      ),
                      const SizedBox(height: 16),
                      
                      // Description
                      TextFormField(
                        controller: _descriptionController,
                        decoration: const InputDecoration(
                          labelText: 'Description',
                          hintText: 'Describe the exercise...',
                        ),
                        maxLines: 3,
                      ),
                      const SizedBox(height: 16),
                      
                      // Instructions
                      TextFormField(
                        controller: _instructionsController,
                        decoration: const InputDecoration(
                          labelText: 'Instructions',
                          hintText: 'Step-by-step instructions...',
                        ),
                        maxLines: 4,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            
            // Actions
            Row(
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                const Spacer(),
                FilledButton(
                  onPressed: _saveExercise,
                  child: const Text('Create Exercise'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  
  Future<void> _saveExercise() async {
    if (!_formKey.currentState!.validate()) return;
    
    final exercise = Exercise(
      id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
      name: _nameController.text.trim(),
      category: _selectedCategory.trim(),
      equipment: jsonEncode(_selectedEquipment),
      description: _descriptionController.text.trim(),
      instructions: _instructionsController.text.trim(),
      exerciseType: _selectedType.toJson,
      isUserCreated: true,
      userId: ref.read(currentUserIdProvider),
      createdAt: DateTime.now().millisecondsSinceEpoch,
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    );
    
    try {
      await ref.read(databaseProvider).exerciseDao.insertExercise(exercise);
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Exercise created successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }
}
```

**B. Exercise Management Screen**
```dart
class ExerciseManagementScreen extends ConsumerWidget {
  const ExerciseManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final exercisesAsync = ref.watch(userExercisesProvider);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Exercises'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => showDialog(
              context: context,
              builder: (context) => const CreateExerciseDialog(),
            ),
          ),
        ],
      ),
      body: exercisesAsync.when(
        data: (exercises) => Column(
          children: [
            // Default Exercises Section
            const SectionHeader(title: 'Default Exercises'),
            ...exercises.where((e) => !e.isUserCreated).map(
              (exercise) => ExerciseTile(
                exercise: exercise,
                canEdit: false,
                canDelete: false,
              ),
            ),
            
            // Custom Exercises Section  
            const SectionHeader(title: 'My Custom Exercises'),
            ...exercises.where((e) => e.isUserCreated).map(
              (exercise) => ExerciseTile(
                exercise: exercise,
                canEdit: true,
                canDelete: true,
                onEdit: () => _editExercise(context, exercise),
                onDelete: () => _deleteExercise(context, exercise),
              ),
            ),
          ],
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Error: $error')),
      ),
    );
  }
}
```

### 5. Updated Exercise Search

**Enhanced ExerciseSearchDialog:**
```dart
class ExerciseSearchDialog extends StatefulWidget {
  const ExerciseSearchDialog({super.key});

  @override
  State<ExerciseSearchDialog> createState() => _ExerciseSearchDialogState();
}

class _ExerciseSearchDialogState extends State<ExerciseSearchDialog> {
  // Remove hardcoded list - use database instead
  List<Exercise> _allExercises = [];
  List<Exercise> _filteredExercises = [];
  String _searchQuery = '';
  
  @override
  void initState() {
    super.initState();
    _loadExercises();
  }
  
  Future<void> _loadExercises() async {
    final database = ref.read(databaseProvider);
    final exercises = await database.exerciseDao.getAllActiveExercises();
    setState(() {
      _allExercises = exercises;
      _filteredExercises = exercises;
    });
  }
  
  @override
  Widget build(BuildContext context) {
    return Dialog.fullscreen(
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Add Exercise'),
          actions: [
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () => showDialog(
                context: context,
                builder: (context) => const CreateExerciseDialog(),
              ).then((_) => _loadExercises()), // Refresh after creation
            ),
          ],
        ),
        body: Column(
          children: [
            // Search bar
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value;
                    _filteredExercises = _allExercises.where((exercise) =>
                      exercise.name.toLowerCase().contains(value.toLowerCase()) ||
                      exercise.category.toLowerCase().contains(value.toLowerCase())
                    ).toList();
                  });
                },
                decoration: const InputDecoration(
                  hintText: 'Search exercises...',
                  prefixIcon: Icon(Icons.search),
                ),
              ),
            ),
            
            // Exercise list
            Expanded(
              child: ListView.builder(
                itemCount: _filteredExercises.length,
                itemBuilder: (context, index) {
                  final exercise = _filteredExercises[index];
                  return ExerciseListItem(
                    exercise: exercise,
                    onTap: () => Navigator.pop(context, exercise),
                    isUserCreated: exercise.isUserCreated,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

### 6. Implementation Steps

**Step 1: Database Migration**
1. Add new columns to exercises table
2. Migrate existing data
3. Update Exercise model

**Step 2: Remove Hardcoded List**
1. Delete hardcoded exercise list from ExerciseSearchDialog
2. Load exercises from database
3. Update Exercise model to match database structure

**Step 3: Create Management UI**
1. Create CreateExerciseDialog
2. Create ExerciseManagementScreen  
3. Add to navigation/settings

**Step 4: Update Exercise Search**
1. Use database exercises in search
2. Add "Create Exercise" button
3. Refresh list after creation

**Step 5: Add Edit/Delete Functionality**
1. Create EditExerciseDialog
2. Add soft delete functionality
3. Update exercise management

### 7. Benefits of This Design

1. **Single Source of Truth:** All exercises in database
2. **User Empowerment:** Users can create custom exercises
3. **Consistency:** Same exercise names throughout app
4. **Flexibility:** Support for any exercise type
5. **Persistence:** Custom exercises saved permanently
6. **Scalability:** Easy to add new features

### 8. File Structure

```
lib/features/workout/
├── screens/
│   ├── exercise_management_screen.dart    # NEW
│   ├── workout_session_screen.dart        # UPDATED
│   └── workout_details_screen.dart        # UPDATED
├── widgets/
│   ├── exercise_search_dialog.dart        # UPDATED
│   ├── create_exercise_dialog.dart        # NEW
│   ├── edit_exercise_dialog.dart          # NEW
│   └── exercise_tile.dart                 # NEW
├── models/
│   └── exercise.dart                      # UPDATED
└── providers/
    └── exercise_providers.dart            # NEW
```

This design solves the original problem while adding powerful user customization capabilities!
