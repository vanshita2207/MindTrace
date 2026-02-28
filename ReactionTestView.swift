import SwiftUI

// MARK: - Reaction Precision Test (spec: random delay 1.5–4s, tap timestamp → μ, σ, consistency)

struct ReactionTestView: View {
    @EnvironmentObject var app: AppState

    enum Phase { case countdown, ready, active, tooEarly, result, complete }

    @State private var phase: Phase = .countdown
    @State private var round = 0
    let totalRounds = 5
    @State private var taps: [Double] = []
    @State private var tapStart = Date()
    @State private var lastTap: Double = 0
    @State private var circleScale: CGFloat = 0
    @State private var circleOpacity: Double = 0
    @State private var countdownVal = 3
    @State private var flashRed = false
    @State private var rippleScale: CGFloat = 0.5
    @State private var rippleOpacity: Double = 0
    @State private var showRipple = false

    private var avgMs: Int { taps.isEmpty ? 0 : Int(taps.avg()) }
    private var bestMs: Int { taps.isEmpty ? 0 : Int(taps.min()!) }
    private var sdMs: Int { taps.count > 1 ? Int(taps.stdDev()) : 0 }
    private var consistency: String {
        switch sdMs {
        case ..<25: return "Excellent"
        case ..<50: return "Good"
        case ..<80: return "Moderate"
        default: return "Variable"
        }
    }

