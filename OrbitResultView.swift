import SwiftUI

// MARK: - Orbit Result ("Today's Orbit Status", score, status, Done → Dashboard)

struct OrbitResultView: View {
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
                Text("Today's Orbit Status")
                    .font(.system(size: 20, weight: .semibold, design: .rounded))
                    .foregroundColor(.white.opacity(0.95))
                    .padding(.top, 40)

                OrbitView(stability: stability, orbitRadius: 88, planetSize: 50)
                    .padding(.vertical, 16)

                VStack(spacing: 8) {
                    Text("\(score)")
                        .font(.system(size: 48, weight: .thin, design: .rounded))
                        .foregroundColor(.white)
                    Text(statusLabel)
                        .font(.system(size: 17, weight: .medium, design: .rounded))
                        .foregroundColor(statusColor)
                }
                .padding(.bottom, 12)

                Spacer(minLength: 20)

                Button(action: { withAnimation(.easeInOut(duration: 0.35)) { app.screen = .orbitDashboard } }) {
                    Text("Done")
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
        .onAppear {
            if let si = app.stabilityIndex {
                score = Int(si)
                if si >= 75 { stability = .stable }
                else if si >= 50 { stability = .slightDrift }
                else { stability = .criticalDrift }
            }
        }
    }

    private var statusLabel: String {
        switch stability {
        case .stable: return "Stable"
        case .slightDrift: return "Slight Drift"
        case .criticalDrift: return "Critical Drift"
        }
    }

    private var statusColor: Color {
        switch stability {
        case .stable: return .blue
        case .slightDrift: return .orange
        case .criticalDrift: return .red
        }
    }
}
