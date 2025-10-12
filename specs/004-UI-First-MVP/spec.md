# UI-First MVP Fitness Tracker

## Overview
A fitness and diet tracker app for user's workout sessions across different exercises and their daily meals, developed with a UI-first approach using Flutter.

## Requirements

### Functional Requirements
- **Main Tab**: Display daily metrics for both diet macros and exercise, showing remaining calorie quota with color coding

- **Diet Tab**:
  - **LogFoodButton**: Log Food button for easy food entry
  - **DailyDietTargetBar**: Daily Diet Target Bar showing calorie consumption vs goal
  - **NutritionConsumedPanel**: Nutrition Consumed Panel with breakdown of nutrition types, quotas, and percentages
  - Color coding for over-goal values (red)

- **Workout Tab**:
  - **StartWorkoutButton**: Start New Workout button
  - **RoutineTemplatePanel**: Routine Template Panel for quick workout starts (Chest day, Leg day, etc.)
  - **WorkoutHistoryCalendar**: Workout History Calendar with starred workout dates
  - **WorkoutHistoryPanel**: Workout History Panel showing recent workouts with details

- **Settings Tab**:
  - **PrivateProfilePanel**: Private Profile Panel (Name, profile picture, Gender, Birthday, Current/Target Weight)
  - **FeedbackPanel**: Feedback submission panel

- **QuickEntryButton**: Plus button for quick data entry shortcuts (add food, snack, start workout, weight)

### Non-Functional Requirements
- Platform support: iOS, Android, Web
- Local-only data storage (no cloud sync)
- Responsive UI design
- Intuitive navigation between tabs

### Technical Constraints
- Flutter framework
- Riverpod for state management
- Drift (SQLite) for local database
- UI-first development: UI and navigation implemented before data models and providers

## Success Criteria
- Complete navigation between all tabs
- All UI components visible and interactive
- Smooth user experience without data functionality
- Ready for data layer integration

## Development Approach
**UI-First Strategy**: Develop complete UI navigation and components first, then implement functionality, data providers, and database in subsequent phases.