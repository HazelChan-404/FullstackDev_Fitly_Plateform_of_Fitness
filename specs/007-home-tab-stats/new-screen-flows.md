# Home Tab Stats - New Screen Flows

## Overview
Detailed navigation flows and screen designs for the new windows proposed in the Main tab UX design. These screens provide deeper analytics and actionable insights beyond the main tab overview.

## Screen 1: Deep Dive Analytics

### Purpose
Allow users to explore specific metrics in detail, understand patterns, and compare performance across different time periods.

### Navigation Triggers
- Tap on any metric tile in Today's Focus
- Tap on chart lines in Performance Trends
- Tap on achievement cards
- Tap on "View Details" buttons throughout the app

### Screen Architecture
```
┌─────────────────────────────────────────┐
│ Deep Dive Analytics Screen              │
├─────────────────────────────────────────┤
│ Navigation Bar (44pt)                   │
│ [←] Volume Analysis        [⋮] [Share] │
├─────────────────────────────────────────┤
│ Metric Header                           │
│ ┌─────────────────────────────────────┐ │
│ │ 💪 Total Volume                     │ │
│ │ ──────────────────────────────────   │ │
│ │ 15,250 lb this week                 │ │
│ │ ↑ 12% from last week                │ │
│ └─────────────────────────────────────┘ │
├─────────────────────────────────────────┤
│ Time Range Selector                     │
│ ┌──────┐ ┌──────┐ ┌──────┐ ┌──────┐ │
│ │ Week │ │Month │ │Year  │ │All   │ │
│ │ ●    │ │ ○    │ │ ○    │ │ ○    │ │
│ └──────┘ └──────┘ └──────┘ └──────┘ │
├─────────────────────────────────────────┤
│ Main Chart Area (300pt height)          │
│ ┌─────────────────────────────────────┐ │
│ │        📈 VOLUME TREND CHART      │ │
│ │ 20k┤                              │ │
│ │ 15k┤     ●●●                      │ │
│ │ 10k┤   ●○  ●●  ●                  │ │
│ │  5k┤ ●○   ○○  ●○ ●                │ │
│ │   0└─────────────────────────────   │ │
│ │    Mon Tue Wed Thu Fri Sat Sun     │ │
│ └─────────────────────────────────────┘ │
├─────────────────────────────────────────┤
│ Detailed Breakdown Section              │
│ ┌─────────────────────────────────────┐ │
│ │ Top Volume Exercises                │ │
│ │ ──────────────────────────────────   │ │
│ │ 1. Bench Press 4,500lb (30%)        │ │
│ │    📈 +15% vs last week            │ │
│ │ 2. Squats 3,800lb (25%)            │ │
│ │    📉 -5% vs last week             │ │
│ │ 3. Deadlift 2,900lb (19%)          │ │
│ │    📈 +8% vs last week             │ │ │
│ │ 4. Shoulder Press 1,850lb (12%)     │ │
│ │    → New PR this week!             │ │
│ │ 5. Rows 2,200lb (14%)              │ │
│ │    📈 +3% vs last week             │ │
│ └─────────────────────────────────────┘ │
├─────────────────────────────────────────┤
│ Personal Records Section                │
│ ┌─────────────────────────────────────┐ │
│ │ Recent Personal Records             │ │
│ │ ──────────────────────────────────   │ │
│ │ 🏆 Bench Press: 135lb (2 days ago) │ │
│ │ 🏆 Squat: 185lb (5 days ago)       │ │
│ │ 🏆 Volume Week: 15,250lb (This week)│ │
│ │                                    [View All PRs →] │
│ └─────────────────────────────────────┘ │
├─────────────────────────────────────────┤
│ Insights & Comparisons                  │
│ ┌─────────────────────────────────────┐ │
│ │ 💡 Insights                        │ │
│ │ ──────────────────────────────────   │ │
│ │ • Your chest volume increased 20%   │ │
│ │ • Consider adding more back work    │ │
│ │ • Best workout day: Wednesday       │ │
│ │                                    │ │
│ │ 🔄 Compare Periods                 │ │
│ │ ┌─────────┐ ┌─────────┐             │ │
│ │ │This Week│ │Last Week│             │ │
│ │ │15,250lb │ │13,600lb │             │ │
│ │ └─────────┘ └─────────┘             │ │
│ └─────────────────────────────────────┘ │
└─────────────────────────────────────────┘
```

