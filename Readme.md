# MindTrace

**Track your cognitive stability**

MindTrace is a SwiftUI-based iOS application designed to help users monitor and track their cognitive performance over time through a series of scientifically-inspired tests. MindTrace is a precision cognitive stability instrument designed to measure reaction consistency, motor stability, and short-term memory accuracy using real-time user interaction data.Unlike traditional brain game apps, MindTrace does not simulate results or use predefined scoring values. Every metric is calculated dynamically from raw user input and processed entirely on-device — ensuring authenticity, privacy, and scientific integrity.The app transforms interaction latency, gesture drift, and pattern recall accuracy into a composite Cognitive Stability Index that evolves with the user over time.



## Features

### Cognitive Tests

- **Reaction Test**: Measures reaction time precision and consistency across 5 rounds
- **Memory Test**: Progressive sequence memory challenge with up to 9 levels
- **Focus Stability Test**: Sustained attention tracking with moving target

### Analytics & Insights

- **Stability Index**: Composite score tracking overall cognitive performance
- **Trend Analysis**: Visual charts showing performance over time
- **Pattern Recognition**: Automatic insights based on sleep, stress, and time of day
- **Baseline Calibration**: Personalized performance benchmarks
- **Cognitive Weather**: Daily performance status indicators

## Technical Stack

- **Framework**: SwiftUI
- **Language**: Swift
- **Platform**: iOS
- **Architecture**: MVVM with centralized AppState
- **Persistence**: UserDefaults for session data
- **UI Components**: Custom reusable components with astro styling

## Project Structure

```
MindTrace/
├── MyApp.swift                 # App entry point
├── AppState.swift              # Central state management
├── Models.swift                # Data models (SessionResult, CognitiveWeather)
├── Extensions.swift            # Color palette and utility extensions
├── Components.swift            # Reusable UI components
│
├── Views/
│   ├── WelcomeView.swift       # Onboarding screen
│   ├── DashboardView.swift     # Main dashboard with stability orb
│   ├── SessionIntroView.swift  # Pre-test context collection
│   ├── ReactionTestView.swift  # Reaction time test
│   ├── MemoryTestView.swift    # Memory sequence test
│   ├── FocusTestView.swift     # Symbol focus test
│   ├── FocusDriftTestView.swift # Sustained attention test
│   ├── AnalyticsView.swift     # Performance analytics
│   ├── CalibrationsView.swift  # Calibration settings
│   └── TodaysClarityView.swift # Daily summary
│
└── Package.swift               # Swift Package Manager configuration
```

## Key Components

### AppState
Central state manager handling:
- Session data persistence
- Baseline calculations
- Stability index computation
- Screen navigation
- Cognitive weather determination


### Test Logic
Each test implements:
- Phase-based state management
- Timer controls with proper cleanup
- Real-time scoring algorithms
- Smooth animations and transitions
- Data collection for analytics

## Analytics Features

### Performance Metrics
- Reaction speed (ms) with variability
- Memory accuracy and level progression
- Focus accuracy and false tap rate
- Stability drift measurements

### Insights Engine
- Sleep quality correlation
- Stress level impact analysis
- Time of day performance patterns
- Trend detection (improving/declining/stable)
- Percentile ranking against personal history

### Visualizations
- Smooth curved line charts
- Progress rings with gradients
- Comparison bars
- Trend indicators

## Getting Started

### Requirements
- iOS 15.0+
- Xcode 13.0+
- Swift 5.5+

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd MindTrace
```

2. Open in Xcode:
```bash
open Package.swift
```

3. Build and run on simulator or device

### First Use

1. Launch the app and tap "Begin" on the welcome screen
2. Complete the calibration tests to establish your baseline
3. Return daily to track your cognitive stability
4. View analytics to discover performance patterns

## Usage

### Daily Check-In Flow
1. **Context**: Optionally log sleep quality and stress level
2. **Reaction Test**: 5 rounds of reaction time measurement
3. **Memory Test**: Progressive sequence recall
4. **Focus Stability Test**: 30-second target tracking
5. **Results**: View your stability index and trends

### Dashboard
- Central stability orb showing current index
- Three metric cards (Reaction, Memory, Focus)
- Cognitive weather status
- Quick access to analytics and settings

### Analytics
- Session history with detailed breakdowns
- Performance charts for each metric
- Context correlations (sleep, stress, time)
- Pattern insights and recommendations
- Percentile comparisons

## Data & Privacy

- All data stored locally on device
- No external servers or cloud sync
- No personal information collected
- Session data includes only test results and optional context tags


## Contributing

This is a personal cognitive tracking tool. If you'd like to contribute:
1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Submit a pull request


---

**MindTrace** - Know your mind, track your clarity.
