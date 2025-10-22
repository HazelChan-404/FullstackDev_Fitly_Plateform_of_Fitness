# Home Tab Stats - Section Wireframes

## Overview
Detailed wireframe designs for each section of the Main tab, showing exact layouts, interactions, and visual hierarchy for mobile devices.

## Section 1: Today's Focus - Detailed Wireframe

### Mobile Layout (375x812px - iPhone X/11/12)
```
┌─────────────────────────────────────────┐
│ Status Bar (44pt)                       │
├─────────────────────────────────────────┤
│ Navigation Bar (44pt)                   │
│ [≡] Fitly        [🔔] [👤]              │
├─────────────────────────────────────────┤
│ PULL-TO-REFRESH AREA (20pt)             │
│ ↻ Pull to refresh                       │
├─────────────────────────────────────────┤
│ TODAY'S FOCUS SECTION                   │
│ ┌─────────────────────────────────────┐ │
│ │ Header (16pt padding)               │ │
│ │ Today's Focus                        │ │
│ │ ──────────────────────────────────   │ │
│ │                                     │ │
│ │ Quick Actions Row (12pt spacing)    │ │
│ │ ┌─────────┐ ┌─────────┐ ┌─────────┐ │ │
│ │ │Start    │ │Quick    │ │Log      │ │ │
│ │ │Workout  │ │Add      │ │Activity │ │ │
│ │ │🎯       │ │⚡       │ │📝       │ │ │
│ │ └─────────┘ └─────────┘ └─────────┘ │ │
│ │   100pt      100pt      100pt       │ │
│ │                                     │ │
│ │ Today's Progress Grid               │ │
│ │ ┌─────────────┐ ┌─────────────┐     │ │
│ │ │ Sessions    │ │ Duration    │     │ │
│ │ │      2      │ │    45min    │     │ │
│ │ │ 🏋️‍♂️         │ │ ⏱️          │     │ │
│ │ └─────────────┘ └─────────────┘     │ │
│ │                                     │ │
│ │ ┌─────────────┐ ┌─────────────┐     │ │
│ │ │ Calories    │ │ Exercises   │     │ │
│ │ │     320     │ │      8      │     │ │
│ │ │ 🔥          │ │ 💪          │     │ │
│ │ └─────────────┘ └─────────────┘     │ │
│ │                                     │ │
│ │ Streak Banner (60pt height)         │ │
│ │ ┌─────────────────────────────────┐ │ │
│ │ │ 🔥 3 Day Streak! Keep it going! │ │ │
│ │ │                                 │ │ │
│ │ │ [Share] [View History]          │ │ │
│ │ └─────────────────────────────────┘ │ │
│ └─────────────────────────────────────┘ │
├─────────────────────────────────────────┤
│ [Continue with other sections...]       │
└─────────────────────────────────────────┘
```

### Interactive Elements Specification
```
┌─────────────────────────────────────────┐
│ INTERACTION STATES                     │
├─────────────────────────────────────────┤
│ Start Workout Button:                   │
│ • Default: Blue background, white text  │
│ • Pressed: Darker blue, scale(0.95)    │
│ • Disabled: Gray background            │
│ • Icon: 🎯 (20pt)                      │
│                                     │ │
│ Quick Add Button:                      │
│ • Default: Green background, white text │
│ • Pressed: Darker green, scale(0.95)   │
│ • Icon: ⚡ (20pt)                       │
│                                     │ │
│ Log Activity Button:                   │
│ • Default: Purple background, white    │
│ • Pressed: Darker purple, scale(0.95)  │
│ • Icon: 📝 (20pt)                       │
│                                     │ │
│ Progress Tiles:                        │
│ • Default: Light background, border    │
│ • Pressed: Highlight border, scale(0.98)│
│ • Ripple effect on touch               │
│ • Icon: 24pt, colored by metric type   │
│ • Value: 28pt bold text                │
│ • Label: 12pt medium text              │
└─────────────────────────────────────────┘
```

