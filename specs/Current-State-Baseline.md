# Fitly - Current State Baseline Inventory
**Last Updated**: 2025-01-27
**Purpose**: Document what's already implemented to inform roadmap planning

---

## Database Schema (Implemented)

### Core Tables
| Table | Status | Key Fields | Notes |
|-------|--------|------------|-------|
| `users` | ✅ Complete | id, email, created_at | User accounts |
| `user_preferences` | ✅ Complete | user_id, settings_json | User settings storage |
| `exercises` | ✅ Complete | id, name, category, type, muscle_groups, instructions | 50+ seed exercises |
| `workouts` | ✅ Complete | id, user_id, name, start_time, end_time, status, duration, total_volume, total_exercises, total_sets | Session tracking |
| `exercise_entries` | ✅ Complete | id, workout_id, exercise_id, position, notes | Exercise instances in workouts |
| `workout_sets` | ✅ Complete | id, entry_id, set_number, reps, weight, duration, distance, completed, data_json | Set-level data |
| `workout_drafts` | ✅ Complete | workout_id, draft_json, updated_at, created_at | Auto-save support |
| `feedback` | ✅ Complete | id, user_id, type, content, created_at | User feedback |

### Exercise Type Support
| Type | Status | Fields Used | Missing |
|------|--------|-------------|---------|
| Strength | ✅ Complete | weight, reps, volume calculation | - |
| Bodyweight | ✅ Complete | reps only | - |
| Cardio | ⚠️ Partial | duration | ❌ distance, pace, HR, power, cadence |
| HIIT | ⚠️ Partial | duration | ❌ work_sec, rest_sec, rounds |
| Flexibility/Stretch | ⚠️ Partial | duration | ❌ specific stretch fields |

---

## Features Implemented

### ✅ Workout Logging (Complete)
**Screens**:
- Workout session detail screen (`workout_session_detail_screen.dart`)
- Workout history calendar (`workout_history_calendar.dart`)

**Capabilities**:
- ✅ Create new workout session
- ✅ Add exercises to session
- ✅ Log sets with weight/reps/duration
- ✅ Track set status (not started, in progress, completed)
- ✅ Edit workout name, date, duration
- ✅ Save/discard changes
- ✅ Auto-save drafts
- ✅ Resume in-progress sessions
- ✅ View workout history by date
- ✅ Calendar view with workout indicators

**UI Features**:
- ✅ Compact session title with inline editing
- ✅ 3-column header (date, duration, exercise count)
- ✅ Exercise cards with type indicators
- ✅ Set status icons (circle/play/check)
- ✅ Save/discard buttons (bottom, state-based colors)
- ✅ Start/end time picker (text input)

### ✅ Exercise Library (Complete)
**Capabilities**:
- ✅ 50+ pre-seeded exercises
- ✅ Exercise categories (strength, cardio, bodyweight, flexibility, HIIT, circuit, CrossFit)
- ✅ Exercise types (strength, bodyweight, cardio, hiit)
- ✅ Muscle group tags (JSON array)
- ✅ Instructions (JSON array)
- ✅ Equipment tags (JSON array)
- ✅ Images support (JSON array)

**Enums**:
```dart
enum ExerciseCategory {
  strength, cardio, bodyweight, flexibility, hiit, circuit, crossfit
}

enum ExerciseType {
  strength,    // reps + weight
  bodyweight,  // reps only
  cardio,      // duration + calories
  hiit         // rounds + work/rest
}
```

### ✅ Draft System (Complete)
**Capabilities**:
- ✅ Auto-save on every change
- ✅ Draft persistence to database
- ✅ Resume unsaved sessions
- ✅ Discard draft functionality
- ✅ Optimized saver (debouncing)

**Services**:
- `WorkoutDraftManager` - Draft lifecycle management
- `OptimizedWorkoutSaver` - Batched saves
- `AutoSaveManager` - Automatic persistence

### ✅ Core Services (Complete)
| Service | Status | Purpose |
|---------|--------|---------|
| `RestTimerService` | ✅ Complete | Rest timer between sets |
| `WorkoutNamingService` | ✅ Complete | Auto-generate workout names |
| `OfflineDataManager` | ✅ Complete | Offline-first architecture |
| `SyncManager` | ✅ Complete | Data synchronization |
| `FirebaseAuthService` | ✅ Complete | Authentication |
| `FirebaseBackupService` | ✅ Complete | Cloud backup |

### ✅ Navigation & Routing (Complete)
- ✅ Bottom tab navigation
- ✅ App router with routes
- ✅ Navigation state management (Riverpod)

---

## UI/UX Features

### ✅ Workout Session Detail Screen
**Components**:
- ✅ AppBar with back button + editable title
- ✅ Session info banner (date, duration, exercise count)
- ✅ Exercise cards (icon, name, type, sets table)
- ✅ Add exercise button (bottom)
- ✅ Add set buttons (per exercise)
- ✅ Save/discard footer (conditional)

