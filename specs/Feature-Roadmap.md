# Fitly Feature Roadmap

**Last Updated**: 2025-01-27
**Status**: Development Phase - Pre-Launch
**Current State**: See [Current-State-Baseline.md](./Current-State-Baseline.md)

---

## 🎯 Development Philosophy

> **Speed over data consistency during development**
> This app is not yet public. We prioritize rapid iteration and feature completeness. Database schema changes, API modifications, and data model refactoring can be done freely without migration concerns. Once launched, we'll implement proper versioning and migration strategies.

---

## Performance Targets

| Operation | Target P50 | Target P95 | Context |
|-----------|-----------|-----------|---------|
| Load workout history (month) | <100ms | <200ms | 100+ sessions |
| Calculate volume for session | <30ms | <50ms | 20 exercises |
| Save workout (full session) | <200ms | <500ms | 20 exercises, 100 sets |
| Render exercise card | <16ms | <32ms | 60fps smooth scrolling |
| Calendar range toggle | <150ms | <300ms | Week/Month/All switching |
| PR detection (per exercise) | <50ms | <100ms | Calculate 1RM, heaviest, best volume |
| Stats dashboard load | <300ms | <600ms | Full page with charts |
| Exercise search/filter | <100ms | <200ms | 50+ exercises |

---

# Feature Prioritization (Overview)

| ID | Feature Group                         | Priority | Effort | Outcome                                                              |
| -- | ------------------------------------- | -------: | -----: | -------------------------------------------------------------------- |
| F0 | Measurement Model Fix (Cardio & HIIT) |   **P0** |      L | Correct metrics & units per type; update registry                    |
| F1 | Routine System                        |   **P0** |      M | Save session as routine; start from routine; edit routine            |
| F2 | Exercise Card (Focused Mode)          |   **P0** |      L | Per-set logging, previous-set view, PR flags, sticky notes           |
| F3 | Session Overview                      |   **P0** |      S | Timer, volume/duration/sets, muscle split, notes, resume in-progress |
| F4 | Workout Tab (General View)            |   **P1** |      M | Calendar, simple stats, muscle distribution, top muscles             |
| F5 | Exercise Trends & PRs                 |   **P1** |      M | History per exercise, PRs (1RM, heaviest, volumes)                   |
| F6 | Custom Exercise Cards (Builder)       |   **P1** |      L | Create custom types (Tabata, stretches, etc.), tools & muscles       |
| F7 | Superset Support                      |   **P1** |      L | Link exercises (A/B), alternate logging, grouped progress            |
| F8 | Settings & Preferences                |   **P1** |      M | Unit preferences, 1RM formula, rest timer, theme, account            |
| X1 | Metric Registry (config)              |   **P0** |      S | Canonical mapping: type → metrics, units, validators                 |
| X2 | Rollups (optional)                    |   **P1** |      L | Daily aggregates for fast charts                                     |
| X3 | Muscle Taxonomy                       |   **P1** |      S | Preset groups + free-text tags (detail TBD)                          |
| X4 | Record Logic                          |   **P1** |      S | Client PR detection; optional flagging                               |

> **Effort**: **S** ≤ 2–3d, **M** 3–5d, **L** 5–7d.

---

## F0 — Measurement Model Fix (Cardio & HIIT)

### Current State
- ✅ **Strength**: weight (kg), reps, volume calculation working
- ✅ **Bodyweight**: reps-only tracking working
- ⚠️ **Cardio**: Only duration tracked; missing distance, pace/speed, HR, power, cadence
- ⚠️ **HIIT**: Only duration tracked; missing work_sec, rest_sec, rounds, reps
- ❌ **Stretch/Mobility**: No specific fields (duration only)

### What Needs Fixing

| Exercise Type | Current Fields | Missing Fields | Derived Metrics |
|---------------|----------------|----------------|-----------------|
| Strength | weight, reps | - | volume = weight × reps |
| Bodyweight | reps | - | total_reps |
| Cardio | duration | distance, HR, power, cadence | speed = distance ÷ duration_hours; pace = duration ÷ distance; avg_HR (future from samples) |
| HIIT/Tabata | duration | work_sec, rest_sec, rounds, reps | total_work = rounds × work_sec |
| Stretch/Mobility | duration | hold_type (static/dynamic) | total_stretch_time |
| Time-only | duration | - | - |

### Scope
- **Add database fields**: `distance_km`, `heart_rate`, `power_watts`, `cadence`, `work_sec`, `rest_sec`, `rounds`, `hold_type`
- **Update schema**: Modify `workout_sets` table to include new fields (nullable for backward compatibility)
- **Create metric registry (X1)**: Type → allowed fields mapping
- **Add UI validation**: Enforce correct fields per exercise type
- **Canonical units**: **kg** (weight), **sec** (time), **km** (distance) - UI converts to lb/mi/min
- **Derived metrics**: Auto-calculate speed (km/h) and pace (min/km), volume, total work (not stored)

