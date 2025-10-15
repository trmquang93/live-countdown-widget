# Live Activity Countdown Widget

This project demonstrates how to implement a Live Activity widget with countdown functionality using ActivityKit and WidgetKit in SwiftUI, with support for background execution to keep the countdown running even when the app is not in the foreground.

## Features

- **Live Activity Countdown**: Shows a countdown timer in the Dynamic Island and Lock Screen
- **Smart Background Execution**: Continues countdown when device is locked using time calculation (not background timer)
- **Accurate Time Tracking**: Mathematical time calculation ensures countdown accuracy regardless of screen state
- **Local Notifications**: Alert when countdown completes, even when device is locked
- **Dynamic Appearances**: Supports compact, minimal, and expanded Dynamic Island presentations
- **Interactive Controls**: Pause/resume countdown functionality
- **Multiple Durations**: Choose from preset countdown durations (1 min to 1 hour)
- **Real-time Updates**: Live countdown updates every second when app is active
- **Status Indicators**: Visual feedback for paused state and low time warnings
- **Battery Efficient**: No background timer drain when device is locked

## Setup Instructions

### 1. Add Widget Extension Target in Xcode

Since I cannot directly modify Xcode project settings via command line, you need to manually add the Widget Extension:

1. Open `LiveExample.xcodeproj` in Xcode
2. Go to **File** → **New** → **Target**
3. Choose **Widget Extension** and click Next
4. Product Name: `CountdownWidget`
5. Make sure to check **"Include Live Activity"** 
6. Click Finish and **Activate** the scheme when prompted

### 2. Configure Widget Extension

1. Select the `CountdownWidget` target in Xcode
2. Go to **Info** tab
3. Make sure `NSSupportsLiveActivities` is set to `YES` (should be there by default when you checked "Include Live Activity")

### 3. Configure Main App

1. Select the `LiveExample` target in Xcode
2. Go to **Info** tab
3. Add these entries:
   - Key: `NSSupportsLiveActivities`
   - Type: `Boolean`
   - Value: `YES`
   
4. Enable Background Modes:
   - Go to **Signing & Capabilities** tab
   - Click **+ Capability**
   - Add **Background Modes**
   - Check these boxes:
     - ✅ Background app refresh
     - ✅ Background processing

### 4. Add Files to Widget Extension

Copy these files to your `CountdownWidget` target:
- `CountdownWidget.swift`
- `CountdownWidgetBundle.swift`
- `Info.plist` (overwrite the generated one)

### 5. Link Files to Main App

Copy these files to your `LiveExample` target:
- `CountdownActivityAttributes.swift`
- `CountdownManager.swift`
- `ContentView.swift` (replaces the existing one)
- `Info.plist` (for background task permissions)

## Usage

1. Run the app on an iPhone with Dynamic Island support (iPhone 14 Pro/Pro Max or newer)
2. Grant Live Activity permissions when prompted
3. Enter an event name and select a duration
4. Tap "Start Countdown" to begin the Live Activity
5. The countdown will appear in:
   - **Dynamic Island** (compact/minimal/expanded presentations)
   - **Lock Screen** (widget presentation)
   - **StandBy** (when iPhone is in StandBy mode)
6. Use pause/resume/stop controls within the app

## File Structure

```
LiveExample/
├── LiveExampleApp.swift           # Main app entry point
├── ContentView.swift              # Main UI with countdown controls
├── CountdownActivityAttributes.swift # Activity attributes definition
└── CountdownManager.swift         # Live Activity management

CountdownWidget/
├── CountdownWidget.swift          # Widget implementation with Live Activity
├── CountdownWidgetBundle.swift    # Widget bundle configuration
└── Info.plist                     # Widget extension configuration
```

## Key Components Explained

### CountdownActivityAttributes
Defines the static and dynamic data for the Live Activity:
- **Static data**: Event name, total time, start time
- **Dynamic data**: Time remaining, pause state

### CountdownManager
Manages the Live Activity lifecycle:
- Start, update, and stop activities
- Handle timer logic and state management
- Background task scheduling and execution
- Format time display
- Pause/resume functionality with memory across background cycles

### CountdownWidget
Implements the Live Activity presentations:
- Lock Screen view
- Dynamic Island (compact, minimal, expanded)
- Real-time countdown display with progress indicators

## Testing

To test the Live Activity and background execution:

1. Build and run the app on a physical device (Live Activities don't work in simulator)
2. Start a countdown and minimize the app
3. Check the Dynamic Island and Lock Screen for the Live Activity
4. Test background execution by leaving the app running in background for several minutes
5. Return to the app to verify countdown has continued accurately
6. Test pause/resume functionality
7. Let the countdown complete to see automatic dismissal

**Background Testing Notes:**
- Countdown uses mathematical time calculation instead of continuous background execution
- **Lock screen**: Countdown continues accurately when device is locked
- **Background**: Time is calculated correctly when app becomes active
- **Notifications**: Local notifications alert when countdown completes (even when locked)
- **Battery efficient**: No background timer drain when device is locked

**How It Works:**
- Foreground: Timer updates Live Activity every second
- Background/Locked: Time is calculated mathematically based on start time
- App becomes active: Live Activity updates immediately with corrected time
- Completion: Local notification fires regardless of app state

## Requirements

- iOS 16.1+
- iPhone 14 Pro/Pro Max or newer for Dynamic Island support
- Xcode 14.0+
- Physical device (Live Activities don't work in iOS Simulator)

## Notes

- Live Activities can run for up to 8 hours, then remain on Lock Screen for 4 more hours
- The countdown updates every second via ActivityKit
- Visual warnings appear when less than 1 minute remains
- The widget respects system Dark Mode appearance
