# Settings Tab - UI Wireframes & Visual Design

## 📱 Main Settings Screen Layout

```
┌─────────────────────────────────────┐
│ ☰  Settings                    ⚙️  │ ← Header
├─────────────────────────────────────┤
│                                     │
│  ┌─────────────────────────────────┐ │
│  │  👤 John Doe                   │ │ ← User Profile Card
│  │  📧 john@example.com           │ │
│  │  💪 Level 5 • 127 Workouts    │ │
│  └─────────────────────────────────┘ │
│                                     │
│  ┌─────────────────────────────────┐ │
│  │  👤 User Profile           >    │ │ ← Settings Items
│  ├─────────────────────────────────┤ │
│  │  📏 Measurement Preferences >    │ │
│  ├─────────────────────────────────┤ │
│  │  🔔 Notifications           >    │ │
│  ├─────────────────────────────────┤ │
│  │  🔒 Data & Privacy          >    │ │
│  ├─────────────────────────────────┤ │
│  │  🎨 Appearance              >    │ │
│  ├─────────────────────────────────┤ │
│  │  📚 Programs & Challenges   >    │ │
│  ├─────────────────────────────────┤ │
│  │  🔗 Integrations            >    │ │
│  ├─────────────────────────────────┤ │
│  │  ⚙️ Advanced Settings       >    │ │
│  ├─────────────────────────────────┤ │
│  │  ❓ About & Support         >    │ │
│  └─────────────────────────────────┘ │
│                                     │
└─────────────────────────────────────┘
```

---

## 🎨 Individual Setting Screens

### 1. User Profile Screen

```
┌─────────────────────────────────────┐
│ ← User Profile                     ✏️ │
├─────────────────────────────────────┤
│                                     │
│  ┌─────────────────────────────────┐ │
│  │         [ Profile Photo ]        │ │ ← Avatar Section
│  │        📷 Change Photo          │ │
│  └─────────────────────────────────┘ │
│                                     │
│  ┌─────────────────────────────────┐ │
│  │  Personal Information           │ │
│  ├─────────────────────────────────┤ │
│  │  Name: [John Doe        ]       │ │ ← Form Fields
│  │  Age: [25] years                │ │
│  │  Gender: [Male ▼]               │ │
│  │  Height: [175] cm               │ │
│  │  Weight: [70] kg                │ │
│  └─────────────────────────────────┘ │
│                                     │
│  ┌─────────────────────────────────┐ │
│  │  Fitness Goals                  │ │
│  ├─────────────────────────────────┤ │
│  │  🎯 Goal: [Muscle Gain ▼]       │ │
│  │  🏃 Activity: [Moderate ▼]      │ │
│  └─────────────────────────────────┘ │
│                                     │
└─────────────────────────────────────┘
```

### 2. Measurement Preferences Screen

```
┌─────────────────────────────────────┐
│ ← Measurement Preferences         📏 │
├─────────────────────────────────────┤
│                                     │
│  ┌─────────────────────────────────┐ │
│  │  Units System                   │ │
│  ├─────────────────────────────────┤ │
│  │  Weight:  ○ kg  ● lbs  ○ stones│ │ ← Radio Buttons
│  │  Distance: ○ km   ● miles       │ │
│  │  Height:  ● cm   ○ ft-in        │ │
│  │  Temperature: ● °C  ○ °F        │ │
│  └─────────────────────────────────┘ │
│                                     │
│  ┌─────────────────────────────────┐ │
│  │  Display Preferences            │ │
│  ├─────────────────────────────────┤ │
│  │  Time Format: ● 12h  ○ 24h      │ │
│  │  Date Format: ● MM/DD/YYYY     │ │
│  │  Number Format: [1,234.56]      │ │
│  │  Decimal Places: [2]            │ │
│  └─────────────────────────────────┘ │
│                                     │
│  ┌─────────────────────────────────┐ │
│  │  Preview                        │ │
│  ├─────────────────────────────────┤ │
│  │  Weight: 154.3 lbs              │ │ ← Live Preview
│  │  Date: 10/22/2025               │ │
│  │  Time: 2:30 PM                  │ │
│  └─────────────────────────────────┘ │
│                                     │
└─────────────────────────────────────┘
```

### 3. Notifications Screen

