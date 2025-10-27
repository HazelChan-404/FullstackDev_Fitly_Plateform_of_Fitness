Strategy: “Draft + Diff → Single Transaction”
Idea:

Load the workout → keep an immutable “original snapshot” in memory.

Let the UI edit a mutable “draft model.”

When the user taps Save, compute a diff between original and draft, then apply only the minimal changes inside one DB transaction.

If Cancel, just drop the draft—no writes.

This keeps writes tiny, atomic, and easy to sync.


1) Data you keep in memory while editing

original: deep copy of Workout + WorkoutExercise[] + Entry[]

draft: same shape but mutable

changeSet: list of commands you build as the user edits (optional optimization—see below)

Tip: Give new items temporary ids (tmp_*), then swap for real UUIDs at commit.


2) What to diff (and how)

Work at each level, generating three sets per collection:

Added: present in draft but not in original (or id starts with tmp_)

Removed: in original but not in draft

Updated: same id, but any scalar field changed (name, started_at, position, etc.)

For reorders, compare only the items whose position changed—don’t rewrite all rows.

For set rows, compare just the columns you persist (e.g., reps, weight_kg, duration_sec, distance_km, completed), not transient UI fields.


3) Commit algorithm (single transaction)

Pseudocode:

BEGIN TRANSACTION;

-- A) workout scalar updates
if draft.workout fields changed:
  UPDATE workouts SET ... , last_modified_date=now WHERE id=:id;

-- B) exercises
for each removed exercise:
  DELETE FROM workout_exercises WHERE id=:id;
  DELETE FROM entries WHERE workout_exercise_id=:id;

for each added exercise:
  INSERT INTO workout_exercises (...);
  -- if the exercise brought new entries, insert them now

for each updated exercise (fields or position changed):
  UPDATE workout_exercises SET ... , last_modified_date=now WHERE id=:id;

-- C) entries (sets/segments)
for each removed entry:
  DELETE FROM entries WHERE id=:id;

for each added entry:
  INSERT INTO entries (...);

for each updated entry:
  UPDATE entries SET ... , last_modified_date=now WHERE id=:id;

COMMIT;


In Drift, wrap this in transaction(() async { ... }).
Suspend reactive streams during the transaction to avoid rebuild storms.



4) When to build the diff

Two options:

On Save (simpler): compute the diff once when the user taps Save.

Incremental (faster big edits): push a small command into changeSet on each user edit (e.g., UpdateEntry(id, {reps:12})). On Save, you can either:

replay changeSet in one transaction, or

still compute a diff for safety (they should agree).

I prefer on-save diff for simplicity; add changeSet only if you need “unsaved changes” indicators or undo/redo.


5) SQL patterns (fast & safe)

Use UPSERTs where appropriate and batch updates:

-- Upsert entry
INSERT INTO entries (id, workout_exercise_id, exercise_def_id, type, at,
                     reps, weight_kg, duration_sec, distance_km, data_json,
                     created_date, last_modified_date)
VALUES (:id, :wkExId, :exDefId, :type, :at,
        :reps, :weightKg, :durationSec, :distanceKm, :dataJson,
        :created, :modified)
ON CONFLICT(id) DO UPDATE SET
  reps=excluded.reps,
  weight_kg=excluded.weight_kg,
  duration_sec=excluded.duration_sec,
  distance_km=excluded.distance_km,
  data_json=excluded.data_json,
  at=excluded.at,
  last_modified_date=excluded.last_modified_date;


Delete minimal: delete only ids that truly vanished.

Reorder minimal: UPDATE workout_exercises SET position=:pos WHERE id=:id only for moved ones.



6) Optimistic concurrency (for future multi-device sync)

Add two columns on workouts and workout_exercises:

updated_at (ISO datetime)

version (integer, ++ each commit)

When you commit, do:

UPDATE workouts
SET name=:name, started_at=:started, completed_at=:completed,
    last_modified_date=:now, version=version+1
WHERE id=:id AND version=:expectedVersion;


If rowsAffected=0, someone else modified this workout → show merge UI or refresh.

For cross-device sync, consider soft deletes:

Add is_deleted INTEGER DEFAULT 0.

On remove, set is_deleted=1 and keep a tombstone until sync runs.


8) Performance checklist (SQLite/Drift)

WAL mode (Write-Ahead Logging) for better concurrent reads/writes.

Foreign keys ON (PRAGMA foreign_keys=ON), with ON DELETE CASCADE already in your schema.

Prepared statements (Drift gives you this).

Indexes in place (you already have idx_entries_ex_type_time, add idx_workoutex_workout_pos(workout_id, position)).

Batch writes inside one transaction → huge speedup vs scattered writes.

Only touch changed rows (diff keeps the transaction tiny).


9) UI niceties tied to the model

Show a “Save” button only when there are unsaved changes (compare original vs draft shallow hashes).

Show “You have unsaved changes” on back if dirty.

On Save success, replace original = draft.deepCopy(), reset dirty flag.


10) Example: Drift repository (pseudo-Dart)
Future<void> saveWorkoutEdits({
  required WorkoutSnapshot original,
  required WorkoutSnapshot draft,
}) async {
  final diff = computeDiff(original, draft); // adds, updates, deletes

  await db.transaction(() async {
    if (diff.workoutUpdated) {
      await db.updateWorkouts(companionFrom(draft.workout, bumpVersion: true, now: DateTime.now()));
    }

    for (final ex in diff.exercisesRemoved) {
      await db.deleteWorkoutExerciseById(ex.id); // cascades entries
    }
    for (final ex in diff.exercisesAdded) {
      final id = ex.id.startsWith('tmp_') ? uuid.v4() : ex.id;
      await db.insertWorkoutExercise(companionFrom(ex.copyWith(id: id)));
      for (final e in ex.newEntries) {
        await db.upsertEntry(companionFrom(e.copyWith(workoutExerciseId: id)));
      }
    }
    for (final ex in diff.exercisesUpdated) {
      await db.updateWorkoutExercise(companionFrom(ex, now: DateTime.now()));
    }

    for (final entry in diff.entriesRemoved) {
      await db.deleteEntryById(entry.id);
    }
    for (final entry in diff.entriesAdded) {
      await db.upsertEntry(companionFrom(entry, now: DateTime.now()));
    }
    for (final entry in diff.entriesUpdated) {
      await db.updateEntry(companionFrom(entry, now: DateTime.now()));
    }
  });
}

11) Edge cases to handle

Rename exercise in catalog vs session snapshot: keep session snapshot name independent (as you planned).

Reassign sets to a different exercise: treat as delete + reinsert with new workout_exercise_id.

Change workout date/time affects duration: recompute derived fields only if source fields changed.

Large edits: debounce expensive recomputations (e.g., charts) until after commit.