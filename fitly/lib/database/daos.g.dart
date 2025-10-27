// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'daos.dart';

// ignore_for_file: type=lint
mixin _$UserDaoMixin on DatabaseAccessor<AppDatabase> {
  $UsersTableTable get usersTable => attachedDatabase.usersTable;
  $UserPreferencesTableTable get userPreferencesTable =>
      attachedDatabase.userPreferencesTable;
}
mixin _$UserPreferencesDaoMixin on DatabaseAccessor<AppDatabase> {
  $UserPreferencesTableTable get userPreferencesTable =>
      attachedDatabase.userPreferencesTable;
}
mixin _$ExerciseDaoMixin on DatabaseAccessor<AppDatabase> {
  $ExercisesTableTable get exercisesTable => attachedDatabase.exercisesTable;
}
mixin _$WorkoutDaoMixin on DatabaseAccessor<AppDatabase> {
  $WorkoutsTableTable get workoutsTable => attachedDatabase.workoutsTable;
}
mixin _$ExerciseEntryDaoMixin on DatabaseAccessor<AppDatabase> {
  $ExerciseEntriesTableTable get exerciseEntriesTable =>
      attachedDatabase.exerciseEntriesTable;
  $WorkoutsTableTable get workoutsTable => attachedDatabase.workoutsTable;
}
mixin _$WorkoutSetDaoMixin on DatabaseAccessor<AppDatabase> {
  $WorkoutSetsTableTable get workoutSetsTable =>
      attachedDatabase.workoutSetsTable;
}
mixin _$FeedbackDaoMixin on DatabaseAccessor<AppDatabase> {
  $FeedbackTableTable get feedbackTable => attachedDatabase.feedbackTable;
}
mixin _$WorkoutDraftDaoMixin on DatabaseAccessor<AppDatabase> {
  $WorkoutDraftsTableTable get workoutDraftsTable =>
      attachedDatabase.workoutDraftsTable;
}