```
┌─────────────────────────────────────┐
│ ← Notifications                    🔔 │
├─────────────────────────────────────┤
│                                     │
│  ┌─────────────────────────────────┐ │
│  │  Workout Reminders              │ │
│  ├─────────────────────────────────┤ │
│  │  📅 Mon, Wed, Fri @ 7:00 AM     │ │ ← Schedule Cards
│  │  📅 Tue, Thu @ 6:00 PM          │ │
│  │  ➕ Add Reminder                 │ │
│  │                                 │ │
│  │  Smart Suggestions:        ↔️   │ │
│  │  "Best time: 7:30 AM"           │ │
│  └─────────────────────────────────┘ │
│                                     │
│  ┌─────────────────────────────────┐ │
│  │  Achievement Notifications      │ │
│  ├─────────────────────────────────┤ │
│  │  🏆 Personal Records        ↔️   │ │ ← Toggle with Preview
│  │  🔥 Streak Milestones       ↔️   │ │
│  │  🎯 Goal Completion         ↔️   │ │
│  │                                 │ │
│  │  📱 Preview:                    │ │
│  │  "New PR! Bench Press 80kg 🎉"  │ │
│  └─────────────────────────────────┘ │
│                                     │
│  ┌─────────────────────────────────┐ │
│  │  Motivational Messages          │ │
│  ├─────────────────────────────────┤ │
│  │  Daily Quotes              ↔️   │ │
│  │  Progress Updates           ↔️   │ │
│  │  Challenge Invitations      ↔️   │ │
│  │                                 │ │
│  │  📱 Preview:                    │ │
│  │  "Great workout today! 💪"       │ │
│  └─────────────────────────────────┘ │
│                                     │
└─────────────────────────────────────┘
```

### 4. Appearance & Accessibility Screen

```
┌─────────────────────────────────────┐
│ ← Appearance & Accessibility       🎨 │
├─────────────────────────────────────┤
│                                     │
│  ┌─────────────────────────────────┐ │
│  │  Theme Customization            │ │
│  ├─────────────────────────────────┤ │
│  │  ● Light  ○ Dark  ○ Auto       │ │ ← Theme Selector
│  │                                 │ │
│  │  Accent Color:                  │ │
│  │  🔴 🔵 🟢 🟣 🟠 ⚫️              │ │ ← Color Picker
│  │                                 │ │
│  │  Font Size: [A ● A A]          │ │ ← Size Slider
│  │  High Contrast:            ↔️   │ │
│  └─────────────────────────────────┘ │
│                                     │
│  ┌─────────────────────────────────┐ │
│  │  Live Preview                   │ │
│  │  ┌─────────────────────────────┐ │ │ ← Preview Card
│  │  │ Sample Workout Card         │ │ │
│  │  │ 💪 Bench Press              │ │ │
│  │  │ 3 sets × 12 reps            │ │ │
│  │  │ ⏱️ 45 kg                    │ │ │
│  │  └─────────────────────────────┘ │ │
│  └─────────────────────────────────┘ │
│                                     │
│  ┌─────────────────────────────────┐ │
│  │  Accessibility                  │ │
│  ├─────────────────────────────────┤ │
│  │  ♿ Screen Reader           ↔️   │ │ ← Accessibility Options
│  │  🎤 Voice Control           ↔️   │ │
│  │  📳 Haptic Feedback         ↔️   │ │
│  │  🎨 Color Blind Friendly   ↔️   │ │
│  │  📝 Large Text Mode        ↔️   │ │
│  │  🔊 Audio Descriptions     ↔️   │ │
│  └─────────────────────────────────┘ │
│                                     │
│  ┌─────────────────────────────────┐ │
│  │  Display Preferences            │ │
│  ├─────────────────────────────────┤ │
│  │  Card Layout: [Compact ▼]       │ │
│  │  Chart Style: [Line ▼]          │ │
│  │  Animation Speed: [Normal ▼]    │ │
│  │  Show Tips:                ↔️   │ │
│  └─────────────────────────────────┘ │
│                                     │
└─────────────────────────────────────┘
```

### 5. Data & Privacy Screen

