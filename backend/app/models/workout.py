"""
Workout-related data models
"""

from pydantic import BaseModel, Field
from typing import List, Optional
from datetime import datetime


class Exercise(BaseModel):
    """Exercise model"""
    id: str = Field(..., description="Exercise ID")
    name: str = Field(..., description="Exercise name")
    muscle_groups: List[str] = Field(..., description="Targeted muscle groups")
    equipment: Optional[str] = Field(None, description="Required equipment")
    instructions: Optional[str] = Field(None, description="Exercise instructions")


class WorkoutSet(BaseModel):
    """Single set in a workout"""
    id: str = Field(..., description="Set ID")
    exercise_id: str = Field(..., description="Exercise ID")
    reps: Optional[int] = Field(None, description="Number of repetitions")
    weight: Optional[float] = Field(None, description="Weight used")
    duration: Optional[int] = Field(None, description="Duration in seconds")
    rest_time: Optional[int] = Field(None, description="Rest time in seconds")


class WorkoutExercise(BaseModel):
    """Exercise within a workout"""
    id: str = Field(..., description="Workout exercise ID")
    exercise_id: str = Field(..., description="Exercise ID")
    exercise: Optional[Exercise] = Field(None, description="Exercise details")
    sets: List[WorkoutSet] = Field(default_factory=list)
    notes: Optional[str] = Field(None, description="Exercise notes")


class Workout(BaseModel):
    """Workout model"""
    id: str = Field(..., description="Workout ID")
    name: str = Field(..., description="Workout name")
    description: Optional[str] = Field(None, description="Workout description")
    start_time: Optional[datetime] = Field(None, description="Workout start time")
    end_time: Optional[datetime] = Field(None, description="Workout end time")
    exercises: List[WorkoutExercise] = Field(default_factory=list)
    notes: Optional[str] = Field(None, description="Workout notes")
    duration_seconds: Optional[int] = Field(None, description="Total workout duration")


class WorkoutCreate(BaseModel):
    """Workout creation model"""
    name: str = Field(..., description="Workout name")
    description: Optional[str] = Field(None, description="Workout description")


class WorkoutUpdate(BaseModel):
    """Workout update model"""
    name: Optional[str] = Field(None, description="Workout name")
    description: Optional[str] = Field(None, description="Workout description")
    end_time: Optional[datetime] = Field(None, description="Workout end time")
    notes: Optional[str] = Field(None, description="Workout notes")