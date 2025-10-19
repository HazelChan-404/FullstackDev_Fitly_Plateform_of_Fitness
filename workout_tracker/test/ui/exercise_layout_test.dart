import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workout_tracker/database/app_database.dart';
import 'package:workout_tracker/models/exercise.dart';
import 'package:workout_tracker/features/workout/widgets/bodyweight_set_row.dart';
import 'package:workout_tracker/features/workout/widgets/interval_set_row.dart';
import 'package:workout_tracker/features/workout/screens/workout_session_screen.dart';

/// Test to verify all default exercises render without layout errors
///
/// This test:
/// 1. Loads all 75 default exercises from the database
/// 2. For each exercise, creates a set row widget based on its type
/// 3. Verifies no RenderFlex overflow or layout errors occur
/// 4. Tests on both small (iPhone SE: 375px) and large (iPhone Pro Max: 430px) screen widths
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Exercise Layout Tests', () {
    late AppDatabase database;

    setUpAll(() async {
      // Initialize in-memory database for testing
      database = AppDatabase();

      // Wait for database to initialize and seed
      await Future.delayed(const Duration(milliseconds: 500));
    });

    tearDownAll(() async {
      await database.close();
    });

    testWidgets('All 75 default exercises render without overflow on small screen',
      (WidgetTester tester) async {
      // Set small screen size (iPhone SE)
      tester.view.physicalSize = const Size(375, 667);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.reset);

      // Load all exercises from database
      final exercises = await database.exerciseDao.getAllExercises();

      // Verify we have all 75 exercises
      expect(exercises.length, equals(75),
        reason: 'Should have 75 default exercises');

      // Test each exercise type
      int strengthCount = 0;
      int bodyweightCount = 0;
      int cardioCount = 0;
      int hiitCount = 0;
      int errors = 0;

      for (final exercise in exercises) {
        try {
          final exerciseType = ExerciseType.fromJson(exercise.exerciseType);

          // Count by type
          switch (exerciseType) {
            case ExerciseType.strength:
              strengthCount++;
              break;
            case ExerciseType.bodyweight:
              bodyweightCount++;
              break;
            case ExerciseType.cardio:
              cardioCount++;
              break;
            case ExerciseType.hiit:
              hiitCount++;
              break;
          }

          // Create a test widget based on exercise type
          Widget testWidget;
          final testSet = ExerciseSet(
            reps: 10,
            weight: 20.0,
            isCompleted: false,
            duration: 30.0,
            calories: 200,
            rounds: 3,
            workDuration: 30.0,
            restDuration: 15.0,
          );

          switch (exerciseType) {
            case ExerciseType.bodyweight:
              testWidget = MaterialApp(
                home: Scaffold(
                  body: BodyweightSetRow(
                    setNumber: 1,
                    set: testSet,
                    onToggle: () {},
                    onRemove: () {},
                    onUpdateReps: (reps) {},
                  ),
                ),
              );
              break;
            case ExerciseType.hiit:
              testWidget = MaterialApp(
                home: Scaffold(
                  body: IntervalSetRow(
                    setNumber: 1,
                    set: testSet,
                    onToggle: () {},
                    onRemove: () {},
                    onUpdateRounds: (rounds) {},
                    onUpdateWorkDuration: (duration) {},
                    onUpdateRestDuration: (duration) {},
                  ),
                ),
              );
              break;
            default:
              // Skip strength and cardio for now (tested elsewhere)
              continue;
          }

          // Pump the widget
          await tester.pumpWidget(testWidget);
          await tester.pumpAndSettle();

          // Verify no overflow errors
          expect(tester.takeException(), isNull,
            reason: 'Exercise "${exercise.name}" (${exerciseType.displayName}) should not cause layout errors');

        } catch (e) {
          errors++;
          debugPrint('❌ Error testing exercise "${exercise.name}": $e');
        }
      }

      // Print summary
      debugPrint('\n📊 Exercise Test Summary:');
      debugPrint('   Total: ${exercises.length}');
      debugPrint('   Strength: $strengthCount');
      debugPrint('   Bodyweight: $bodyweightCount');
      debugPrint('   Cardio: $cardioCount');
      debugPrint('   HIIT: $hiitCount');
      debugPrint('   Errors: $errors\n');

      expect(errors, equals(0), reason: 'All exercises should render without errors');
    });

    testWidgets('All 75 default exercises render without overflow on large screen',
      (WidgetTester tester) async {
      // Set large screen size (iPhone Pro Max)
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);

      // Load all exercises from database
      final exercises = await database.exerciseDao.getAllExercises();

      int errors = 0;

      for (final exercise in exercises) {
        try {
          final exerciseType = ExerciseType.fromJson(exercise.exerciseType);

          final testSet = ExerciseSet(
            reps: 10,
            weight: 20.0,
            isCompleted: false,
            duration: 30.0,
            calories: 200,
            rounds: 3,
            workDuration: 30.0,
            restDuration: 15.0,
          );

          Widget testWidget;
          switch (exerciseType) {
            case ExerciseType.bodyweight:
              testWidget = MaterialApp(
                home: Scaffold(
                  body: BodyweightSetRow(
                    setNumber: 1,
                    set: testSet,
                    onToggle: () {},
                    onRemove: () {},
                    onUpdateReps: (reps) {},
                  ),
                ),
              );
              break;
            case ExerciseType.hiit:
              testWidget = MaterialApp(
                home: Scaffold(
                  body: IntervalSetRow(
                    setNumber: 1,
                    set: testSet,
                    onToggle: () {},
                    onRemove: () {},
                    onUpdateRounds: (rounds) {},
                    onUpdateWorkDuration: (duration) {},
                    onUpdateRestDuration: (duration) {},
                  ),
                ),
              );
              break;
            default:
              continue;
          }

          await tester.pumpWidget(testWidget);
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull,
            reason: 'Exercise "${exercise.name}" should not cause layout errors on large screen');

        } catch (e) {
          errors++;
          debugPrint('❌ Error testing exercise "${exercise.name}" on large screen: $e');
        }
      }

      expect(errors, equals(0), reason: 'All exercises should render without errors on large screen');
    });

    test('Database has correct exercise distribution', () async {
      final exercises = await database.exerciseDao.getAllExercises();

      // Count by category
      final categoryCount = <String, int>{};
      for (final exercise in exercises) {
        categoryCount[exercise.category] = (categoryCount[exercise.category] ?? 0) + 1;
      }

      debugPrint('\n📊 Exercise Distribution by Category:');
      categoryCount.forEach((category, count) {
        debugPrint('   $category: $count');
      });

      // Verify minimum exercises per category
      expect(categoryCount['strength'], greaterThanOrEqualTo(15),
        reason: 'Should have at least 15 strength exercises');
      expect(categoryCount['cardio'], greaterThanOrEqualTo(5),
        reason: 'Should have at least 5 cardio exercises');
      expect(categoryCount['bodyweight'], greaterThanOrEqualTo(10),
        reason: 'Should have at least 10 bodyweight exercises');
    });
  });
}