    var body: some View {
        ZStack {
            Color.mtBg.ignoresSafeArea()
            if flashRed { Color.mtAccentR.opacity(0.09).ignoresSafeArea().allowsHitTesting(false) }
            VStack(spacing: 25) {
                NavBar(title: "REACTION TEST", back: { app.screen = .intro })
                
                Spacer()
                
                
                Text(instructionText)
                    .font(.system(size: 18, weight: .bold, design: .monospaced))
                    .foregroundColor(.white).tracking(1)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                    .padding(.bottom, 12)
                
                HStack(spacing: 6) {
                    ForEach(0..<totalRounds, id: \.self) { i in
                        Circle()
                            .fill(i < round ? Color(hex: "#7B68EE") : Color.mtBorder)
                            .frame(width: 8, height: 8)
                            .animation(.spring(response: 0.28), value: round)
                    }
                }
                .padding(.bottom, 40)
                ZStack {
                    Circle().fill(Color.mtSurface).frame(width: 200, height: 200)
                        .overlay(Circle().stroke(Color.mtBorder, lineWidth: 1))
                    if showRipple {
                        Circle().stroke(Color.mtAccentB.opacity(rippleOpacity), lineWidth: 2)
                            .frame(width: 200, height: 200).scaleEffect(rippleScale)
                    }
                    if phase == .active {
                        Circle()
                            .fill(RadialGradient(colors: [.mtAccentG, .mtAccentB], center: .center, startRadius: 0, endRadius: 90))
                            .frame(width: 180, height: 180)
                            .scaleEffect(circleScale).opacity(circleOpacity)
                            .shadow(color: .mtAccentG.opacity(0.65), radius: 34)
                    }
                    Group {
                        switch phase {
                        case .countdown:
                            Text("\(countdownVal)").font(.system(size: 68, weight: .thin, design: .monospaced)).foregroundColor(.mtAccentB)
                        case .ready:
                            VStack(spacing: 6) {
                                Image(systemName: "hand.tap").font(.system(size: 34)).foregroundColor(.mtMuted)
                                Text("Waiting…").font(.system(size: 16, design: .monospaced)).foregroundColor(.mtMuted)
                            }
                        case .tooEarly:
                            VStack(spacing: 6) {
                                Image(systemName: "xmark.circle").font(.system(size: 34)).foregroundColor(.mtAccentR)
                                Text("Too early").font(.system(size: 16, design: .monospaced)).foregroundColor(.mtAccentR)
                            }
                        case .result:
                            VStack(spacing: 3) {
                                Text("\(Int(lastTap))").font(.system(size: 48, weight: .thin, design: .monospaced)).foregroundColor(.mtAccentG)
                                Text("ms").font(.system(size: 15, design: .monospaced)).foregroundColor(.mtMuted)
                            }
                        default: EmptyView()
                        }
                    }
                }
                .frame(width: 220, height: 220).contentShape(Circle()).onTapGesture { handleTap() }
                
                Spacer()
                Group {
                    if phase == .active {
                        Button(action: { handleTap() }) {
                            Text("TAP!").font(.system(size: 26, weight: .bold, design: .monospaced))
                                .foregroundColor(.mtBg).frame(maxWidth: .infinity).frame(height: 62)
                                .background(Color.mtAccentG).clipShape(RoundedRectangle(cornerRadius: 16))
                                .shadow(color: .mtAccentG.opacity(0.5), radius: 20, y: 8)
                        }
                        .padding(.horizontal, 24).padding(.bottom, 50)
                    } else if phase == .complete {
                        VStack(spacing: 16) {
                            VStack(spacing: 12) {
                                Text("COMPLETE").font(.system(size: 12, weight: .bold, design: .monospaced)).foregroundColor(.mtMuted).tracking(3)
                                HStack(spacing: 20) {
                                    VStack(spacing: 4) {
                                        Text("\(avgMs)").font(.system(size: 32, weight: .thin, design: .monospaced)).foregroundColor(.white)
                                        Text("AVG MS").font(.system(size: 10, weight: .semibold, design: .monospaced)).foregroundColor(.mtMuted).tracking(1)
                                    }
                                    VStack(spacing: 4) {
                                        Text("\(bestMs)").font(.system(size: 32, weight: .thin, design: .monospaced)).foregroundColor(Color(hex: "#7B68EE"))
                                        Text("BEST MS").font(.system(size: 10, weight: .semibold, design: .monospaced)).foregroundColor(.mtMuted).tracking(1)
                                    }
                                }
                            }
                            .padding(.vertical, 20)
                            .frame(maxWidth: .infinity)
                            .background(Color.mtSurface)
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                            .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.mtBorder, lineWidth: 1))
                            .padding(.horizontal, 24)
                            
                            Button(action: {
                                app.pendingReactionTimes = taps
                                withAnimation { app.screen = .memory }
                            }) {
                                HStack(spacing: 8) {
                                    Text("Next: Memory Test")
                                    Image(systemName: "arrow.right")
                                }
                                .font(.system(size: 18, weight: .semibold, design: .monospaced))
                                .foregroundColor(.mtBg).frame(maxWidth: .infinity).frame(height: 54)
                                .background(Color.white)
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14)
                                        .stroke(Color(hex: "#7B68EE").opacity(0.3), lineWidth: 1)
                                )
                            }
                            .padding(.horizontal, 24)
                        }
                        .padding(.bottom, 50)
                    } else { Color.clear.frame(height: 112) }
                }
            }
        }
        .onAppear { startCountdown() }
    }

    private var instructionText: String {
        switch phase {
        case .countdown: return "Get Ready"
        case .ready: return "Wait for the circle"
        case .active: return "TAP NOW"
        case .tooEarly: return "Too Early"
        case .result: return "Round \(round) of \(totalRounds)"
        case .complete: return "Test Complete"
        }
    }

    private func startCountdown() {
        phase = .countdown; countdownVal = 3
        for i in 0..<3 {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(i)) {
                withAnimation(.spring(response: 0.28)) { countdownVal = 3 - i }
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) { startRound() }
    }

    private func startRound() {
        phase = .ready
        let delay = Double.random(in: 1.5...4.0)
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
            guard phase == .ready else { return }
            phase = .active; tapStart = Date()
            withAnimation(.spring(response: 0.22, dampingFraction: 0.5)) { circleScale = 1; circleOpacity = 1 }
        }
    }

    private func handleTap() {
        switch phase {
        case .active:
            let ms = Date().timeIntervalSince(tapStart) * 1000
            lastTap = ms; taps.append(ms); round += 1
            circleScale = 0; circleOpacity = 0
            fireRipple()
            phase = .result
            if round >= totalRounds { DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) { phase = .complete } }
            else { DispatchQueue.main.asyncAfter(deadline: .now() + 0.85) { startRound() } }
        case .ready:
            phase = .tooEarly
            flashRed = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { flashRed = false }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { startRound() }
        default: break
        }
    }

    private func fireRipple() {
        showRipple = true; rippleScale = 0.5; rippleOpacity = 0.8
        withAnimation(.easeOut(duration: 0.75)) { rippleScale = 2.0; rippleOpacity = 0 }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.75) { showRipple = false }
    }
}

struct StatMini: View {
    let label, value: String
    let color: Color
    var body: some View {
        VStack(spacing: 3) {
            Text(value).font(.system(size: 19, weight: .semibold, design: .monospaced)).foregroundColor(color)
            Text(label).font(.system(size: 12, design: .monospaced)).foregroundColor(.mtMuted).tracking(0.5)
        }
    }
}