### Deliverables
1. Updated `WorkoutSetsTable` schema
2. Metric registry (code or JSON)
3. UI form updates (show/hide fields based on type)
4. Validation rules (e.g., distance > 0 for cardio)
5. Unit conversion helpers (kg↔lb, km↔mi, sec↔min)

### Acceptance Criteria
- [ ] Cardio exercises show distance, pace/speed, optional HR/power/cadence fields
- [ ] HIIT exercises show work, rest, rounds fields
- [ ] Strength/bodyweight unchanged (backward compatible)
- [ ] Saving cardio/HIIT sets stores all required data
- [ ] Derived metrics (speed, pace, volume) calculate correctly
- [ ] Unit display respects user preference (kg vs lb)

### Definition of Done
- [ ] Unit tests: Field validation per type
- [ ] Unit tests: Derived metric calculations (speed, pace, 1RM)
- [ ] Integration test: Save/load cardio and HIIT workouts
- [ ] UI test: All exercise types render correct forms
- [ ] Documentation: Update data model diagram
- [ ] Code review: Metric registry is single source of truth

### Edge Cases & Questions
- **Q**: What if user changes exercise type mid-session (e.g., Cardio → Strength)?
  **A**: TBD - Either block or convert fields (lose cardio-specific data)
- **Q**: What if user logs cardio without distance (e.g., stationary bike)?
  **A**: Make distance optional; show "N/A" for pace/speed
- **Q**: Support for multiple distance units in same session (km + mi)?
  **A**: No - store canonical (km), convert on display
- **Q**: What if HR monitor provides invalid data (e.g., HR = 0 or 300)?
  **A**: Validate range: 40–220 bpm; flag as outlier but allow save

### Dependencies
- **Requires**: X1 (Metric Registry)
- **Blocks**: F2 (Exercise Card), F3 (Session Overview), F5 (Trends)

---

## F1 — Routine System

### Scope
- **Save session as routine**: Convert completed/active workout into reusable template
- **Start from routine**: Pre-load exercises, sets, weights from saved routine
- **Routine library**: List, search, filter routines
- **Edit routine**: Rename, add/remove/reorder exercises, update default weights

### Data/Schema
```sql
CREATE TABLE routines (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL,
  name TEXT NOT NULL,
  description TEXT,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
);

CREATE TABLE routine_exercises (
  id TEXT PRIMARY KEY,
  routine_id TEXT NOT NULL,
  exercise_id TEXT NOT NULL,
  position INTEGER NOT NULL, -- Display order
  plan_json TEXT NOT NULL,   -- {sets: 3, reps: 10, weight: 50, rest_sec: 90}
  notes TEXT,
  FOREIGN KEY (routine_id) REFERENCES routines(id) ON DELETE CASCADE
);
```

### UX
- **Workout detail screen**: "Save as Routine" button in menu
- **New workout screen**: "Start from Routine" button
- **Routine library**: Swipe to delete, tap to edit, long-press to rename
- **Routine editor**: Drag-reorder exercises, inline edit plan_json

### Acceptance Criteria
- [ ] Saving session creates routine with all exercises + default sets/weights
- [ ] Starting from routine pre-fills workout with all exercises
- [ ] Editing routine doesn't affect past workouts (no back-mutation)
- [ ] Deleting routine doesn't delete exercise definitions
- [ ] Routine list shows last used date, total exercises

### Definition of Done
- [ ] Unit tests: Routine CRUD operations
- [ ] Unit tests: Materialize routine → workout
- [ ] Integration test: Save routine, start from it, complete session
- [ ] UI test: Drag-reorder exercises in routine
- [ ] Documentation: User guide for routines
- [ ] Performance: Load routine library <100ms (100 routines)

### Edge Cases & Questions
- **Q**: What if user saves routine with exercises that later get deleted from library?
  **A**: Snapshot exercise name/details in `plan_json`; show "Exercise Deleted" placeholder
- **Q**: Can user save partial session (in-progress) as routine?
  **A**: Yes - only include completed sets as defaults
- **Q**: What if user starts from routine but modifies exercises during session?
  **A**: Session is independent; routine unchanged
- **Q**: Support routine folders/tags?
  **A**: Not in v1 - future enhancement

### Dependencies
- **Requires**: F0 (Measurement Model)
- **Blocks**: None

---

## F3 — Session Overview

### Scope
- **Live session timer**: Start/pause/reset with millisecond precision
- **Real-time stats**: Volume, duration, total sets, start time, end time
- **Muscle split**: Visual breakdown by muscle group (e.g., 40% Chest, 30% Back, 30% Legs)
- **Session notes**: Free-text field per workout
- **Resume banner**: If in-progress session exists, show "Resume Workout" prompt
- **Single active session**: Enforce only one active session at a time