**Interactions**:
- ✅ Inline title editing (grey background on focus)
- ✅ Date picker (calendar)
- ✅ Time picker (text input for start/end)
- ✅ Set status toggle (tap icon)
- ✅ Delete set (swipe/button)
- ✅ Delete exercise (swipe/button)
- ✅ Reorder exercises (drag - likely TODO)

### ✅ Workout History Calendar
**Components**:
- ✅ Month/year header with navigation
- ✅ Calendar grid with workout indicators
- ✅ Workout dots (up to 12 per day, clock positions)
- ✅ Selected date highlighting
- ✅ Expandable workout cards below calendar
- ✅ Exercise table per workout (icon, name, stats)

**Data Display**:
- ✅ Workout name + status indicator
- ✅ Date + duration
- ✅ Exercise list with volume calculations
- ✅ Format: "5 x 50 x 4 = 1000" (sets × weight × reps = volume)
- ✅ Right-aligned volume values

---

## What's NOT Implemented

### ❌ Measurement Model (F0)
- ❌ Cardio: distance, pace, HR, power, cadence fields
- ❌ HIIT: work_sec, rest_sec, rounds fields
- ❌ Stretch: specific hold/duration fields
- ❌ Unit validation (kg/sec/km enforcement)
- ❌ Derived metrics (pace, 1RM, etc.)

### ❌ Routine System (F1)
- ❌ Save session as routine
- ❌ Start session from routine
- ❌ Routine library/management
- ❌ Edit routine functionality

### ❌ Exercise Card Enhancements (F2)
- ❌ Previous-set display (same index from last session)
- ❌ PR detection (weight, reps, volume)
- ❌ PR badges/flags
- ❌ Sticky notes per exercise definition

### ❌ Session Overview Features (F3)
- ❌ Live session timer (start/pause/reset)
- ❌ Real-time volume/duration display
- ❌ Muscle split visualization
- ❌ Session notes (per-session)
- ❌ Resume banner for in-progress session

### ❌ Workout Tab Statistics (F4)
- ❌ User profile header
- ❌ Simple stats (total volume, sessions, PRs)
- ❌ Muscle distribution chart (last vs this month)
- ❌ Top 10-20 muscle groups
- ❌ Range toggles (week/month/all)

### ❌ Exercise Trends & PRs (F5)
- ❌ Per-exercise history view
- ❌ PR tracking (1RM, heaviest, best volume)
- ❌ Trend charts (30/90/all days)
- ❌ 1RM formula selection (Epley/Brzycki)

### ❌ Custom Exercise Builder (F6)
- ❌ Create custom exercises
- ❌ Custom exercise types
- ❌ Tool selection (multi-select)
- ❌ Muscle group tagging
- ❌ Tabata interval config

### ❌ Superset Support (F7)
- ❌ Link exercises (A/B)
- ❌ Alternate set logging
- ❌ Grouped progress display
- ❌ Shared rest timer

### ❌ Settings Tab (F8)
- ❌ Unit preferences (kg/lb, km/mi)
- ❌ 1RM formula preference
- ❌ Rest timer settings
- ❌ Theme settings
- ❌ Backup/restore
- ❌ Account management

---

## Technical Debt & Known Issues

### Code Quality
| Issue | Severity | Notes |
|-------|----------|-------|
| Dead code warnings | Low | Some unused methods in `workout_session_detail_screen.dart` |
| Deprecated `withOpacity` | Low | Should use `.withValues()` for Flutter compatibility |
| Deprecated `surfaceVariant` | Low | Should use `surfaceContainerHighest` |

### Data Model
| Issue | Severity | Notes |
|-------|----------|-------|
| Inconsistent units | Medium | Some fields store kg, some store user-preferred units |
| Missing validation | Medium | No constraints on valid ranges (e.g., weight > 0) |
| No audit trail | Low | Can't track when/why data changed |

### Performance
| Issue | Severity | Notes |
|-------|----------|-------|
| No query indexes | Medium | May slow down with 100+ workouts |
| No rollup tables | Medium | Stats calculations done on-the-fly |
| Large JSON fields | Low | `data_json` may bloat over time |

### UX
| Issue | Severity | Notes |
|-------|----------|-------|
| No undo/redo | Medium | Accidental deletes are permanent |
| No exercise reordering | Medium | Can't drag-drop exercises in session |
| No bulk operations | Low | Can't delete multiple sets at once |

---

## Development Environment

### Tech Stack
- **Framework**: Flutter 3.x
- **Language**: Dart 3.x
- **Database**: Drift (SQLite)
- **State Management**: Riverpod
- **Backend**: Firebase (Auth, Backup)
- **Platform**: iOS (primary), Android (future)

### Build Tools
- Xcode (iOS)
- Firebase CLI
- Flutter DevTools

---

## Next Steps (From Roadmap)

1. **F0**: Fix measurement model for cardio/HIIT
2. **X1**: Create metric registry (type → fields mapping)
3. **F3**: Session overview (timer, stats, muscle split)
4. **F2**: Exercise card enhancements (previous-set, PRs)
5. **F1**: Routine system

---

**Note**: This is a living document. Update as features are completed or new gaps are discovered.
