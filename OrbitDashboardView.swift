import SwiftUI

// MARK: - Orbit Dashboard (astronaut-inspired; OrbitView + score + Begin Calibration)

struct OrbitDashboardView: View {
    @EnvironmentObject var app: AppState
    @State private var stability: StabilityState = .stable
    @State private var score: Int = 82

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

            VStack(spacing: 28) {
                HStack {
                    Button(action: { withAnimation(.easeInOut(duration: 0.35)) { app.screen = .dashboard }}) {
                        Label("Dashboard", systemImage: "chevron.left")
                            .font(.system(size: 15, weight: .medium, design: .rounded))
                            .foregroundColor(.white.opacity(0.9))
                    }
                    Spacer()
                }
                .padding(.horizontal, 24)
                .padding(.top, 12)

                Text("MindTrace")
                    .font(.system(size: 28, weight: .semibold, design: .rounded))
                    .foregroundColor(.white)
                    .tracking(2)

                OrbitView(stability: stability, orbitRadius: 90, planetSize: 52)
                    .padding(.vertical, 8)

                VStack(spacing: 6) {
                    Text("\(score)")
                        .font(.system(size: 44, weight: .thin, design: .rounded))
                        .foregroundColor(.white)
                    Text(stabilityLabel)
                        .font(.system(size: 16, weight: .medium, design: .rounded))
                        .foregroundColor(stabilityColor)
                }
                .padding(.bottom, 8)

                Spacer(minLength: 20)

                Button(action: { withAnimation(.easeInOut(duration: 0.35)) { app.screen = .orbitCalibration } }) {
                    Text("Begin Calibration")
                        .font(.system(size: 17, weight: .semibold, design: .rounded))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 54)
                        .background(Color.blue.opacity(0.8))
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 44)
            }
        }
        .onAppear { updateStabilityFromApp() }
    }

    private var stabilityLabel: String {
        switch stability {
        case .stable: return "Stable"
        case .slightDrift: return "Slight Drift"
        case .criticalDrift: return "Critical Drift"
        }
    }

    private var stabilityColor: Color {
        switch stability {
        case .stable: return .blue
        case .slightDrift: return .orange
        case .criticalDrift: return .red
        }
    }

    private func updateStabilityFromApp() {
        guard let si = app.stabilityIndex else { stability = .stable; score = 82; return }
        score = Int(si)
        if si >= 75 { stability = .stable }
        else if si >= 50 { stability = .slightDrift }
        else { stability = .criticalDrift }
    }
}