### Animation Specifications
```
┌─────────────────────────────────────────┐
│ TODAY'S FOCUS ANIMATIONS               │
├─────────────────────────────────────────┤
│ Section Load-in:                       │
│ • Header slides down from top (300ms)   │
│ • Quick actions fade in (400ms, delay 100ms)│
│ • Progress tiles cascade (400ms, stagger 50ms)│
│ • Streak banner slides up (300ms, delay 200ms)│
│                                     │ │
│ Button Press:                          │
│ • Scale down to 0.95 (100ms)           │
│ • Scale back to 1.0 (100ms)            │
│ • Haptic feedback: light tap           │
│                                     │ │
│ Tile Selection:                        │
│ • Border highlight (200ms)             │
│ • Scale down to 0.98 (150ms)           │
│ • Navigate to detail (300ms)           │
│                                     │ │
│ Streak Update:                         │
│ • Fire animation: flames rise (800ms)  │
│ • Number count up (600ms)              │
│ • Confetti for milestones (1000ms)     │
└─────────────────────────────────────────┘
```

## Section 2: Performance Trends - Detailed Wireframe

### Mobile Layout
```
┌─────────────────────────────────────────┐
│ PERFORMANCE TRENDS SECTION             │
│ ┌─────────────────────────────────────┐ │
│ │ Header (16pt padding)               │ │
│ │ Performance Trends                   │ │
│ │ ──────────────────────────────────   │ │
│ │                                     │ │
│ │ Time Range Selector                  │ │
│ │ ┌─────────┐ ┌─────────┐             │ │
│ │ │  Week   │ │  Month  │             │ │
│ │ │ ● Active│ │ ○       │             │ │
│ │ └─────────┘ └─────────┘             │ │
│ │                                     │ │
│ │ Weekly Progress Chart (200pt height)│ │
│ │ ┌─────────────────────────────────┐ │ │
│ │ │        📈 LINE GRAPH            │ │ │
│ │ │ 100%┤                          │ │ │
│ │ │  80%┤     ●━━━━○               │ │ │
│ │ │  60%┤   ●━━●━━○                 │ │ │
│ │ │  40%┤ ●○━━●━━                   │ │ │
│ │ │  20%┤                          │ │ │
│ │ │   0%└─────────────────────────   │ │ │
│ │ │      Mon Tue Wed Thu Fri Sat    │ │ │
│ │ └─────────────────────────────────┘ │ │
│ │                                     │ │
│ │ Legend                              │ │
│ │ ● Volume  ● Workouts  ● Duration   │ │
│ │                                     │ │
│ │ Recent Achievements                 │ │
│ │ ┌─────────────────────────────────┐ │ │
│ │ │ 🎯 PR: Bench Press 135lb        │ │ │
│ │ │ 2 days ago                      │ │ │
│ │ │ [Share] [Details] →             │ │ │
│ │ └─────────────────────────────────┘ │ │
│ │                                     │ │
│ │ ┌─────────────────────────────────┐ │ │
│ │ │ 💪 New Volume Record: 10,500lb  │ │ │
│ │ │ This week                       │ │ │
│ │ │ [Share] [Details] →             │ │ │
│ │ └─────────────────────────────────┘ │ │
│ └─────────────────────────────────────┘ │
└─────────────────────────────────────────┘
```

### Chart Interaction States
```
┌─────────────────────────────────────────┐
│ CHART INTERACTION STATES               │
├─────────────────────────────────────────┤
│ Default State:                          │
│ • All three lines visible, semi-transparent│
│ • Grid lines light gray                 │
│ • Data points 4pt circles               │
│                                     │ │
│ Line Selection:                         │
│ • Tapped line becomes fully opaque      │
│ • Other lines fade to 30% opacity       │
│ • Selected line grows to 6pt            │
│ • Y-axis scale adjusts to selected range│
│                                     │ │
│ Data Point Selection:                   │
│ • Point grows to 8pt with white border  │
│ • Tooltip appears above point           │
│ │ ┌─────────────┐                     │ │
│ │ │ Bench Press │                     │ │
│ │ │ 135lb • 3×5 │                     │ │
│ │ └─────────────┘                     │ │
│ • Haptic feedback: medium pulse        │
│                                     │ │
│ Swipe Navigation:                       │
│ • Swipe left: Next week                 │
│ • Swipe right: Previous week            │
│ • Animation: slide horizontally (250ms) │
│ • Page indicator dots appear            │
│                                     │ │
│ Zoom Gesture:                           │
│ • Pinch to zoom: 1x-3x magnification   │
│ • Double tap: reset to default zoom     │
│ • Panning enabled when zoomed           │
└─────────────────────────────────────────┘
```