```
┌─────────────────────────────────────┐
│ ← Data & Privacy                   🔒 │
├─────────────────────────────────────┤
│                                     │
│  ┌─────────────────────────────────┐ │
│  │  Data Management                │ │
│  ├─────────────────────────────────┤ │
│  │  📤 Export Data              >   │ │ ← Action Buttons
│  │  📥 Import Data              >   │ │
│  │  ☁️ Cloud Backup            ↔️   │ │ ← Toggle Switch
│  │  💾 Offline Storage         ↔️   │ │
│  │                                 │ │
│  │  Last Backup: 2 hours ago       │ │
│  │  Storage Used: 127 MB / 1 GB    │ │
│  └─────────────────────────────────┘ │
│                                     │
│  ┌─────────────────────────────────┐ │
│  │  Privacy Controls               │ │
│  ├─────────────────────────────────┤ │
│  │  📊 Analytics Sharing       ↔️   │ │ ← Privacy Toggles
│  │  🐛 Crash Reporting        ↔️   │ │
│  │  📍 Location Tracking      ↔️   │ │
│  │  📱 Social Sharing         ↔️   │ │
│  │  🎯 Personalized Ads       ↔️   │ │
│  └─────────────────────────────────┘ │
│                                     │
│  ┌─────────────────────────────────┐ │
│  │  Security Settings              │ │
│  ├─────────────────────────────────┤ │
│  │  👤 Biometric Auth          ↔️   │ │ ← Security Options
│  │  🔢 PIN Code Protection    ↔️   │ │
│  │  ⏰ Auto-lock: [5 min ▼]       │ │
│  │  🕐 Session Timeout: [1h ▼]     │ │
│  └─────────────────────────────────┘ │
│                                     │
│  ┌─────────────────────────────────┐ │
│  │  Data Request                   │ │
│  ├─────────────────────────────────┤ │
│  │  📋 Download My Data        >   │ │ ← GDPR Compliance
│  │  🗑️ Delete My Data          >   │ │
│  │  📧 Privacy Policy          >   │ │
│  │  📄 Terms of Service        >   │ │
│  └─────────────────────────────────┘ │
│                                     │
└─────────────────────────────────────┘
```

---

## 🎨 Component Design System

### **Cards & Containers**
```dart
// Setting Card Component
┌─────────────────────────────────┐
│  🎯 Icon  Title          >      │
├─────────────────────────────────┤
│  Description text...            │
│  [Toggle]    [Input Field]     │
└─────────────────────────────────┘
```

### **Toggle Switches**
```
OFF: ◯─────     ON: ─────●
Gray          Primary Color
```

### **Buttons**
```
Primary:    [ Save Changes ]  (Filled)
Secondary:  [ Cancel ]        (Outlined)
Tertiary:   Learn More >      (Text)
```

### **Input Fields**
```
┌─────────────────────────────────┐
│ Label Text                      │
│ [Input value          ] 📝      │
│ Helper text (optional)          │
└─────────────────────────────────┘
```

### **Selection Controls**
```
Radio:     ● Option 1    ○ Option 2
Checkbox:  ☑️ Option 1   ☐ Option 2
Segmented: ┌───┬───┬───┐
           │ A │ B │ C │
           └───┴───┴───┘
```

---

## 📱 Mobile-Specific Considerations

### **Touch Targets**
- Minimum 44pt × 44pt for all interactive elements
- Adequate spacing between touch targets
- Thumb-friendly positioning for common actions

### **Keyboard Navigation**
- Logical tab order
- Visible focus indicators
- Accessible labels for screen readers

### **Responsive Design**
- Adaptive layouts for different screen sizes
- Landscape mode optimization
- Dynamic type scaling support

### **Platform-Specific Elements**
- iOS: Navigation bar with large titles
- Android: Material Design app bar
- Cross-platform consistency where possible

---

## 🎯 Interaction Patterns

### **Navigation**
- Push transitions for drill-down navigation
- Modal sheets for complex settings
- Slide-up panels for quick actions

### **Feedback**
- Haptic feedback for toggle switches
- Visual feedback for button presses
- Loading states for async operations

### **Error Handling**
- Inline validation messages
- Toast notifications for success/errors
- Retry mechanisms for failed operations

---

## 📊 Visual Hierarchy

### **Typography Scale**
```
H1: Settings Screen Title
H2: Section Headers
H3: Setting Labels
Body: Descriptions & Values
Caption: Helper Text
```

### **Color System**
```
Primary:    Brand Blue
Secondary:  Accent Green
Surface:    Card Background
Error:      Alert Red
Warning:    Warning Orange
Success:    Success Green
```

### **Spacing System**
```
XS: 4pt   (Icon spacing)
S:  8pt   (Element padding)
M:  16pt  (Card margins)
L:  24pt  (Section spacing)
XL: 32pt  (Screen margins)
```

These wireframes provide a comprehensive visual foundation for implementing the settings tab with a focus on usability, accessibility, and visual consistency.