### Data/Schema
- Use existing `workouts` table: `start_time`, `end_time`, `notes`, `status`
- Link to `exercise_entries` → `exercises.muscle_groups` (JSON array)

### UX
- **Top banner**: Timer + stats chips (Volume: 1500kg, Sets: 25, Duration: 45m)
- **Muscle split**: Horizontal bar chart or pie chart (collapsible)
- **Notes field**: Expandable text area below stats
- **Resume prompt**: Full-screen overlay with "Resume" / "Discard" buttons

### Acceptance Criteria
- [ ] Timer starts when first set logged, pauses when app backgrounds
- [ ] Timer state persists across app restarts
- [ ] Volume/sets update in real-time as sets are logged
- [ ] Muscle split calculates from all exercises in session
- [ ] Only one active session allowed (block new session if active exists)
- [ ] Resume banner shows when opening app with active session

### Definition of Done
- [ ] Unit tests: Timer state machine (start/pause/reset)
- [ ] Unit tests: Muscle split calculation (weighted by sets)
- [ ] Integration test: Timer survives backgrounding + foregrounding
- [ ] Integration test: Enforce single active session
- [ ] UI test: Stats update immediately after set logged
- [ ] Performance: Muscle split calculates <30ms (20 exercises)

### Edge Cases & Questions
- **Q**: What if timer runs for 24+ hours (forgot to end session)?
  **A**: Show warning, allow manual end time adjustment
- **Q**: What if app is killed (not just backgrounded)?
  **A**: Timer stops; calculate duration from start_time to last set logged
- **Q**: Can user edit start/end time manually?
  **A**: Yes - through time picker (already implemented)
- **Q**: What if exercise has multiple muscle groups?
  **A**: Split evenly (e.g., Bench Press: 50% Chest, 50% Triceps)

### Dependencies
- **Requires**: F0 (Measurement Model - for accurate volume)
- **Blocks**: None (independent feature)

---

## F2 — Exercise Card (Focused Mode)

### Scope
- **Previous-set display**: Show same set index from last session (e.g., "Last: 50kg × 8")
- **PR detection**: Flag when weight/reps/volume exceeds all-time best
- **PR badges**: Visual indicators (🏆 icon, gold border, etc.)
- **Sticky notes**: Per-exercise notes that persist across sessions (on exercise definition, not instance)
- **Auto-complete**: Pre-fill weight/reps from previous set

### Data/Schema
- Add `notes` field to `exercises` table (sticky notes)
- Query `workout_sets` for previous session (same exercise, same set index)
- Store PRs in `data_json` or compute on-the-fly