### Interactive Elements
```
┌─────────────────────────────────────────┐
│ DEEP DIVE INTERACTIONS                │
├─────────────────────────────────────────┤
│ Chart Interactions:                     │
│ • Tap data point: detailed tooltip      │
│ │ ┌─────────────────────────────────┐ │ │
│ │ │ Wednesday, Oct 18               │ │ │
│ │ │ Volume: 2,850lb                 │ │ │
│ │ │ Exercises: 4                    │ │ │
│ │ │ Duration: 45min                 │ │ │
│ │ └─────────────────────────────────┘ │ │
│ • Swipe left/right: navigate weeks     │
│ • Pinch to zoom: 1x-5x magnification   │
│ • Long press: compare mode             │
│                                     │ │
│ Exercise List:                          │
│ • Tap exercise: exercise detail view    │
│ • Swipe left: quick add to workout     │
│ • Tap trend icon: exercise-specific trend│
│                                     │ │
│ Comparison Mode:                        │
│ • Select two time periods to compare    │
│ • Side-by-side chart view              │
│ │ ┌─────────────┬─────────────┐       │ │
│ │ │This Week    │Last Week    │       │ │
│ │ │15,250lb     │13,600lb     │       │ │
│ │ │    ↑12%     │             │       │ │
│ │ └─────────────┴─────────────┘       │ │
│ • Percentage change indicators        │
└─────────────────────────────────────────┘
```

### Navigation Flow
```
┌─────────────────────────────────────────┐
│ DEEP DIVE NAVIGATION FLOW             │
├─────────────────────────────────────────┤
│ Entry Points:                          │
│ Main Tab → Today's Focus → Tap Tile    │
│ Main Tab → Performance Trends → Tap Chart│
│ Main Tab → Achievements → Tap Card     │
│                                     │ │
│ Screen Transitions:                     │
│ • Slide up from bottom (300ms)          │
│ • Blur background slightly              │
│ • Maintain context from entry point     │
│                                     │ │
│ Internal Navigation:                    │
│ • Time range: instant update            │
│ • Exercise details: push new screen     │
│ • PR list: expandable modal             │
│ • Comparison mode: overlay interface    │
│                                     │ │
│ Exit Points:                            │
│ • Back button: return to previous screen│
│ • Swipe down: dismiss to main tab       │
│ • Share: native share sheet             │
│ • Home: return to main tab              │
└─────────────────────────────────────────┘
```

## Screen 2: Workout Planning Assistant

### Purpose
Provide intelligent workout suggestions based on user's training history, goals, and balance analysis.

### Navigation Triggers
- "Plan Next Workout" button from Today's Focus
- "Add [Muscle] Workout" from Training Breakdown
- "Suggest [Type] Workout" from Recommendations
- Quick add menu throughout the app