### Achievement Card Interactions
```
┌─────────────────────────────────────────┐
│ ACHIEVEMENT CARD STATES                 │
├─────────────────────────────────────────┤
│ Default State:                          │
│ • Light background, subtle shadow       │
│ • Icon: 24pt colored by achievement type│
│ • Title: 16pt bold text                 │
│ • Subtitle: 14pt medium text            │
│ • Action buttons: 32pt height           │
│                                     │ │
│ Pressed State:                          │
│ • Scale down to 0.98 (150ms)            │
│ • Shadow becomes more pronounced        │
│ • Haptic feedback: light tap            │
│                                     │ │
│ Swipe to Dismiss:                       │
│ • Swipe left reveals red background     │
│ • Card follows finger with resistance   │
│ • >50% swipe: card flies off screen     │
│ • Animation: spring physics (400ms)     │
│                                     │ │
│ Share Action:                           │
│ • Native share sheet appears            │
│ • Pre-populated achievement text        │
│ │ "New PR: Bench Press 135lb on Fitly!"│ │
│ • Include achievement image if possible │
└─────────────────────────────────────────┘
```

## Section 3: Training Breakdown - Detailed Wireframe

### Mobile Layout
```
┌─────────────────────────────────────────┐
│ TRAINING BREAKDOWN SECTION              │
│ ┌─────────────────────────────────────┐ │
│ │ Header (16pt padding)               │ │
│ │ Training Breakdown                   │ │
│ │ ──────────────────────────────────   │ │
│ │                                     │ │
│ │ Muscle Group Distribution            │ │
│ │ ┌─────────────────────────────────┐ │ │
│ │ │        🍩 DONUT CHART           │ │ │
│ │ │     Chest 25%  ■■■■■           │ │ │
│ │ │     Legs   30%  ■■■■■■          │ │ │
│ │ │     Back   20%  ■■■■            │ │ │
│ │ │     Arms   15%  ■■■             │ │ │
│ │ │     Core   10%  ■■              │ │ │
│ │ │                                 │ │ │
│ │ │ 💪 Most Trained: Legs           │ │ │
│ │ └─────────────────────────────────┘ │ │
│ │ Tap to see detailed exercise list   │ │
│ │                                     │ │
│ │ Exercise Type Mix                    │ │
│ │ ┌─────────────────────────────────┐ │ │
│ │ │ 📊 BAR CHART                    │ │ │
│ │ │ Strength    █████████ 60%       │ │ │
│ │ │ Cardio      ████████ 40%        │ │ │
│ │ │ HIIT        ██ 10%              │ │ │
│ │ │ Bodyweight  ███ 15%             │ │ │
│ │ └─────────────────────────────────┘ │ │
│ │                                     │ │
│ │ Focus Areas This Week                │ │
│ │ ┌─────────────────────────────────┐ │ │
│ │ │ ✅ Chest & Triceps              │ │ │
│ │ │    8 exercises, 3 sessions      │ │ │
│ │ │    Great balance!               │ │ │
│ │ │                                 │ │ │
│ │ │ ⚠️  Back & Biceps               │ │ │
│ │ │    Only 2 exercises this week   │ │ │
│ │ │    [Add Back Workout]           │ │ │
│ │ │                                 │ │ │
│ │ │ 📈 Overall Balance: Good         │ │ │
│ │ │    Training is well-distributed │ │ │
│ │ └─────────────────────────────────┘ │ │
│ └─────────────────────────────────────┘ │
└─────────────────────────────────────────┘
```

### Donut Chart Interaction
```
┌─────────────────────────────────────────┐
│ DONUT CHART INTERACTIONS               │
├─────────────────────────────────────────┤
│ Default State:                          │
│ • 5 segments with distinct colors       │
│ • Center text: "This Week"              │
│ • Subtle shadow on chart                │
│                                     │ │
│ Segment Selection:                      │
│ • Tap segment: expands outward 8pt      │
│ • Other segments fade to 50%            │
│ • Center text changes to segment name   │
│ │ "Chest - 25%"                       │ │
│ • List of exercises appears below       │
│ │ • Bench Press: 3 sessions            │ │
│ │ • Incline Press: 2 sessions          │ │
│ │ • Flyes: 1 session                   │ │
│                                     │ │
│ Animation:                              │
│ • Segment expansion: spring (300ms)     │
│ • Text change: fade (200ms)             │
│ • Exercise list: slide up (400ms)       │
│ • Haptic feedback: medium pulse        │
│                                     │ │
│ Legend Interaction:                     │
│ • Tap legend item: same as segment tap  │
│ • Selected item highlights             │
│ • Quick filter for exercise list        │
└─────────────────────────────────────────┘
```