### UX
- **Set row**: [Set #] [Weight] [Reps] [🏆 PR] [✓ Complete]
- **Previous-set**: Grey text below inputs: "Last: 50kg × 8"
- **PR badge**: Gold 🏆 icon + "PR!" tooltip
- **Notes**: Collapsible text area below set table

### Acceptance Criteria
- [ ] Previous-set shows correct data (same exercise, same set index, last session)
- [ ] PR detection triggers for weight PR, rep PR, volume PR
- [ ] PR badges visible immediately after logging new PR
- [ ] Notes persist when revisiting exercise in future sessions
- [ ] Auto-complete fills last session's values

### Definition of Done
- [ ] Unit tests: Previous-set lookup (edge cases: new exercise, first session)
- [ ] Unit tests: PR detection (weight, reps, volume, 1RM)
- [ ] Integration test: PR flags persist across app restarts
- [ ] UI test: PR badge animates when achieved
- [ ] Performance: Previous-set query <50ms (100+ past sessions)
- [ ] Documentation: Explain PR calculation logic

### Edge Cases & Questions
- **Q**: What if user logs out-of-order (e.g., Set 3 before Set 2)?
  **A**: Previous-set still maps to set index, not chronological order
- **Q**: What if user changes exercise mid-session?
  **A**: Previous-set data resets; PRs recalculate
- **Q**: What if user deletes a set that was a PR?
  **A**: Recalculate PRs from remaining data; may promote new PR
- **Q**: Support for multiple PR types (1RM, 5RM, 10RM)?
  **A**: Not in v1 - only track heaviest weight, best reps, best volume

### Dependencies
- **Requires**: F0 (Measurement Model), F3 (Session Overview - for muscle group data)
- **Blocks**: F5 (Exercise Trends - uses same PR logic)

---

## F4 — Workout Tab (General View)

### Scope
- **User profile header**: Name, avatar, streak, total sessions
- **Simple stats**: Total volume (all-time), total sessions, active days, PRs count
- **Workout calendar**: Already implemented ✅ (dots per session)
- **Muscle distribution**: Last month vs this month (bar chart)
- **Top 10–20 muscles**: Ranked by sets or volume
- **Range toggle**: Week / Month / All-time

### Data/Perf
- On-the-fly queries with indexes (no rollups for v1)
- Cache results for current range (invalidate on new workout)

### UX
- **Header**: Circle avatar, "John Doe", "🔥 7 day streak"
- **Stats cards**: 4 tiles (Volume, Sessions, PRs, Active Days)
- **Calendar**: Already implemented ✅
- **Charts**: Muscle distribution (horizontal bars), Top muscles (list)

### Acceptance Criteria
- [ ] Stats load <300ms for 100+ sessions
- [ ] Calendar dots match actual session count
- [ ] Muscle distribution accurate (weighted by sets or volume)
- [ ] Range toggle updates stats within <150ms
- [ ] Top muscles list shows correct ranking

### Definition of Done
- [ ] Unit tests: Stats calculations (volume, sessions, active days)
- [ ] Integration test: Range toggle updates all widgets
- [ ] UI test: Muscle distribution chart renders correctly
- [ ] Performance: Full page load <600ms (100 sessions, 1000 sets)
- [ ] Documentation: Explain muscle ranking logic

### Edge Cases & Questions
- **Q**: What if user has no data for selected range?
  **A**: Show "No workouts in this range" message
- **Q**: What if muscle group data is missing (old workouts)?
  **A**: Show "Unknown" category; prompt to update exercise definitions
- **Q**: Support for custom date ranges (e.g., Jan 1–15)?
  **A**: Not in v1 - predefined ranges only

### Dependencies
- **Requires**: F3 (Session Overview - for muscle data), X2 (Optional - for performance)
- **Blocks**: None

---

## F5 — Exercise Trends & PRs

### Scope
- **Per-exercise history**: List all sessions where exercise was performed
- **PR tiles**: Heaviest weight, Best volume (single set), Best volume (session), 1RM (calculated)
- **Trend charts**: Weight over time, Volume over time, Reps over time
- **Time range**: 30 days / 90 days / All-time
- **1RM formula**: User selects Epley, Brzycki, Lander, etc.

### Data/Schema
- Query `workout_sets` filtered by `exercise_id`
- Store 1RM formula preference in `user_preferences`

### UX
- **Exercise detail screen**: Tappable from workout history
- **PR cards**: 4 tiles (Heaviest, Best Set, Best Session, 1RM)
- **Charts**: Line chart with date on X, weight/volume on Y
- **Formula selector**: Dropdown in settings (F8)

### Acceptance Criteria
- [ ] All PRs recalculate when new data added
- [ ] 1RM formula preference applied consistently
- [ ] Trend charts render smoothly (60fps)
- [ ] History list shows all sessions (most recent first)

### Definition of Done
- [ ] Unit tests: 1RM calculations (Epley, Brzycki, Lander)
- [ ] Unit tests: PR detection (all types)
- [ ] Integration test: Adding new PR updates tiles
- [ ] UI test: Trend charts zoom/pan gestures
- [ ] Performance: Load exercise history <200ms (50 sessions)

### Edge Cases & Questions
- **Q**: What if user changes 1RM formula mid-way?
  **A**: Recalculate all historical PRs; show diff in UI
- **Q**: What if exercise has gaps (no data for weeks)?
  **A**: Chart interpolates or shows gaps; user preference
- **Q**: Support for comparing multiple exercises?
  **A**: Not in v1 - single exercise view only

### Dependencies
- **Requires**: F0 (Measurement Model), F2 (Exercise Card - same PR logic), X2 (Optional)
- **Blocks**: None

---

## F6 — Custom Exercise Cards (Builder)

### Scope
- **Create custom exercises**: User-defined exercises with custom types
- **Type selection**: Strength, Cardio, Bodyweight, HIIT, Stretch, Tabata, Time-only
- **Tool selection**: Multi-select (Barbell, Dumbbells, Kettlebell, Bands, etc.)
- **Muscle tagging**: Preset groups + free-text tags
- **Tabata config**: Work interval, rest interval, rounds
- **Preview**: Show exercise card before saving

### Data/Schema
```sql
-- Add column to exercises table
ALTER TABLE exercises ADD COLUMN is_custom INTEGER DEFAULT 0;
ALTER TABLE exercises ADD COLUMN meta_json TEXT; -- {tools: [], tabata: {work: 20, rest: 10, rounds: 8}}
```

### UX
- **Exercise library**: "Create Exercise" button
- **Wizard**: Step 1 (Name), Step 2 (Type), Step 3 (Tools), Step 4 (Muscles), Step 5 (Preview)
- **Tabata config**: If type = HIIT, show interval inputs

### Acceptance Criteria
- [ ] Custom exercises show correct fields in session
- [ ] Tabata timer runs with user-defined intervals
- [ ] Custom exercises searchable in library
- [ ] Deleting custom exercise prompts warning (affects past sessions)

### Definition of Done
- [ ] Unit tests: Tabata interval calculations
- [ ] Integration test: Create → Use → Edit custom exercise
- [ ] UI test: Wizard navigation (back/forward)
- [ ] Performance: Exercise library search <100ms (100+ exercises)

### Edge Cases & Questions
- **Q**: Can user edit built-in exercises?
  **A**: No - only custom exercises editable
- **Q**: What if user creates duplicate names?
  **A**: Allow, but show warning: "Similar exercise exists"
- **Q**: Can user share custom exercises?
  **A**: Not in v1 - local only

### Dependencies
- **Requires**: F0 (Measurement Model - for type-specific fields)
- **Blocks**: None

---

## F7 — Superset Support

### Scope
- **Link exercises**: Create A/B pairs (e.g., Bench Press + Rows)
- **Alternate logging**: A1 → B1 → A2 → B2 → ...
- **Grouped progress**: Show both exercises in single card
- **Shared rest timer**: Optional countdown between supersets
- **Unlink**: Break superset without data loss

### Data/Schema
```sql
ALTER TABLE exercise_entries ADD COLUMN superset_id TEXT; -- Links A and B
```

### UX
- **Workout screen**: "Create Superset" button between exercises
- **Superset card**: Accordion with A/B sections
- **Progress indicator**: "Bench Press (3/4) | Rows (3/4)"
- **Unlink**: Swipe action to break superset

### Acceptance Criteria
- [ ] Alternating sets enforced (can't log A2 before B1)
- [ ] Unlinking preserves all logged sets
- [ ] Rest timer starts after completing both A and B
- [ ] Superset cards collapsible

### Definition of Done
- [ ] Unit tests: Superset state machine (alternate tracking)
- [ ] Integration test: Create, log, unlink superset
- [ ] UI test: Drag-reorder within superset
- [ ] Performance: Render superset card <16ms

### Edge Cases & Questions
- **Q**: Can user create tri-sets (A/B/C)?
  **A**: Not in v1 - only pairs (A/B)
- **Q**: What if user logs sets out of order?
  **A**: Show warning, allow override
- **Q**: Can user link exercises from different sessions?
  **A**: No - superset scoped to single session

### Dependencies
- **Requires**: F1 (Routine System - save supersets in routines), F2 (Exercise Card)
- **Blocks**: None

---

## F8 — Settings & Preferences

### Scope
User-configurable settings for app behavior and display.

### Features

| Setting | Options | Default | Location |
|---------|---------|---------|----------|
| **Units** | | | |
| Weight unit | kg / lb | User's locale | Settings → Units |
| Distance unit | km / mi | User's locale | Settings → Units |
| Temperature unit | °C / °F | User's locale | Settings → Units |
| **Workout Preferences** | | | |
| 1RM formula | Epley / Brzycki / Lander / Mayhew | Epley | Settings → Workout |
| Rest timer auto-start | On / Off | On | Settings → Workout |
| Rest timer duration | 30s / 60s / 90s / 120s / Custom | 90s | Settings → Workout |
| Volume calculation | Include warmups / Exclude warmups | Include | Settings → Workout |
| **Calendar & Display** | | | |
| Week start day | Sunday / Monday | Monday | Settings → Display |
| Date format | MM/DD/YYYY / DD/MM/YYYY / YYYY-MM-DD | User's locale | Settings → Display |
| Time format | 12-hour / 24-hour | User's locale | Settings → Display |
| **Theme** | | | |
| App theme | Light / Dark / System | System | Settings → Appearance |
| Accent color | Blue / Green / Purple / Red / Orange | Blue | Settings → Appearance |
| **Data & Privacy** | | | |
| Auto-backup | On / Off | On | Settings → Data |
| Backup frequency | Daily / Weekly / Manual | Daily | Settings → Data |
| Export data | CSV / JSON | - | Settings → Data |
| Delete all data | Confirmation required | - | Settings → Data |
| **Account** | | | |
| Edit profile | Name, email, avatar | - | Settings → Account |
| Change password | - | - | Settings → Account |
| Logout | - | - | Settings → Account |
| Delete account | Confirmation + password | - | Settings → Account |
| **About** | | | |
| App version | Display only | - | Settings → About |
| Privacy policy | Link | - | Settings → About |
| Terms of service | Link | - | Settings → About |
| Send feedback | Email / In-app form | - | Settings → About |

### Data/Schema
```sql
-- Extend user_preferences table (already exists)
UPDATE user_preferences SET settings_json = '{
  "units": {"weight": "kg", "distance": "km", "temp": "C"},
  "workout": {"orm_formula": "epley", "rest_timer_auto": true, "rest_timer_sec": 90},
  "display": {"week_start": "monday", "date_format": "YYYY-MM-DD", "time_format": "24h"},
  "theme": {"mode": "system", "accent": "blue"},
  "data": {"auto_backup": true, "backup_freq": "daily"}
}';
```

### UX
- **Settings screen**: Grouped sections (Units, Workout, Display, Theme, Data, Account, About)
- **Toggle switches**: On/Off settings
- **Dropdowns**: Multi-option selections
- **Sliders**: Numeric values (e.g., rest timer duration)
- **Confirmation dialogs**: Destructive actions (delete data, logout)

### Acceptance Criteria
- [ ] Changing weight unit converts all displayed values (kg ↔ lb)
- [ ] 1RM formula change recalculates PRs
- [ ] Theme change applies immediately (no restart)
- [ ] Auto-backup runs on schedule
- [ ] Export data generates valid CSV/JSON

### Definition of Done
- [ ] Unit tests: Unit conversions (kg↔lb, km↔mi)
- [ ] Unit tests: Settings persistence (save/load)
- [ ] Integration test: Change setting, restart app, verify persistence
- [ ] UI test: All settings render correctly
- [ ] Documentation: Settings reference guide

### Edge Cases & Questions
- **Q**: What if user changes units mid-session?
  **A**: Show warning; apply after session ends
- **Q**: What if backup fails (no network)?
  **A**: Retry on next app open; show error notification
- **Q**: Can user export only specific date range?
  **A**: Not in v1 - full export only

### Dependencies
- **Requires**: None (independent feature)
- **Blocks**: F5 (1RM formula setting used in Trends)

---

# Cross-Cutting Concerns

## X1 — Metric Registry (Config)

### Purpose
Single source of truth for exercise type → allowed metrics, units, and validators.

### Format
Code-based registry (Dart class) or JSON config file.

### Example
```dart
class MetricRegistry {
  static Map<ExerciseType, TypeConfig> registry = {
    ExerciseType.strength: TypeConfig(
      fields: ['weight', 'reps'],
      units: {'weight': 'kg'},
      validators: {'weight': (v) => v > 0, 'reps': (v) => v > 0 && v < 1000},
      derivedMetrics: {'volume': (w, r) => w * r},
    ),
    ExerciseType.cardio: TypeConfig(
      fields: ['distance', 'duration', 'heart_rate?', 'power?'],
      units: {'distance': 'km', 'duration': 'sec'},
      validators: {'distance': (v) => v > 0, 'duration': (v) => v > 0},
      derivedMetrics: {'speedKmh': (d, s) => d / (s / 3600)},
    ),
    // ... etc
  };
}
```

### Acceptance Criteria
- [ ] UI forms derive fields from registry (no hardcoding)
- [ ] Validation rules enforced consistently
- [ ] Adding new type only requires updating registry

### Priority
**P0**, Effort **S**

---

## X2 — Rollups (Optional for Performance)

### Purpose
Pre-aggregate daily stats to avoid scanning all sets on every query.

### Table Schema
```sql
CREATE TABLE exercise_daily_rollups (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL,
  exercise_id TEXT NOT NULL,
  date TEXT NOT NULL, -- YYYY-MM-DD
  type TEXT NOT NULL, -- strength, cardio, etc.
  sets INTEGER DEFAULT 0,
  reps INTEGER DEFAULT 0,
  volume_kg REAL DEFAULT 0,
  distance_km REAL DEFAULT 0,
  duration_sec INTEGER DEFAULT 0,
  max_weight_kg REAL DEFAULT 0,
  UNIQUE(user_id, exercise_id, date)
);
```

### When
- Maintain on write: after each set insert/update/delete
- **No migration needed** (development phase) - rebuild rollups from scratch on schema change

### Benefit
- Millisecond-speed charts and stats (avoid scanning 1000s of sets)
- Monthly comparisons render instantly

### Acceptance Criteria
- [ ] Rollups updated within <50ms after set save
- [ ] Queries using rollups <10ms (vs 200ms without)
- [ ] Rollup rebuild from scratch completes <5sec (1000 sets)

### Priority
**P1**, Effort **L**

---

## X3 — Muscle Taxonomy

### Default
Preset muscle groups:
- **Back**: Lats, Traps, Rhomboids, Erectors
- **Chest**: Pectorals (upper/mid/lower)
- **Core**: Abs, Obliques
- **Legs**: Quads, Hamstrings, Glutes, Calves
- **Arms**: Biceps, Triceps, Forearms
- **Shoulders**: Delts (front/side/rear)

### Future (TBD)
- Strict taxonomy table with parent-child relationships
- User-defined custom muscle groups
- Multi-language support

### Questions to Resolve Later
- **Q**: Can user override preset muscles for an exercise?
  **A**: TBD - likely yes, store in `exercise.muscle_groups_override`
- **Q**: How to aggregate "Upper Body" (Chest + Back + Shoulders)?
  **A**: TBD - define muscle group hierarchies
- **Q**: Primary vs secondary muscles - different weights?
  **A**: TBD - likely primary = 100%, secondary = 50%

### Priority
**P1**, Effort **S**

---

## X4 — Record Logic

### Computation
- **Client-side PR detection**: Calculate at log time (don't wait for server)
- **Optional flags**: Store `{is_pr_weight: true, is_pr_volume: true}` in `data_json`

### Backfill
- **No migration needed** (development phase) - recalculate PRs from scratch when needed

### Examples
- Heaviest weight: `MAX(weight) WHERE exercise_id = X`
- Best volume (single set): `MAX(weight * reps) WHERE exercise_id = X`
- Best volume (session): `SUM(weight * reps) WHERE workout_id = Y AND exercise_id = X`
- 1RM (Epley): `weight * (1 + reps / 30)`

### Priority
**P1**, Effort **S**

---

# Risk Register

| Risk | Impact | Probability | Mitigation |
|------|--------|-------------|------------|
| **F0 schema changes break existing data** | High | Low | Development phase - we can freely modify schema; test thoroughly before launch |
| **PR calculations disagreed with users** | Medium | High | Document formulas clearly; allow manual override; provide multiple formula options |
| **Rollup data drifts from source** | High | Medium | Add daily reconciliation job; include "Rebuild Rollups" button in settings |
| **Superset UI too complex for users** | Medium | Medium | User testing before full build; provide tutorial video |
| **Timer accuracy degrades on old devices** | Medium | Low | Use platform-native timers; test on 3+ year old devices |
| **Custom exercises cause schema conflicts** | High | Low | Validate `meta_json` schema; version control for future changes |
| **Unit conversion rounding errors accumulate** | Medium | Medium | Store canonical units only; convert on display; limit decimal precision |
| **Performance degrades with 1000+ workouts** | High | Medium | Add indexes early; monitor query times; implement X2 if needed |
| **Users accidentally delete workouts** | High | Medium | Add undo/trash system; confirm destructive actions |
| **Muscle taxonomy doesn't match user expectations** | Medium | High | Allow custom muscle groups in F6; provide common presets |

---

# Out of Scope (v1)

The following features are **NOT** being built in v1:

- ❌ **Social features**: Sharing workouts, leaderboards, friend challenges
- ❌ **Nutrition tracking**: Calorie counting, macro logging, meal planning
- ❌ **Video instructions**: Exercise demonstration videos
- ❌ **AI coaching**: Workout recommendations, form feedback
- ❌ **Wearable integration**: Apple Watch, Fitbit, Garmin sync
- ❌ **Multi-user accounts**: Family sharing, coach-athlete accounts
- ❌ **Payment/subscriptions**: Premium features, in-app purchases
- ❌ **Web app**: Browser-based version (mobile only for v1)
- ❌ **Real-time sync**: Multi-device sync (local-only for v1)
- ❌ **Advanced analytics**: Machine learning insights, injury prediction
- ❌ **Workout plans**: Structured programs (e.g., 12-week plans)
- ❌ **Progressive overload automation**: Auto-increment weights
- ❌ **Body measurements**: Weight, body fat %, measurements tracking
- ❌ **Photos**: Progress photos, before/after comparisons
- ❌ **Integrations**: Strava, MyFitnessPal, etc.

---

# Testing Strategy

| Feature | Unit Tests | Integration Tests | UI Tests | Performance Tests |
|---------|------------|-------------------|----------|-------------------|
| F0 Measurement Model | ✅ Validators per type | ✅ Save/load all types | ✅ Form rendering | ❌ |
| F1 Routine System | ✅ Routine CRUD | ✅ Materialize routine | ✅ Drag-reorder | ✅ Load 100 routines |
| F2 Exercise Card | ✅ PR detection logic | ✅ Previous-set lookup | ✅ PR badge animation | ✅ Render 100 sets |
| F3 Session Overview | ✅ Timer state machine | ✅ Timer backgrounding | ✅ Stats update live | ❌ |
| F4 Workout Tab | ✅ Stats calculations | ✅ Range toggle | ✅ Chart rendering | ✅ Load 100 sessions |
| F5 Exercise Trends | ✅ 1RM formulas | ✅ PR recalculation | ✅ Chart zoom/pan | ✅ Load 50 sessions |
| F6 Custom Exercise | ✅ Tabata intervals | ✅ Create → Use flow | ✅ Wizard navigation | ✅ Search 100 exercises |
| F7 Superset Support | ✅ Alternation logic | ✅ Create/unlink | ✅ Rest timer | ✅ Render superset card |
| F8 Settings | ✅ Unit conversions | ✅ Setting persistence | ✅ All settings render | ❌ |

**Note**: No data migration tests - we freely modify schema during development.

---

# Definition of Done (Template)

Each feature is considered "Done" when:

1. **Functionality**
   - [ ] All acceptance criteria met
   - [ ] Edge cases handled (see feature sections)
   - [ ] User stories completed

2. **Testing**
   - [ ] Unit tests pass (>80% coverage for business logic)
   - [ ] Integration tests pass (critical paths)
   - [ ] UI tests pass (if applicable)
   - [ ] Performance tests pass (if applicable)
   - [ ] Manual testing on iOS device

3. **Code Quality**
   - [ ] Code reviewed by peer (or self if solo)
   - [ ] No critical linter warnings
   - [ ] Follows project coding standards
   - [ ] Comments added for complex logic

4. **Documentation**
   - [ ] User-facing docs updated (if applicable)
   - [ ] API/schema changes documented
   - [ ] README updated (if needed)

5. **Performance**
   - [ ] Meets performance targets (see table above)
   - [ ] No memory leaks detected
   - [ ] Smooth 60fps UI rendering

6. **UX**
   - [ ] UI matches design (if applicable)
   - [ ] Accessible (screen reader support where feasible)
   - [ ] Error messages helpful
   - [ ] Loading states shown

---

# Revised Build Order

| Step | Feature | Priority | Effort | Rationale |
|-----:|---------|----------|--------|-----------|
| 1 | **F0 + X1** Measurement Model + Metric Registry | P0 | L + S = **L** | Foundation for all exercise types |
| 2 | **F3** Session Overview | P0 | S | Simpler than F2; high user value (timer, stats) |
| 3 | **F2** Exercise Card Enhancements | P0 | L | Builds on F3; adds PRs, previous-set |
| 4 | **F1** Routine System | P0 | M | Saves user time; builds on F0 |
| 5 | **F8** Settings & Preferences | P1 | M | Needed for F5 (1RM formula) and F4 (units) |
| 6 | **F4** Workout Tab | P1 | M | General stats and history view |
| 7 | **F5** Exercise Trends & PRs | P1 | M | Detailed analytics per exercise |
| 8 | **X2** Rollups (if needed) | P1 | L | Only if performance degrades in F4/F5 |
| 9 | **F6** Custom Exercise Builder | P1 | L | Advanced feature; nice-to-have |
| 10 | **F7** Superset Support | P1 | L | Power user feature; complex UI |

**Total Estimated Effort**: ~35–45 days (7–9 weeks for solo dev)

---

# Acceptance Checklists (Per Feature)

## F0: Measurement Model Fix
| Check | Status |
|-------|--------|
| Cardio exercises show distance, pace/speed, HR, power, cadence fields | ☐ |
| HIIT exercises show work, rest, rounds fields | ☐ |
| Strength/bodyweight unchanged (backward compatible) | ☐ |
| Derived metrics (speed, pace, volume) calculate correctly | ☐ |
| Canonical units (kg/sec/km) enforced | ☐ |

## F1: Routine System
| Check | Status |
|-------|--------|
| Save session → routine works | ☐ |
| Start from routine pre-loads correctly | ☐ |
| Routine edits don't mutate past workouts | ☐ |
| Deleting routine doesn't delete exercises | ☐ |

## F2: Exercise Card
| Check | Status |
|-------|--------|
| Previous-set shown correctly (same index, last session) | ☐ |
| PR flags appear for weight/reps/volume PRs | ☐ |
| Notes persist per exercise definition | ☐ |
| Auto-complete fills last session's values | ☐ |

## F3: Session Overview
| Check | Status |
|-------|--------|
| Timer starts/pauses/resets correctly | ☐ |
| Timer survives backgrounding | ☐ |
| Muscle split calculates from all exercises | ☐ |
| One active session enforced | ☐ |
| Resume banner shows when active session exists | ☐ |

## F4: Workout Tab
| Check | Status |
|-------|--------|
| Calendar dots match session count | ☐ |
| Stats load <300ms (100 sessions) | ☐ |
| Range toggle updates within <150ms | ☐ |
| Muscle distribution chart accurate | ☐ |

## F5: Exercise Trends
| Check | Status |
|-------|--------|
| PRs recalculate when new data added | ☐ |
| 1RM formula preference applied | ☐ |
| Trend charts render smoothly (60fps) | ☐ |
| History list shows all sessions | ☐ |

## F6: Custom Exercise Builder
| Check | Status |
|-------|--------|
| Custom exercises show correct fields | ☐ |
| Tabata timer runs with user intervals | ☐ |
| Custom exercises searchable | ☐ |
| Deleting custom exercise prompts warning | ☐ |

## F7: Superset Support
| Check | Status |
|-------|--------|
| Alternating sets enforced (A1→B1→A2→B2) | ☐ |
| Unlinking preserves all logged sets | ☐ |
| Rest timer starts after both A and B | ☐ |
| Superset cards collapsible | ☐ |

## F8: Settings
| Check | Status |
|-------|--------|
| Weight unit change converts all values | ☐ |
| 1RM formula change recalculates PRs | ☐ |
| Theme change applies immediately | ☐ |
| Auto-backup runs on schedule | ☐ |
| Export data generates valid CSV/JSON | ☐ |

---

**End of Roadmap** | [View Current State Baseline](./Current-State-Baseline.md)
