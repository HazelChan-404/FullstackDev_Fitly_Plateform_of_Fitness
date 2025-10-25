# Settings Tab - UI Wireframes & Visual Design

## 📱 Main Settings Screen Layout

```
┌─────────────────────────────────────┐
│ ☰  Settings                    ⚙️  │ ← Header
├─────────────────────────────────────┤
│                                     │
│  ┌─────────────────────────────────┐ │
│  │      [👤 Circular Avatar]       │ │ ← User Profile Card
│  │      John Doe                   │ │
│  │      📧 john@example.com       │ │
│  │      💪 Level 5 • 127 Workouts │ │
│  │      📷 Edit Profile           │ │
│  └─────────────────────────────────┘ │
│                                     │
│  ┌─────────────────────────────────┐ │
│  │  👤 User Profile           >    │ │ ← Settings Items (8 categories)
│  ├─────────────────────────────────┤ │
│  │  📏 Measurement Preferences >    │ │
│  ├─────────────────────────────────┤ │
│  │  🔔 Notifications & Reminders > │ │
│  ├─────────────────────────────────┤ │
│  │  🔒 Data & Privacy          >    │ │
│  ├─────────────────────────────────┤ │
│  │  🎨 Appearance & Accessibility > │ │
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
│  │      [👤 Circular Avatar]       │ │ ← Avatar Section
│  │      📷 Upload Photo            │ │
│  │      ✂️ Crop & Resize           │ │
│  │      🌐 Use Gravatar            │ │
│  │      🗑️ Remove Photo            │ │
│  └─────────────────────────────────┘ │
│                                     │
│  ┌─────────────────────────────────┐ │
│  │  Personal Information           │ │
│  ├─────────────────────────────────┤ │
│  │  Name: [John Doe        ] ✅    │ │ ← Form Fields with validation
│  │  Age: [25] years                │ │
│  │  Gender: [Male ▼]               │ │
│  │  Height: [175] cm ↔ [5'9"]      │ │ ← Unit converter
│  │  Weight: [70] kg ↔ [154 lbs]    │ │
│  └─────────────────────────────────┘ │
│                                     │
│  ┌─────────────────────────────────┐ │
│  │  Fitness Goals                  │ │
│  ├─────────────────────────────────┤ │
│  │  🎯 Goal: [Muscle Gain ▼]       │ │
│  │  🏃 Activity: [Moderate ▼]      │ │
│  │  💪 Target: [Gain 5kg]          │ │
│  │  ⏰ Timeline: [3 months ▼]      │ │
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
│  │  📤 Export Data (CSV, JSON)  >   │ │ ← Action Buttons
│  │  📥 Import Data              >   │ │
│  │  ☁️ Cloud Backup (Coming Soon)↔️ │ │ ← Toggle with label
│  │  💾 Local Storage Status     >   │ │
│  │                                 │ │
│  │  Database Size: 127 MB           │ │ ← Storage status
│  │  Last Backup: Never              │ │
│  └─────────────────────────────────┘ │
│                                     │
│  ┌─────────────────────────────────┐ │
│  │  Privacy Controls               │ │
│  ├─────────────────────────────────┤ │
│  │  📊 Analytics Sharing       ↔️   │ │ ← Privacy Toggles
│  │  🐛 Crash Reporting        ↔️   │ │
│  │  📍 Location Tracking      ↔️   │ │
│  │  📱 Social Sharing (Soon)  ↔️   │ │ ← Coming soon label
│  └─────────────────────────────────┘ │
│                                     │
│  ┌─────────────────────────────────┐ │
│  │  Security Settings              │ │
│  ├─────────────────────────────────┤ │
│  │  👤 Biometric Auth (Soon)   ↔️   │ │ ← Coming soon features
│  │  🔢 PIN Code Protection    ↔️   │ │
│  │  ⏰ Auto-lock (Soon)       ↔️   │ │
│  └─────────────────────────────────┘ │
│                                     │
│  ┌─────────────────────────────────┐ │
│  │  Data Request                   │ │
│  ├─────────────────────────────────┤ │
│  │  📋 Download My Data        >   │ │ ← GDPR Compliance
│  │  🗑️ Delete My Data          >   │ │
│  │  📧 Privacy Policy          >   │ │
│  └─────────────────────────────────┘ │
│                                     │
└─────────────────────────────────────┘
```

### 6. Advanced Settings Screen

