import SwiftUI

// MARK: - Calibrations (spec: list of 3 tests + Begin Calibration)

struct CalibrationsView: View {
    @EnvironmentObject var app: AppState
    @State private var appeared = false

    var body: some View {
        ZStack {
            LightThemeBackground()
            AnimatedStarField(count: 10).opacity(0.06).ignoresSafeArea()
            VStack(spacing: 0) {
                HStack {
                    Button(action: { withAnimation { app.screen = .dashboard }}) {
                        Image(systemName: "chevron.left").font(.system(size: 16, weight: .medium)).foregroundColor(.mtMutedLight)
                    }
                    Spacer()
                    Text("Calibrations").font(.system(size: 16, weight: .semibold, design: .monospaced)).foregroundColor(.mtTextLight).tracking(2)
                    Spacer()
                    Color.clear.frame(width: 44, height: 44)
                }
                .padding(.horizontal, 20).padding(.vertical, 14)
                .background(Color.mtBgLight.opacity(0.95))
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 12) {
                        CalibrationRow(title: "Reaction Precision", subtitle: "Measure your cognitive reaction consistency.", status: reactionStatus, icon: "hand.tap.fill", isDarkTheme: false)
                        CalibrationRow(title: "Pattern Retention", subtitle: "Recall and repeat the signal sequence.", status: memoryStatus, icon: "brain.head.profile", isDarkTheme: false)
                        CalibrationRow(title: "Focus Consistency", subtitle: "Hold a point steady, without lifting a finger.", status: focusStatus, icon: "scope", isDarkTheme: false)
                    }
                    .padding(.horizontal, 20).padding(.top, 24)
                    Button(action: { withAnimation { app.screen = .intro }}) {
                        Text("Begin Calibration")
                            .font(.system(size: 15, weight: .semibold, design: .monospaced)).tracking(1)
                            .foregroundColor(.mtBgLight).frame(maxWidth: .infinity).frame(height: 54)
                            .background(LinearGradient(colors: [.mtAccentR, Color(hex: "#4A4A4A")], startPoint: .leading, endPoint: .trailing))
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                    .padding(.horizontal, 20).padding(.top, 28).padding(.bottom, 40)
                }
            }
        }
        .onAppear { withAnimation(.easeOut(duration: 0.4)) { appeared = true } }
    }

    private var reactionStatus: String {
        guard let last = app.sessions.last, last.reactionTimes.count >= 5 else { return "NOT SET" }
        let sd = last.reactionVariability
        return sd < 40 ? "CONSISTENT" : (sd < 80 ? "WITHIN RANGE" : "VARIABLE")
    }
    private var memoryStatus: String {
        guard let last = app.sessions.last else { return "NOT SET" }
        return last.memoryScore >= 0.8 ? "WITHIN RANGE" : (last.memoryScore >= 0.5 ? "VARIABLE" : "LOW")
    }
    private var focusStatus: String {
        guard let last = app.sessions.last else { return "NOT SET" }
        if last.focusMeanDrift != nil { return (last.focusMeanDrift ?? 99) < 15 ? "WITHIN RANGE" : "VARIABLE" }
        return last.focusAccuracy >= 0.8 ? "WITHIN RANGE" : (last.focusAccuracy >= 0.5 ? "VARIABLE" : "LOW")
    }
}

struct CalibrationRow: View {
    let title, subtitle, status: String
    let icon: String
    var isDarkTheme: Bool = true
    
    var body: some View {
        HStack(spacing: 14) {
            Circle().fill((isDarkTheme ? Color.mtAccentB : Color.mtAccentR).opacity(0.25)).frame(width: 44, height: 44)
                .overlay(Image(systemName: icon).font(.system(size: 18)).foregroundColor(isDarkTheme ? .mtAccentB : .mtAccentR))
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.system(size: 15, weight: .semibold, design: .monospaced)).foregroundColor(isDarkTheme ? .mtText : .mtTextLight)
                Text(subtitle).font(.system(size: 11, weight: .light, design: .monospaced)).foregroundColor(isDarkTheme ? .mtMuted : .mtMutedLight)
            }
            Spacer()
            Text(status).font(.system(size: 9, weight: .bold, design: .monospaced)).tracking(1)
                .foregroundColor(status == "NOT SET" ? (isDarkTheme ? .mtMuted : .mtMutedLight) : (status == "CONSISTENT" || status == "WITHIN RANGE" ? (isDarkTheme ? .mtAccentG : .mtAccentR) : (isDarkTheme ? .mtAccentY : .mtMutedLight)))
                .padding(.horizontal, 10).padding(.vertical, 5)
                .background((status == "CONSISTENT" || status == "WITHIN RANGE" ? (isDarkTheme ? Color.mtAccentG : Color.mtAccentR) : (isDarkTheme ? Color.mtAccentY : Color.mtMutedLight)).opacity(0.2))
                .clipShape(Capsule())
        }
        .padding(16).background(isDarkTheme ? Color.mtSurface : Color.mtSurfaceLight).clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(isDarkTheme ? Color.mtBorder : Color.mtBorderLight, lineWidth: 1))
    }
}
