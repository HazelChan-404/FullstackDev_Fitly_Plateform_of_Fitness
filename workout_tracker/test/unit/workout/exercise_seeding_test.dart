import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:workout_tracker/database/app_database.dart';
import 'package:workout_tracker/database/daos.dart';

void main() {
  // Initialize Flutter test bindings for path_provider
  TestWidgetsFlutterBinding.ensureInitialized();
  
  group('Exercise Seeding Tests', () {
    late AppDatabase database;
    late ExerciseDao exerciseDao;

    setUp(() async {
      // Create in-memory database for testing
      database = AppDatabase(NativeDatabase.memory());
      exerciseDao = database.exerciseDao;
    });

    tearDown(() async {
      await database.close();
    });

    test('should seed comprehensive default exercises into database', () async {
      // Act - Get all exercises after database initialization
      final exercises = await exerciseDao.getAllActiveExercises();

      // Assert - Should have comprehensive default exercises (54 total)
      expect(exercises.length, 54, reason: 'Database should contain 54 default exercises');
      
      // Check for specific strength exercises
      final benchPress = exercises.where((e) => e.name.toLowerCase().contains('bench press')).firstOrNull;
      final squat = exercises.where((e) => e.name.toLowerCase().contains('squat')).firstOrNull;
      final deadlift = exercises.where((e) => e.name.toLowerCase().contains('deadlift')).firstOrNull;
      final shoulderPress = exercises.where((e) => e.name.toLowerCase().contains('shoulder press')).firstOrNull;
      final bicepCurls = exercises.where((e) => e.name.toLowerCase().contains('bicep curl')).firstOrNull;
      
      expect(benchPress, isNotNull, reason: 'Should have bench press exercise');
      expect(squat, isNotNull, reason: 'Should have squat exercise');
      expect(deadlift, isNotNull, reason: 'Should have deadlift exercise');
      expect(shoulderPress, isNotNull, reason: 'Should have shoulder press exercise');
      expect(bicepCurls, isNotNull, reason: 'Should have bicep curls exercise');
      
      // Check for cardio exercises
      final running = exercises.where((e) => e.name.toLowerCase().contains('running')).firstOrNull;
      final cycling = exercises.where((e) => e.name.toLowerCase().contains('cycling')).firstOrNull;
      final swimming = exercises.where((e) => e.name.toLowerCase().contains('swimming')).firstOrNull;
      
      expect(running, isNotNull, reason: 'Should have running exercise');
      expect(cycling, isNotNull, reason: 'Should have cycling exercise');
      expect(swimming, isNotNull, reason: 'Should have swimming exercise');
      
      // Check for bodyweight exercises
      final pushUps = exercises.where((e) => e.name.toLowerCase().contains('push-up')).firstOrNull;
      final pullUps = exercises.where((e) => e.name.toLowerCase().contains('pull-up')).firstOrNull;
      final burpees = exercises.where((e) => e.name.toLowerCase().contains('burpee')).firstOrNull;
      
      expect(pushUps, isNotNull, reason: 'Should have push-ups exercise');
      expect(pullUps, isNotNull, reason: 'Should have pull-ups exercise');
      expect(burpees, isNotNull, reason: 'Should have burpees exercise');
      
      // Check for flexibility exercises
      final yogaStretch = exercises.where((e) => e.name.toLowerCase().contains('yoga')).firstOrNull;
      final hamstringStretch = exercises.where((e) => e.name.toLowerCase().contains('hamstring')).firstOrNull;
      
      expect(yogaStretch, isNotNull, reason: 'Should have yoga stretch exercise');
      expect(hamstringStretch, isNotNull, reason: 'Should have hamstring stretch exercise');
      
      // Check for HIIT exercises
      final hiitWorkout = exercises.where((e) => e.name.toLowerCase().contains('hiit')).firstOrNull;
      final tabata = exercises.where((e) => e.name.toLowerCase().contains('tabata')).firstOrNull;
      
      expect(hiitWorkout, isNotNull, reason: 'Should have HIIT workout exercise');
      expect(tabata, isNotNull, reason: 'Should have Tabata exercise');
      
      // Check for circuit training exercises
      final fullBodyCircuit = exercises.where((e) => e.name.toLowerCase().contains('full body circuit')).firstOrNull;
      
      expect(fullBodyCircuit, isNotNull, reason: 'Should have full body circuit exercise');
      
      // Check for CrossFit exercises
      final boxJumps = exercises.where((e) => e.name.toLowerCase().contains('box jumps')).firstOrNull;
      final kettlebellSwings = exercises.where((e) => e.name.toLowerCase().contains('kettlebell')).firstOrNull;
      
      expect(boxJumps, isNotNull, reason: 'Should have box jumps exercise');
      expect(kettlebellSwings, isNotNull, reason: 'Should have kettlebell swings exercise');
      
      // Verify exercise structure
      if (benchPress != null) {
        expect(benchPress.exerciseType, isNotNull, reason: 'Exercise should have exerciseType populated');
        expect(benchPress.isActive, isTrue, reason: 'Default exercises should be active');
        expect(benchPress.category, isNotEmpty, reason: 'Exercise should have category');
        expect(benchPress.muscleGroups, isNotEmpty, reason: 'Exercise should have muscle groups');
        expect(benchPress.instructions, isNotEmpty, reason: 'Exercise should have instructions');
      }
      
      // Verify all categories are represented
      final categories = exercises.map((e) => e.category).toSet();
      expect(categories.length, 7, reason: 'Should have exercises in all 7 categories');
      
      // Count exercises by category
      final strengthCount = exercises.where((e) => e.category == 'strength').length;
      final cardioCount = exercises.where((e) => e.category == 'cardio').length;
      final bodyweightCount = exercises.where((e) => e.category == 'bodyweight').length;
      final flexibilityCount = exercises.where((e) => e.category == 'flexibility').length;
      final hiitCount = exercises.where((e) => e.category == 'hiit').length;
      final circuitCount = exercises.where((e) => e.category == 'circuit').length;
      final crossfitCount = exercises.where((e) => e.category == 'crossfit').length;
      
      expect(strengthCount, 15, reason: 'Should have 15 strength exercises');
      expect(cardioCount, 8, reason: 'Should have 8 cardio exercises');
      expect(bodyweightCount, 12, reason: 'Should have 12 bodyweight exercises');
      expect(flexibilityCount, 6, reason: 'Should have 6 flexibility exercises');
      expect(hiitCount, 5, reason: 'Should have 5 HIIT exercises');
      expect(circuitCount, 4, reason: 'Should have 4 circuit training exercises');
      expect(crossfitCount, 4, reason: 'Should have 4 CrossFit exercises');
    });

    test('should have exercises with proper exerciseType values', () async {
      // Act
      final exercises = await exerciseDao.getAllActiveExercises();
      
      // Assert
      expect(exercises.isNotEmpty, isTrue);
      
      for (final exercise in exercises) {
        expect(exercise.exerciseType, isNotNull, reason: 'Exercise ${exercise.name} should have exerciseType');
        expect(exercise.exerciseType, isNotEmpty, reason: 'Exercise ${exercise.name} should have non-empty exerciseType');
      }
    });

    test('should load exercise library service correctly', () async {
      // This test verifies that the exercise library service can load exercises
      // from the database without errors
      try {
        final exercises = await exerciseDao.getAllActiveExercises();
        expect(exercises, isA<List>());
        expect(exercises.length, greaterThan(0), reason: 'Should have exercises in library');
      } catch (e) {
        fail('Exercise library loading failed: $e');
      }
    });
  });
}