```
┌─────────────────────────────────────┐
│ ← Advanced Settings                 ⚙️ │
├─────────────────────────────────────┤
│                                     │
│  ┌─────────────────────────────────┐ │
│  │  ⚠️  Reset Options               │ │ ← Warning Section
│  ├─────────────────────────────────┤ │
│  │  🗑️ Reset Workout History   >   │ │ ← Destructive Actions
│  │  🧹 Clear App Cache         >   │ │
│  │  🔄 Restore Defaults        >   │ │
│  │  💥 Factory Reset           >   │ │
│  │                                 │ │
│  │  ⚠️ This action cannot be undone  │ │ ← Warning message
│  └─────────────────────────────────┘ │
│                                     │
│  ┌─────────────────────────────────┐ │
│  │  📊 App Statistics              │ │
│  ├─────────────────────────────────┤ │
│  │  Total Workouts: 127            │ │ ← Usage Stats
│  │  App Version: 2.1.0            │ │
│  │  Database Size: 127 MB          │ │
│  │  Cache Size: 45 MB              │ │
│  │  Install Date: Jan 15, 2025     │ │
│  └─────────────────────────────────┘ │
│                                     │
│  ┌─────────────────────────────────┐ │
│  │  🛠️ Developer Options            │ │
│  ├─────────────────────────────────┤ │
│  │  🐛 Debug Mode              ↔️   │ │ ← Developer Toggles
│  │  📝 Test Notifications      ↔️   │ │
│  │  📊 Performance Monitor    ↔️   │ │
│  │  🧪 Experimental Features  ↔️   │ │
│  └─────────────────────────────────┘ │
│                                     │
│  ┌─────────────────────────────────┐ │
│  │  📋 System Information           │ │
│  ├─────────────────────────────────┤ │
│  │  Device: iPhone 14 Pro           │ │ ← Device Info
│  │  OS: iOS 17.0                   │ │
│  │  Storage: 64 GB (45 GB used)    │ │
│  │  Network: WiFi                  │ │
│  └─────────────────────────────────┘ │
│                                     │
└─────────────────────────────────────┘
```

---

## 🎨 Component Design System

### **Cards & Containers**
```dart
// Setting Card Component (Rounded corners, subtle shadows)
┌─────────────────────────────────┐
│  🎯 Icon  Title          >      │ ← Header with icon
├─────────────────────────────────┤
│  Description text...            │ ← Optional description
│  [Toggle]    [Input Field]     │ ← Interactive elements
└─────────────────────────────────┘ ← Rounded corners, hover state
```

### **iOS-Style Toggle Switches**
```
OFF: ◯─────     ON: ─────●
Gray          Primary Color (with smooth animation)
```

### **Button Hierarchy**
```
Primary:    [ Save Changes ]  (Filled, prominent)
Secondary:  [ Cancel ]        (Outlined, less prominent)
Tertiary:   Learn More >      (Text, minimal weight)
Destructive: [ Delete ]       (Red background, warning)
```

### **Input Fields with Validation**
```
┌─────────────────────────────────┐
│ Label Text                      │ ← Clear label
│ [Input value          ] 📝      │ ← Input with edit icon
│ Helper text (optional)          │ ← Validation/error text
└─────────────────────────────────┘
```

### **Selection Controls**
```
Radio:     ● Option 1    ○ Option 2 ← Circular radio buttons
Checkbox:  ☑️ Option 1   ☐ Option 2 ← Square checkboxes
Segmented: ┌───┬───┬───┐ ← iOS-style segmented control
           │ A │ B │ C │
           └───┴───┴───┘
```

### **Avatar Component**
```
┌─────────────────┐
│                 │ ← Circular avatar (120pt)
│   [👤 Photo]    │ ← Profile photo or initials
│      📷         │ ← Edit overlay icon
└─────────────────┘
```

### **Preview Cards**
```
┌─────────────────────────────────┐
│  📱 Notification Preview         │ ← Sample notification
│  "New PR! Bench Press 80kg 🎉"   │ ← Real-time preview
└─────────────────────────────────┘
```

### **Time Picker Cards**
```
┌─────────────────────────────────┐
│  📅 Mon, Wed, Fri @ 7:00 AM     │ ← Schedule card
│  🕐 Edit Time        🗑️ Delete │ ← Action buttons
└─────────────────────────────────┘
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
- Modal sheets for complex settings (photo crop, color picker)
- Slide-up panels for quick actions (time picker, unit converter)
- Breadcrumb navigation for deep settings hierarchy

### **Feedback**
- Haptic feedback for toggle switches and important actions
- Visual feedback for button presses with smooth animations
- Loading states with skeleton screens for better perceived performance
- Success/error toast notifications for async operations
- Real-time preview cards for theme and notification changes

### **Advanced Interactions**
- **Pull to Refresh**: Sync settings with cloud (when available)
- **Swipe Actions**: Quick access to common settings (toggle, edit, delete)
- **Long Press**: Context menus for advanced options (export, reset)
- **Smart Suggestions**: AI-powered recommendations for optimal settings
- **Live Preview**: Real-time updates for theme, font size, and notification changes

### **Error Handling**
- Inline validation messages with clear error descriptions
- Toast notifications for success/errors with actionable buttons
- Retry mechanisms for failed operations with exponential backoff
- Graceful degradation for network-dependent features
- Clear error states with helpful recovery suggestions

### **Accessibility Interactions**
- Screen reader announcements for setting changes
- Keyboard navigation support with logical tab order
- Voice control integration for hands-free operation
- High contrast mode support for visual accessibility
- Large text mode with dynamic layout adjustments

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