### Focus Areas Interaction
```
┌─────────────────────────────────────────┐
│ FOCUS AREAS INTERACTIONS               │
├─────────────────────────────────────────┤
│ Status Indicators:                      │
│ ✅ Good (Green):                        │
│ • Background: light green               │
│ • Icon: checkmark in circle             │
│ • Message: positive reinforcement       │
│                                     │ │
│ ⚠️  Warning (Yellow):                   │
│ • Background: light yellow              │
│ • Icon: exclamation in triangle         │
│ • Message: improvement suggestion       │
│ • Action button: suggested workout      │
│                                     │ │
│ ❌ Alert (Red):                          │
│ • Background: light red                 │
│ • Icon: alert circle                    │
│ • Message: urgent attention needed      │
│ • Action button: immediate recommendation│
│                                     │ │
│ Action Buttons:                         │
│ • "Add [Muscle] Workout"                │
│ • Navigates to workout creation         │
│ • Pre-selects relevant exercises        │
│ • Highlights undertrained areas         │
│                                     │ │
│ Progress Indicator:                     │
│ • Visual balance meter                  │
│ │ ┌─────────────────────────────────┐ │ │
│ │ │ ████████░░ 80% Balanced         │ │ │
│ │ └─────────────────────────────────┘ │ │
│ • Tap for detailed balance analysis    │
└─────────────────────────────────────────┘
```

## Section 4: Smart Recommendations - Detailed Wireframe

### Mobile Layout
```
┌─────────────────────────────────────────┐
│ SMART RECOMMENDATIONS SECTION           │
│ ┌─────────────────────────────────────┐ │
│ │ Header (16pt padding)               │ │
│ │ Smart Recommendations                 │ │
│ │ ──────────────────────────────────   │ │
│ │                                     │ │
│ │ Training Balance Alert                │ │
│ │ ┌─────────────────────────────────┐ │ │
│ │ │ 💡 Try leg focus tomorrow -     │ │ │
│ │ │  you haven't trained legs in 5d │ │ │
│ │ │                                 │ │ │
│ │ │ ┌─────────────────────────────┐ │ │ │
│ │ │ │ [Suggest Leg Workout]       │ │ │ │
│ │ │ └─────────────────────────────┘ │ │ │
│ │ │ [Dismiss] [Remind Later]       │ │ │
│ │ └─────────────────────────────────┘ │ │
│ │                                     │ │
│ │ Progress Goal                        │ │
│ │ ┌─────────────────────────────────┐ │ │
│ │ │ 🎯 Increase cardio by 10min to  │ │ │
│ │ │  reach your weekly goal         │ │ │
│ │ │                                 │ │ │
│ │ │ Progress: ████████░░ 80%        │ │ │
│ │ │ 240min / 300min this week       │ │ │
│ │ │                                 │ │ │
│ │ │ [Quick Start Cardio]            │ │ │
│ │ └─────────────────────────────────┘ │ │
│ │                                     │ │
│ │ Recovery Suggestion                  │ │
│ │ ┌─────────────────────────────────┐ │ │
│ │ │ 🔄 Time for deload week -       │ │ │
│ │ │  3 weeks of intense training    │ │ │
│ │ │                                 │ │ │
│ │ │ ┌─────────┐ ┌─────────┐         │ │ │
│ │ │ │Light    │ │Rest     │         │ │ │
│ │ │ │Workout  │ │Day      │         │ │ │
│ │ │ └─────────┘ └─────────┘         │ │ │
│ │ └─────────────────────────────────┘ │ │
│ │                                     │ │
│ │ Learning Opportunity                 │ │
│ │ ┌─────────────────────────────────┐ │ │
│ │ │ 📚 New exercise: Romanian      │ │ │
│ │ │  Deadlift - great for hamstrings│ │ │
│ │ │                                 │ │ │
│ │ │ [Watch Tutorial] [Add to Workout]│ │ │
│ │ └─────────────────────────────────┘ │ │
│ └─────────────────────────────────────┘ │
└─────────────────────────────────────────┘
```