### Screen Architecture
```
┌─────────────────────────────────────────┐
│ Workout Planning Assistant              │
├─────────────────────────────────────────┤
│ Navigation Bar (44pt)                   │
│ [←] Workout Planning     [🏋️‍♂️] [History] │
├─────────────────────────────────────────┤
│ Analysis Summary                        │
│ ┌─────────────────────────────────────┐ │
│ │ Based on Your Training History      │ │
│ │ ──────────────────────────────────   │ │
│ │ ✅ Strength: Great consistency      │ │
│ │ ⚠️  Cardio: 20% below weekly goal   │ │
│ │ ⚠️  Back: Undertrained this week    │ │
│ │ ✅ Recovery: Good rest patterns     │ │
│ └─────────────────────────────────────┘ │
├─────────────────────────────────────────┤
│ Suggested Workouts                      │
│ ┌─────────────────────────────────────┐ │
│ │ 🎯 Recommended for Today            │ │
│ │ ──────────────────────────────────   │ │
│ │                                     │ │
│ │ ┌─────────────────────────────────┐ │ │
│ │ │ Back & Biceps Focus             │ │ │
│ │ │ ⏱️ 45min • 💪 Strength • 🎯 Balance│ │ │
│ │ │                                 │ │ │
│ │ │ Why: You haven't trained back   │ │ │
│ │ │ in 5 days, and it's 20% below   │ │ │
│ │ │ your weekly average             │ │ │
│ │ │                                 │ │ │
│ │ │ ┌─────────────────────────────┐ │ │ │
│ │ │ │ [Start Workout] [Preview]   │ │ │ │
│ │ │ └─────────────────────────────┘ │ │ │
│ │ └─────────────────────────────────┘ │ │
│ │                                     │ │
│ │ ┌─────────────────────────────────┐ │ │
│ │ │ Cardio Boost                   │ │ │
│ │ │ ⏱️ 30min • 🏃 Cardio • 🎯 Goal   │ │ │
│ │ │                                 │ │ │
│ │ │ Why: 20% away from weekly cardio│ │ │
│ │ │ goal, need 60min more           │ │ │
│ │ │                                 │ │ │
│ │ │ ┌─────────────────────────────┐ │ │ │
│ │ │ │ [Start Workout] [Preview]   │ │ │ │
│ │ │ └─────────────────────────────┘ │ │ │
│ │ └─────────────────────────────────┘ │ │
│ └─────────────────────────────────────┘ │
├─────────────────────────────────────────┤
│ Quick Start Options                     │
│ ┌─────────────────────────────────────┐ │
│ │ ⚡ Quick Start                     │ │
│ │ ──────────────────────────────────   │ │
│ │ ┌─────────┐ ┌─────────┐ ┌─────────┐ │ │
│ │ │Upper    │ │Lower    │ │Full    │ │ │
│ │ │Body     │ │Body     │ │Body    │ │ │
│ │ │30min    │ │30min    │ │45min   │ │ │
│ │ └─────────┘ └─────────┘ └─────────┘ │ │
│ │ ┌─────────┐ ┌─────────┐ ┌─────────┐ │ │
│ │ │Cardio   │ │HIIT     │ │Recovery│ │ │
│ │ │20min    │ │25min    │ │15min   │ │ │
│ │ └─────────┘ └─────────┘ └─────────┘ │ │
│ └─────────────────────────────────────┘ │
├─────────────────────────────────────────┤
│ Custom Options                          │
│ ┌─────────────────────────────────────┐ │
│ │ 🎛️ Custom Workout                  │ │
│ │ ──────────────────────────────────   │ │
│ │ Duration: [45min ▼]                │ │
│ │ Focus: [Balanced ▼]                │ │
│ │ Equipment: [Full Gym ▼]            │ │
│ │                                     │ │
│ │ ┌─────────────────────────────────┐ │ │
│ │ │ [Generate Workout] [Create Custom]│ │ │
│ │ └─────────────────────────────────┘ │ │
│ └─────────────────────────────────────┘ │
└─────────────────────────────────────────┘
```

### Workout Preview Modal
```
┌─────────────────────────────────────────┐
│ WORKOUT PREVIEW MODAL                  │
├─────────────────────────────────────────┤
│ ┌─────────────────────────────────────┐ │
│ │ Back & Biceps Focus Preview         │ │
│ │ ──────────────────────────────────   │ │
│ │ ⏱️ 45min • 💪 Strength • 🎯 Balance   │ │
│ │                                     │ │
│ │ Exercises (6):                       │ │
│ │ 1. Pull-ups: 3 sets × 8 reps         │ │
│ │ 2. Bent Rows: 3 sets × 10 reps       │ │
│ │ 3. Lat Pulldowns: 3 sets × 12 reps   │ │
│ │ 4. Bicep Curls: 3 sets × 12 reps     │ │
│ │ 5. Hammer Curls: 3 sets × 10 reps    │ │
│ │ 6. Face Pulls: 3 sets × 15 reps      │ │
│ │                                     │ │
│ │ Estimated Volume: 8,500lb           │ │
│ │ Estimated Calories: 280              │ │
│ │                                     │ │
│ │ ┌─────────────────────────────────┐ │ │
│ │ │ [Start Workout] [Modify] [Close]│ │ │
│ │ └─────────────────────────────────┘ │ │
│ └─────────────────────────────────────┘ │
└─────────────────────────────────────────┘
```

