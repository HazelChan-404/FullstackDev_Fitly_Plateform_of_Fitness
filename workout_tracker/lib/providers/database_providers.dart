import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workout_tracker/database/app_database.dart';
import 'package:workout_tracker/providers/auth_providers.dart';

/// Provider for the AppDatabase instance
/// This is the main database singleton
final databaseProvider = Provider<AppDatabase>((ref) {
  return AppDatabase();
});

/// Provider for current user from the mock auth system
/// Maps MockUser to our database User type
final currentUserProvider = Provider<MockUser?>((ref) {
  return ref.watch(userProvider);
});

/// Provider for current user ID
final currentUserIdProvider = Provider<String?>((ref) {
  final user = ref.watch(currentUserProvider);
  return user?.uid;
});

/// Provider for WorkoutManager's database
/// This ensures WorkoutManager gets the database instance with proper lifecycle
final workoutManagerDatabaseProvider = Provider<AppDatabase>((ref) {
  return ref.watch(databaseProvider);
});