### Recommendation Card States
```
┌─────────────────────────────────────────┐
│ RECOMMENDATION CARD STATES             │
├─────────────────────────────────────────┤
│ Priority Levels:                        │
│ 🔴 High Priority:                       │
│ • Red accent border (2pt)               │
│ • Pulsing icon animation                │
│ • Appears first in list                 │
│                                     │ │
│ 🟡 Medium Priority:                     │
│ • Yellow accent border (1pt)            │
│ • Static icon                           │
│ • Standard position in list             │
│                                     │ │
│ 🟢 Low Priority:                        │
│ • Green accent border (1pt)             │
│ • Subtle icon                           │
│ • Appears after high/medium             │
│                                     │ │
│ Interaction States:                     │
│ Default:                                │
│ • Light background, rounded corners    │
│ • Icon: 20pt colored by priority       │
│ • Title: 16pt medium text               │
│ • Description: 14pt regular text        │
│                                     │ │
│ Pressed:                                │
│ • Scale down to 0.98 (150ms)            │
│ • Background darkens slightly          │
│ • Haptic feedback: light tap            │
│                                     │ │
│ Dismissed:                              │
│ • Fade out (300ms)                      │
│ • Slide up and disappear                │
│ • "Undo" option appears briefly        │
│                                     │ │
│ Action Buttons:                         │
│ • Primary action: colored background    │
│ • Secondary actions: outlined style     │
│ • Minimum touch target: 44x44pt         │
└─────────────────────────────────────────┘
```

### Progress Bar Visualization
```
┌─────────────────────────────────────────┐
│ PROGRESS BAR SPECIFICATIONS            │
├─────────────────────────────────────────┤
│ Visual Design:                          │
│ • Height: 8pt                           │
│ • Background: light gray                │
│ • Progress: gradient fill               │
│ • Rounded corners: 4pt                  │
│                                     │ │
│ Color Coding:                           │
│ 🟢 On Track (0-80%):                    │
│ • Gradient: green to light green        │
│ • Smooth animation                      │
│                                     │ │
│ 🟡 Close (80-95%):                      │
│ • Gradient: yellow to orange            │
│ • Subtle pulsing effect                 │
│                                     │ │
│ 🔴 Behind (95-100%):                   │
│ • Gradient: orange to red               │
│ • Gentle pulsing to draw attention      │
│                                     │ │
│ ✅ Complete (100%):                     │
│ • Gradient: green to blue               │
│ • Success sparkle animation             │
│ • Checkmark appears                    │
│                                     │ │
│ Animation:                              │
│ • Progress fills from left to right     │
│ • Duration: 800ms with easing           │
│ • Updates smoothly when data changes    │
│ • Completion: celebration burst (500ms) │
└─────────────────────────────────────────┘
```

## Responsive Layout Adaptations

### Small Phone (320x568pt - iPhone SE)
```
┌─────────────────────────────────────────┐
│ SMALL PHONE ADAPTATIONS                │
├─────────────────────────────────────────┤
│ Layout Changes:                         │
│ • Reduced padding: 12pt instead of 16pt │
│ • Button height: 44pt minimum           │
│ • Font sizes reduced by 1pt              │
│ • Single column layout enforced         │
│                                     │ │
│ Today's Focus:                          │
│ • Quick actions: full width buttons     │
│ │ ┌─────────────────────────────────┐ │ │
│ │ │        Start Workout           │ │ │
│ │ └─────────────────────────────────┘ │ │
│ │ ┌─────────────────────────────────┐ │ │
│ │ │         Quick Add              │ │ │
│ │ └─────────────────────────────────┘ │ │
│ │ ┌─────────────────────────────────┐ │ │
│ │ │        Log Activity            │ │ │
│ │ └─────────────────────────────────┘ │ │
│ • Progress tiles: 2x1 grid instead of 2x2│
│ • Streak banner: full width          │
│                                     │ │
│ Charts:                                │
│ • Height reduced to 150pt             │
│ • Simplified legends                  │
│ • Larger touch targets                │
│                                     │ │
│ Recommendations:                       │
│ • Cards stack vertically              │
│ • Action buttons full width           │
│ • Reduced visual complexity           │
└─────────────────────────────────────────┘
```