### Planning Logic Flow
```
┌─────────────────────────────────────────┐
│ WORKOUT PLANNING LOGIC                 │
├─────────────────────────────────────────┤
│ Data Analysis Phase:                    │
│ 1. Analyze last 7 days of workouts      │
│ 2. Calculate muscle group frequency     │
│ 3. Check progress toward weekly goals   │
│ 4. Identify recovery patterns           │
│ 5. Review personal records timeline     │
│                                     │ │
│ Recommendation Engine:                  │
│ • Balance Corrections:                  │ │
│   - Undertrained muscles (>4 days)      │ │
│   - Overtrained muscles (>3x/week)      │ │
│ • Goal Progress:                        │ │
│   - Weekly volume goals                 │ │
│   - Cardio duration targets             │ │
│   - Workout frequency objectives        │ │
│ • Recovery Management:                  │ │
│   - Deload week recommendations         │ │
│   - Light workout suggestions          │ │
│   - Rest day scheduling                │ │
│                                     │ │
│ Personalization Factors:                │
│ • User preferences (workout duration)   │ │
│ • Equipment availability                │ │
│ • Time of day patterns                  │ │
│ • Historical success rates              │ │
│ • Injury history or limitations         │ │
└─────────────────────────────────────────┘
```

## Screen 3: Progress Comparison Tool

### Purpose
Enable users to compare their performance across different time periods, identify trends, and celebrate improvements.

### Navigation Triggers
- "Compare Progress" button from Performance Trends
- Long press on charts to enter comparison mode
- From insights when progress patterns are detected

