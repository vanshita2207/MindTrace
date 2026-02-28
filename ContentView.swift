import SwiftUI

// MARK: - Root router (per spec: UI in separate files; this file only switches screens)

struct ContentView: View {
    @StateObject private var app = AppState()

    var body: some View {
        ZStack {
            Color.mtBg.ignoresSafeArea()
            Group {
                switch app.screen {
                case .cinematic:     CinematicIntroView()
                case .dashboard:     DashboardView()
                case .calibrations:  CalibrationsView()
                case .todaysClarity: TodaysClarityView()
                case .intro:         SessionIntroView()
                case .reaction:      ReactionTestView()
                case .memory:        MemoryTestView()
                case .focus:         FocusTestView()
                case .focusDrift:    FocusDriftTestView()
                case .analytics:     AnalyticsView()
                case .orbitDashboard:   OrbitDashboardView()
                case .orbitCalibration: OrbitCalibrationView()
                case .orbitResult:      OrbitResultView()
                }
            }
            .transition(.opacity)
            .animation(.easeInOut(duration: 0.45), value: app.screen)
        }
        .environmentObject(app)
        .onAppear { app.load() }
    }
}   