### Large Phone/Phablet (428x926pt - iPhone Pro Max)
```
┌─────────────────────────────────────────┐
│ LARGE PHONE ENHANCEMENTS               │
├─────────────────────────────────────────┤
│ Layout Opportunities:                   │
│ • Increased padding: 20pt               │
│ • Larger touch targets: 48pt minimum    │
│ • Enhanced visual density              │
│ • Side-by-side elements where possible  │
│                                     │ │
│ Today's Focus:                          │
│ • Quick actions: larger icons (24pt)    │
│ • Progress tiles: enhanced data display │
│ │ ┌─────────────────────────────────┐ │ │
│ │ │ Sessions    │ +1 from yesterday │ │ │
│ │ │      2      │                   │ │ │
│ │ └─────────────────────────────────┘ │ │
│ • Streak banner: more detailed info    │
│                                     │ │
│ Charts:                                │
│ • Height increased to 250pt            │
│ • More detailed grid lines             │
│ • Enhanced tooltips with more data      │
│ • Side-by-side comparisons possible     │
│                                     │ │
│ Training Breakdown:                     │
│ • Donut and bar charts can be larger    │
│ • Exercise lists show more items        │
│ • Focus areas: more detailed metrics    │
│                                     │ │
│ Recommendations:                       │
│ • Can show 2 recommendations side-by-side│
│ • More detailed descriptions            │
│ • Enhanced action buttons with icons    │
└─────────────────────────────────────────┘
```

## Animation Timeline Specifications

### Page Load Animation Sequence
```
┌─────────────────────────────────────────┐
│ PAGE LOAD ANIMATION TIMELINE           │
├─────────────────────────────────────────┤
│ 0ms: Page background fades in           │
│ 100ms: Navigation bar slides down        │
│ 200ms: "Today's Focus" header slides in │
│ 300ms: Quick action buttons fade in      │
│ 400ms: Progress tiles cascade in         │
│    - Top left tile appears              │
│    - Top right tile (50ms delay)        │
│    - Bottom left tile (100ms delay)     │
│    - Bottom right tile (150ms delay)    │
│ 600ms: Streak banner slides up           │
│ 800ms: "Performance Trends" appears     │
│ 900ms: Time range selector fades in      │
│ 1000ms: Chart draws from left to right   │
│ 1200ms: Achievement cards slide in       │
│ 1400ms: "Training Breakdown" appears    │
│ 1500ms: Donut chart animates (clockwise) │
│ 1700ms: Bar charts grow from bottom      │
│ 1900ms: Focus areas fade in              │
│ 2100ms: "Smart Recommendations" appears  │
│ 2200ms: Recommendation cards cascade in   │
│ 2400ms: All animations complete          │
│ 2500ms: Page becomes fully interactive   │
└─────────────────────────────────────────┘
```

### Micro-interaction Specifications
```
┌─────────────────────────────────────────┐
│ MICRO-INTERACTION TIMINGS               │
├─────────────────────────────────────────┤
│ Button Press:                            │
│ • Scale down: 100ms                     │
│ • Scale up: 100ms                       │
│ • Haptic: immediate                     │
│ • Ripple effect: 300ms                  │
│                                     │ │
│ Card Selection:                          │
│ • Highlight border: 200ms                │
│ • Scale transform: 150ms                 │
│ • Navigation transition: 300ms           │
│ • Haptic: medium pulse                  │
│                                     │ │
│ Chart Interaction:                       │
│ • Point selection: 150ms                 │
│ • Tooltip appearance: 200ms              │
│ • Line highlight: 250ms                  │
│ • Data update: 300ms                    │
│                                     │ │
│ List Item Swipe:                         │
│ • Follow finger: immediate               │
│ • Reveal background: 200ms               │
│ • Complete dismiss: 400ms                │
│ • Spring back if <50%: 300ms             │
│                                     │ │
│ Progress Update:                         │
│ • Bar fill: 800ms                       │
│ • Number count: 600ms                    │
│ • Color transition: 400ms                │
│ • Success animation: 500ms               │
└─────────────────────────────────────────┘
```

---

**Document Version**: 1.0
**Created**: 2025-10-21
**Status**: Section Wireframes Complete
**Next**: New screen flows and navigation patterns
