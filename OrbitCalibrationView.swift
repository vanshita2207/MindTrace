import SwiftUI

// MARK: - Orbit Calibration (OrbitView + "Calibrating Neural Orbit..."; simulates stability change, then → ResultView)

struct OrbitCalibrationView: View {
    @EnvironmentObject var app: AppState
    @State private var phase: StabilityState = .stable
    @State private var progress: Double = 0

    private var orbitBackground: LinearGradient {
        LinearGradient(
            colors: [
                Color.black,
                Color(red: 0.07, green: 0.07, blue: 0.09)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    var body: some View {
        ZStack {
            orbitBackground.ignoresSafeArea()

            VStack(spacing: 32) {
                Text("Calibrating Neural Orbit...")
                    .font(.system(size: 18, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.9))
                    .padding(.top, 40)

                OrbitView(stability: phase, orbitRadius: 90, planetSize: 52)
                    .padding(.vertical, 16)

                ProgressView(value: progress)
                    .tint(.blue)
                    .scaleEffect(y: 2)
                    .padding(.horizontal, 48)

                Spacer(minLength: 20)
            }
        }
        .onAppear {
            runCalibrationSequence()
        }
    }

    private func runCalibrationSequence() {
        let steps: [(StabilityState, Double)] = [
            (.stable, 0.2),
            (.slightDrift, 0.5),
            (.criticalDrift, 0.7),
            (.slightDrift, 0.85),
            (.stable, 1.0)
        ]
        let totalDuration: TimeInterval = 3.0
        let stepDuration = totalDuration / Double(steps.count)

        for (i, (state, targetProgress)) in steps.enumerated() {
            let delay = stepDuration * Double(i)
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                withAnimation(.easeInOut(duration: stepDuration * 0.8)) {
                    phase = state
                    progress = targetProgress
                }
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + totalDuration) {
            withAnimation(.easeInOut(duration: 0.35)) { app.screen = .orbitResult }
        }
    }
}
