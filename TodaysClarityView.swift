import SwiftUI

// MARK: - Today's Clarity (spec: today summary with Reaction ms, Focus %)

struct TodaysClarityView: View {
    @EnvironmentObject var app: AppState
    private var latest: SessionResult? { app.sessions.last }

    var body: some View {
        ZStack {
            LightThemeBackground()
            // Subtle stars in background
            AnimatedStarField(count: 12).opacity(0.08).ignoresSafeArea()
            VStack(spacing: 0) {
                HStack {
                    Button(action: { withAnimation { app.screen = .dashboard }}) {
                        Image(systemName: "chevron.left").font(.system(size: 16, weight: .medium)).foregroundColor(.mtMutedLight)
                    }
                    Spacer()
                    Text("Today's Clarity").font(.system(size: 16, weight: .semibold, design: .monospaced)).foregroundColor(.mtTextLight).tracking(2)
                    Spacer()
                    Color.clear.frame(width: 44, height: 44)
                }
                .padding(.horizontal, 20).padding(.vertical, 14)
                .background(Color.mtBgLight.opacity(0.95))
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        if let s = latest, let si = app.stabilityIndex {
                            ZStack {
                                Circle().stroke(Color.mtBorderLight, lineWidth: 10).frame(width: 140, height: 140)
                                Circle().trim(from: 0, to: CGFloat(si / 100))
                                    .stroke(LinearGradient(colors: [.mtAccentR, .mtAccentG], startPoint: .leading, endPoint: .trailing), style: StrokeStyle(lineWidth: 10, lineCap: .round))
                                    .frame(width: 140, height: 140).rotationEffect(.degrees(-90))
                                VStack(spacing: 4) {
                                    Text("\(Int(si))").font(.system(size: 36, weight: .thin, design: .monospaced)).foregroundColor(.mtTextLight)
                                    Text("Stable").font(.system(size: 10, weight: .medium, design: .monospaced)).foregroundColor(.mtTextLight)
                                    Text(app.stabilityTrend).font(.system(size: 9, weight: .semibold, design: .monospaced)).foregroundColor(.mtMutedLight)
                                }
                            }
                            .padding(.top, 20)
                            VStack(spacing: 12) {
                                TodayMetricRow(label: "Reaction Precision", value: "\(Int(s.reactionAvg)) ms", status: s.reactionVariability < 50 ? "Consistent" : "Variable", progress: app.reactionStabilityScore ?? 0, isDarkTheme: false)
                                TodayMetricRow(label: "Focus Consistency", value: s.focusMeanDrift != nil ? "\(String(format: "%.1f", s.focusMeanDrift ?? 0)) pt drift" : "\(Int(s.focusAccuracy * 100))%", status: (s.focusMeanDrift ?? 99) < 15 ? "Within Range" : "High drift", progress: app.focusStabilityScore ?? 0, isDarkTheme: false)
                            }
                            .padding(.horizontal, 20)
                        } else if app.sessions.isEmpty {
                            Text("Complete a session to see today's clarity.")
                                .font(.system(size: 14, weight: .light, design: .monospaced))
                                .foregroundColor(.mtMutedLight).multilineTextAlignment(.center).padding(40)
                        } else if let s = latest {
                            Text("\(Int(s.clarityScore))").font(.system(size: 32, weight: .thin, design: .monospaced)).foregroundColor(.mtTextLight)
                            Text("clarity").font(.system(size: 10, design: .monospaced)).foregroundColor(.mtMutedLight)
                            TodayMetricRow(label: "Reaction Precision", value: "\(Int(s.reactionAvg)) ms", status: "—", progress: app.reactionStabilityScore ?? 0)
                            TodayMetricRow(label: "Focus Consistency", value: "\(Int(s.focusAccuracy * 100))%", status: "—", progress: app.focusStabilityScore ?? 0)
                        }
                    }
                    .padding(.bottom, 40)
                }
            }
        }
    }
}

struct TodayMetricRow: View {
    let label, value, status: String
    let progress: Double
    var isDarkTheme: Bool = true
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(label).font(.system(size: 12, weight: .medium, design: .monospaced)).foregroundColor(isDarkTheme ? .mtText : .mtTextLight)
                Text(value).font(.system(size: 18, weight: .thin, design: .monospaced)).foregroundColor(isDarkTheme ? .mtAccentB : .mtAccentR)
            }
            Spacer()
            Text(status).font(.system(size: 10, weight: .semibold, design: .monospaced)).foregroundColor(isDarkTheme ? .mtMuted : .mtMutedLight)
            GeometryReader { g in
                Capsule().fill(isDarkTheme ? Color.mtBorder : Color.mtBorderLight).frame(height: 4)
                Capsule().fill(isDarkTheme ? Color.mtAccentG : Color.mtAccentR).frame(width: g.size.width * CGFloat(max(0, min(1, progress / 100))), height: 4)
            }
            .frame(width: 60, height: 4)
        }
        .padding(14).background(isDarkTheme ? Color.mtSurface : Color.mtSurfaceLight).clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
