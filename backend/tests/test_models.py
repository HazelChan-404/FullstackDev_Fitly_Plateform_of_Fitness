"""
Test suite for Pydantic data models
"""

import pytest
from datetime import datetime
from pydantic import ValidationError
from app.models.workout import Workout, WorkoutCreate, WorkoutUpdate, Exercise, WorkoutSet, WorkoutExercise


class TestWorkoutModels:
    """Test cases for Workout models"""

    def test_workout_valid(self):
        """Test creating a valid Workout"""
        workout_data = {
            "id": "workout123",
            "name": "Morning Workout",
            "description": "Full body workout",
            "start_time": "2023-10-05T10:00:00",
            "end_time": "2023-10-05T11:00:00",
            "exercises": []
        }

        workout = Workout(**workout_data)
        assert workout.id == "workout123"
        assert workout.name == "Morning Workout"
        assert workout.description == "Full body workout"

    def test_workout_create_valid(self):
        """Test creating a valid WorkoutCreate"""
        workout_data = {
            "name": "New Workout",
            "description": "A new workout session"
        }

        workout = WorkoutCreate(**workout_data)
        assert workout.name == "New Workout"
        assert workout.description == "A new workout session"

    def test_workout_create_missing_required(self):
        """Test WorkoutCreate with missing required field"""
        workout_data = {
            "description": "Missing name"
        }

        with pytest.raises(ValidationError) as exc_info:
            WorkoutCreate(**workout_data)

        assert "name" in str(exc_info.value)

    def test_workout_update_partial(self):
        """Test WorkoutUpdate with partial data"""
        workout_data = {
            "name": "Updated Name"
        }

        workout = WorkoutUpdate(**workout_data)
        assert workout.name == "Updated Name"
        assert workout.description is None

    def test_workout_update_empty(self):
        """Test WorkoutUpdate with empty data"""
        workout = WorkoutUpdate()
        assert workout.name is None
        assert workout.description is None


class TestExerciseModels:
    """Test cases for Exercise models"""

    def test_exercise_valid(self):
        """Test creating a valid Exercise"""
        exercise_data = {
            "id": "exercise123",
            "name": "Push-ups",
            "muscle_groups": ["chest", "triceps"],
            "equipment": "bodyweight",
            "instructions": "Basic push-up exercise"
        }

        exercise = Exercise(**exercise_data)
        assert exercise.id == "exercise123"
        assert exercise.name == "Push-ups"
        assert exercise.muscle_groups == ["chest", "triceps"]
        assert exercise.equipment == "bodyweight"

    def test_exercise_minimal(self):
        """Test Exercise with minimal required fields"""
        exercise_data = {
            "id": "exercise123",
            "name": "Running",
            "muscle_groups": ["quadriceps", "calves"]
        }

        exercise = Exercise(**exercise_data)
        assert exercise.name == "Running"
        assert exercise.muscle_groups == ["quadriceps", "calves"]
        assert exercise.equipment is None
        assert exercise.instructions is None

    def test_exercise_invalid_muscle_groups(self):
        """Test Exercise with invalid muscle_groups"""
        exercise_data = {
            "id": "exercise123",
            "name": "Push-ups",
            "muscle_groups": "not_a_list"  # Should be a list
        }

        with pytest.raises(ValidationError):
            Exercise(**exercise_data)


class TestWorkoutSetModels:
    """Test cases for WorkoutSet models"""

    def test_workout_set_valid(self):
        """Test creating a valid WorkoutSet"""
        set_data = {
            "id": "set123",
            "exercise_id": "exercise123",
            "reps": 10,
            "weight": 50.0,
            "duration": None,
            "rest_time": 60
        }

        workout_set = WorkoutSet(**set_data)
        assert workout_set.id == "set123"
        assert workout_set.exercise_id == "exercise123"
        assert workout_set.reps == 10
        assert workout_set.weight == 50.0

    def test_workout_set_with_reps_only(self):
        """Test WorkoutSet with only reps"""
        set_data = {
            "id": "set123",
            "exercise_id": "exercise123",
            "reps": 12
        }

        workout_set = WorkoutSet(**set_data)
        assert workout_set.exercise_id == "exercise123"
        assert workout_set.reps == 12
        assert workout_set.weight is None

    def test_workout_set_with_weight(self):
        """Test WorkoutSet with weight"""
        set_data = {
            "id": "set123",
            "exercise_id": "exercise123",
            "reps": 8,
            "weight": 60.5
        }

        workout_set = WorkoutSet(**set_data)
        assert workout_set.weight == 60.5

    def test_workout_set_with_duration(self):
        """Test WorkoutSet with duration"""
        set_data = {
            "id": "set123",
            "exercise_id": "exercise123",
            "duration": 30
        }

        workout_set = WorkoutSet(**set_data)
        assert workout_set.duration == 30
        assert workout_set.reps is None


class TestWorkoutExerciseModels:
    """Test cases for WorkoutExercise models"""

    def test_workout_exercise_valid(self):
        """Test creating a valid WorkoutExercise"""
        exercise_data = {
            "id": "workoutexercise123",
            "exercise_id": "exercise123",
            "notes": "Focus on form",
            "sets": []
        }

        workout_exercise = WorkoutExercise(**exercise_data)
        assert workout_exercise.id == "workoutexercise123"
        assert workout_exercise.exercise_id == "exercise123"

    def test_workout_exercise_minimal(self):
        """Test WorkoutExercise with minimal required fields"""
        exercise_data = {
            "id": "workoutexercise123",
            "exercise_id": "exercise123"
        }

        workout_exercise = WorkoutExercise(**exercise_data)
        assert workout_exercise.exercise_id == "exercise123"
        assert workout_exercise.exercise is None
        assert workout_exercise.sets == []
        assert workout_exercise.notes is None

    def test_workout_exercise_with_sets(self):
        """Test WorkoutExercise with sets"""
        set_data = {
            "id": "set123",
            "exercise_id": "exercise123",
            "reps": 10
        }

        exercise_data = {
            "id": "workoutexercise123",
            "exercise_id": "exercise123",
            "sets": [set_data]
        }

        workout_exercise = WorkoutExercise(**exercise_data)
        assert len(workout_exercise.sets) == 1
        assert workout_exercise.sets[0].reps == 10


class TestModelValidation:
    """Test cases for model validation"""

    def test_workout_invalid_datetime_format(self):
        """Test Workout with invalid datetime format"""
        workout_data = {
            "id": "workout123",
            "name": "Morning Workout",
            "start_time": "invalid-date",
            "end_time": "2023-10-05T11:00:00",
            "exercises": []
        }

        with pytest.raises(ValidationError):
            Workout(**workout_data)

    def test_workout_set_negative_values(self):
        """Test WorkoutSet with negative values"""
        set_data = {
            "id": "set123",
            "exercise_id": "exercise123",
            "reps": -5
        }

        # Note: Pydantic doesn't automatically validate negative values
        # This test shows the current behavior - you might want to add custom validators
        workout_set = WorkoutSet(**set_data)
        assert workout_set.reps == -5  # Current behavior

    def test_exercise_missing_required_id(self):
        """Test Exercise with missing required ID field"""
        exercise_data = {
            "name": "Push-ups",
            "muscle_groups": ["chest"]
        }

        with pytest.raises(ValidationError):
            Exercise(**exercise_data)

    def test_workout_missing_required_name(self):
        """Test Workout with missing required name field"""
        workout_data = {
            "id": "workout123",
            "exercises": []
        }

        with pytest.raises(ValidationError):
            Workout(**workout_data)