### Screen Architecture
```
┌─────────────────────────────────────────┐
│ Progress Comparison Tool                │
├─────────────────────────────────────────┤
│ Navigation Bar (44pt)                   │
│ [←] Progress Comparison    [📊] [Share] │
├─────────────────────────────────────────┤
│ Period Selection                        │
│ ┌─────────────────────────────────────┐ │
│ │ Compare Time Periods                │ │
│ │ ──────────────────────────────────   │ │
│ │ ┌─────────────┐ vs ┌─────────────┐ │ │
│ │ │This Week    │   │Last Week    │ │ │
│ │ │Oct 15-21    │   │Oct 8-14     │ │ │
│ │ └─────────────┘   └─────────────┘ │ │
│ │                                     │ │
│ │ [Custom Range] [Pre-set Options]   │ │
│ └─────────────────────────────────────┘ │
├─────────────────────────────────────────┤
│ Comparison Summary                      │
│ ┌─────────────────────────────────────┐ │
│ │ 📈 Overall Progress                 │ │
│ │ ──────────────────────────────────   │ │
│ │ ┌─────────────┬─────────────┬─────┐ │ │
│ │ │Metric       │This Week    │Change│ │ │
│ │ ├─────────────┼─────────────┼─────┤ │ │
│ │ │Workouts     │      4      │ +1  │ │ │
│ │ │Volume       │  15,250lb   │ +12%│ │ │
│ │ │Duration     │   180min    │ +5% │ │ │
│ │ │Calories     │   1,200     │ +8% │ │ │
│ │ │Exercises    │     24      │ +15%│ │ │
│ │ └─────────────┴─────────────┴─────┘ │ │
│ └─────────────────────────────────────┘ │
├─────────────────────────────────────────┤
│ Visual Comparison Charts                 │
│ ┌─────────────────────────────────────┐ │
│ │ Side-by-Side Comparison             │ │
│ │ ──────────────────────────────────   │ │
│ │ ┌─────────────┬─────────────┐       │ │
│ │ │This Week    │Last Week    │       │ │
│ │ │📊 Volume    │📊 Volume    │       │ │
│ │ │15,250lb     │13,600lb     │       │ │
│ │ │    ▲12%     │             │       │ │
│ │ └─────────────┴─────────────┘       │ │
│ │                                     │ │
│ │ ┌─────────────┬─────────────┐       │ │
│ │ │This Week    │Last Week    │       │ │
│ │ │🏃 Cardio    │🏃 Cardio    │       │ │
│ │ │  60min      │  45min      │       │ │
│ │ │    ▲33%     │             │       │ │
│ │ └─────────────┴─────────────┘       │ │
│ └─────────────────────────────────────┘ │
├─────────────────────────────────────────┤
│ Detailed Analysis                       │
│ ┌─────────────────────────────────────┐ │
│ │ 🔍 Insights & Analysis             │ │
│ │ ──────────────────────────────────   │ │
│ │ ✅ Strength Training: Excellent     │ │
│ │    Volume increased 12% with same   │ │
│ │    workout frequency                │ │
│ │                                     │ │
│ │ ✅ Cardio Progress: Great           │ │
│ │    33% increase in duration         │ │
│ │    Consistent 3x/week frequency     │ │
│ │                                     │ │
│ │ ⚠️  Exercise Variety: Good           │ │
│ │    Added 2 new exercises this week   │ │
│ │    Consider rotating exercises more  │ │
│ │                                     │ │
│ │ 🎯 Recommendations:                  │ │
│ │ • Maintain current intensity         │ │
│ │ • Focus on progressive overload      │ │
│ │ • Add mobility work 1x/week          │ │
│ └─────────────────────────────────────┘ │
├─────────────────────────────────────────┤
│ Achievement Highlights                  │
│ ┌─────────────────────────────────────┐ │
│ │ 🏆 New Achievements This Week       │ │
│ │ ──────────────────────────────────   │ │
│ │ • Personal Record: Bench Press 135lb │ │
│ │ • Most Active Week (4 workouts)      │ │
│ │ • Perfect Workout Attendance         │ │
│ │ • Volume Milestone: 15,000lb+        │ │
│ │                                     │ │
│ │ [Share Achievements] [View All]     │ │
│ └─────────────────────────────────────┘ │
└─────────────────────────────────────────┘
```

### Comparison Modes
```
┌─────────────────────────────────────────┐
│ COMPARISON MODES                      │
├─────────────────────────────────────────┤
│ Period vs Period:                      │
│ • This Week vs Last Week               │
│ • This Month vs Last Month              │
│ • Custom Date Ranges                   │
│                                     │ │
│ Goal vs Actual:                        │
│ • Weekly Goal Progress                 │
│ • Monthly Goal Achievement             │
│ • Personal Best vs Current             │ │
│                                     │ │
│ Exercise vs Exercise:                  │
│ • Bench Press Progress                 │
│ • Running Distance Trends              │
│ • Weight Lifted Evolution              │ │
│                                     │ │
│ Multi-Metric Comparison:               │
│ • Volume, Frequency, Duration together │
│ • Correlation analysis                 │
│ • Performance balance charts           │
└─────────────────────────────────────────┘
```

## Screen 4: Exercise Library Integration

### Purpose
Provide comprehensive exercise information, tutorials, and seamless integration with workout planning.

### Navigation Triggers
- "Watch Tutorial" from Learning Opportunities
- "Add to Workout" from recommendations
- Exercise names throughout the app
- Custom workout creation

### Screen Architecture
```
┌─────────────────────────────────────────┐
│ Exercise Library                        │
├─────────────────────────────────────────┤
│ Search & Filter Bar                     │
│ ┌─────────────────────────────────────┐ │
│ │ 🔍 Search exercises...              │ │
│ │ [All] [Chest] [Back] [Legs] [Arms] │ │
│ └─────────────────────────────────────┘ │
├─────────────────────────────────────────┤
│ Featured Exercise                       │
│ ┌─────────────────────────────────────┐ │
│ │ 📚 Featured: Romanian Deadlift       │ │
│ │ ──────────────────────────────────   │ │
│ │ ┌─────────┐ ┌─────────────────────┐ │ │
│ │ │  Video  │ │ Great for hamstrings │ │ │
│ │ │Thumbnail│ │ and glutes. Works     │ │ │
│ │ │         │ │ posterior chain.     │ │ │
│ │ └─────────┘ └─────────────────────┘ │ │
│ │                                 │ │ │
│ │ ⏱️ 12min • 💪 Strength • 🎯 Beginner │ │
│ │                                 │ │ │
│ │ [Watch Tutorial] [Add to Workout]   │ │
│ └─────────────────────────────────────┘ │
├─────────────────────────────────────────┤
│ Exercise Categories                     │
│ ┌─────────────────────────────────────┐ │
│ │ Chest Exercises (12)                │ │
│ │ ──────────────────────────────────   │ │
│ │ ┌─────┐ ┌─────┐ ┌─────┐ ┌─────┐   │ │
│ │ │Bench│ │Incline│ │Flyes│ │Push-ups│   │ │
│ │ │Press│ │ Press │ │     │ │        │   │ │
│ │ └─────┘ └─────┘ └─────┘ └─────┘   │ │
│ │                                 │ │
│ │ Back Exercises (15)                 │ │
│ │ ──────────────────────────────────   │ │
│ │ ┌─────┐ ┌─────┐ ┌─────┐ ┌─────┐   │ │
│ │ │Pull │ │Rows │ │Lat   │ │Dead   │   │ │
│ │ │-ups │ │     │ │Pulld │ │lifts  │   │ │
│ │ └─────┘ └─────┘ └─────┘ └─────┘   │ │
│ └─────────────────────────────────────┘ │
├─────────────────────────────────────────┤
│ Recently Used                          │
│ ┌─────────────────────────────────────┐ │
│ │ Recent: Bench Press, Squats, Rows   │ │
│ │ ──────────────────────────────────   │ │
│ │ [Clear Recent] [View History]       │ │
│ └─────────────────────────────────────┘ │
└─────────────────────────────────────────┘
```

### Exercise Detail View
```
┌─────────────────────────────────────────┐
│ Exercise Detail: Bench Press            │
├─────────────────────────────────────────┤
│ Video Player Area (200pt height)        │
│ ┌─────────────────────────────────────┐ │
│ │          [Video Player]            │ │
│ │        ▶️ 0:00 / 2:45               │ │
│ │ [Tutorial] [Form Check] [Variations]│ │
│ └─────────────────────────────────────┘ │
├─────────────────────────────────────────┤
│ Exercise Information                    │
│ ┌─────────────────────────────────────┐ │
│ │ 🏋️‍♂️ Bench Press                   │ │
│ │ ──────────────────────────────────   │ │
│ │ 💪 Primary: Chest, Triceps          │ │
│ │ 💪 Secondary: Shoulders              │ │
│ │ ⚡ Difficulty: Intermediate          │ │
│ │ 🏃 Equipment: Barbell, Bench         │ │
│ │                                     │ │
│ │ 📊 Your History                     │ │
│ │ • Personal Record: 135lb             │ │
│ │ • Total Sessions: 24                 │ │
│ │ • Average Volume: 3,200lb/session    │ │
│ │ • Last Performed: 3 days ago        │ │
│ └─────────────────────────────────────┘ │
├─────────────────────────────────────────┤
│ Quick Add Options                       │
│ ┌─────────────────────────────────────┐ │
│ │ Add to Today's Workout              │ │
│ │ ──────────────────────────────────   │ │
│ │ ┌─────────┐ ┌─────────┐ ┌─────────┐ │ │
│ │ │Warm-up  │ │Working  │ │Cool    │ │ │
│ │ │Sets     │ │Sets     │ │Down    │ │ │
│ │ │2×10@50% │ │3×8@85%  │ │1×12@70%│ │ │
│ │ └─────────┘ └─────────┘ └─────────┘ │ │
│ │                                     │ │
│ │ ┌─────────────────────────────────┐ │ │
│ │ │ [Custom Weight/Reps] [Add Now] │ │ │
│ │ └─────────────────────────────────┘ │ │
│ └─────────────────────────────────────┘ │
└─────────────────────────────────────────┘
```

## Navigation Flow Summary

### User Journey Mapping
```
┌─────────────────────────────────────────┐
│ COMPLETE USER JOURNEY                  │
├─────────────────────────────────────────┤
│ Discovery Phase:                       │
│ Main Tab → Notice Metric → Tap Tile     │
│         → Deep Dive Analytics           │
│         → Explore Trends                │
│         → Identify Patterns             │
│                                     │ │
│ Planning Phase:                        │
│ Main Tab → Plan Workout → Assistant     │
│         → Review Suggestions           │
│         → Preview Workout               │
│         → Start Session                 │
│                                     │ │
│ Learning Phase:                        │
│ Recommendations → New Exercise          │
│         → Exercise Library              │
│         → Watch Tutorial                │
│         → Add to Workout                │
│                                     │ │
│ Comparison Phase:                      │
│ Analytics → Compare Progress            │
│         → Select Periods                │
│         → Review Insights               │
│         → Share Achievements            │
│                                     │ │
│ Action Phase:                          │
│ Any Screen → Quick Add                  │
│         → Start Workout                 │
│         → Log Activity                  │
│         → Update Metrics                │
└─────────────────────────────────────────┘
```

### Screen Hierarchy
```
┌─────────────────────────────────────────┐
│ SCREEN HIERARCHY                      │
├─────────────────────────────────────────┤
│ Level 1: Main Tab                      │
│ ├─ Today's Focus                       │
│ ├─ Performance Trends                  │
│ ├─ Training Breakdown                   │
│ └─ Smart Recommendations                │
│                                     │ │
│ Level 2: Detail Screens                 │
│ ├─ Deep Dive Analytics                  │
│ ├─ Workout Planning Assistant           │
│ ├─ Progress Comparison Tool             │
│ └─ Exercise Library                    │
│                                     │ │
│ Level 3: Modal/Overlay Screens          │
│ ├─ Workout Preview                      │
│ ├─ Exercise Detail                     │
│ ├─ Achievement Details                 │
│ ├─ Comparison Settings                 │
│ └─ Share Screens                       │
│                                     │ │
│ Level 4: Micro-interactions             │
│ ├─ Quick Add Menus                     │
│ ├─ Context Menus                       │
│ ├─ Tooltips                            │
│ └─ Confirmation Dialogs                │
└─────────────────────────────────────────┘
```

### Technical Navigation Implementation
```
┌─────────────────────────────────────────┐
│ NAVIGATION IMPLEMENTATION              │
├─────────────────────────────────────────┤
│ Flutter Navigator Patterns:             │
│ • MaterialPageRoute for screen transitions│
│ • Hero animations for shared elements   │
│ • BottomSheet for modal content         │
│ • PageRouteBuilder for custom animations│
│                                     │ │
│ State Management:                       │
│ • Riverpod providers for screen state   │
│ • AutoDispose for memory management     │
│ • Family modifiers for related screens  │
│ • AsyncNotifier for data loading        │
│                                     │ │
│ Deep Linking Support:                   │
│ • /analytics/volume                     │
│ • /plan/back-biceps                    │
│ • /compare/week-vs-last                 │
│ • /exercise/bench-press                 │
│                                     │ │
│ Navigation Persistence:                 │
│ • Tab restoration on app restart        │
│ • Scroll position memory                │
│ • Selected time ranges saved           │
│ • Search history preserved             │
└─────────────────────────────────────────┘
```

---

**Document Version**: 1.0
**Created**: 2025-10-21
**Status**: New Screen Flows Complete
**Next**: Interaction pattern specifications and data visualization requirements
