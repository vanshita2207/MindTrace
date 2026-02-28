import SwiftUI

// MARK: - Dashboard (Stability Index, 3 metric rows, timeline, CTAs)

struct DashboardView: View {
    @EnvironmentObject var app: AppState
    @State private var appeared = false
    @State private var ringPulse = false
    @State private var orbitAngle: Double = 0
    @State private var moonPhase: Double = 0
    @State private var starsOpacity: Double = 0

    private var weather: CognitiveWeather { app.todayWeather }
    private var latest: SessionResult? { app.sessions.last }
    private var base: (reaction: Double, memory: Double, focus: Double, clarity: Double)? { app.baseline }

    var body: some View {
        ZStack {
            // Deep space background
            Color.mtBg.ignoresSafeArea()
            
            // Animated star field with fade in
            ParticleField(count: 120).ignoresSafeArea().opacity(starsOpacity)
            
            // Floating moon in background
            FloatingMoon(phase: moonPhase)
                .position(x: UIScreen.main.bounds.width * 0.85, y: 120)
                .opacity(appeared ? 0.15 : 0)
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    // Header
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("MindTrace")
                                .font(.system(size: 28, weight: .bold, design: .monospaced))
                                .foregroundColor(.white)
                                .tracking(6)
                            
                            Text(greetingText)
                                .font(.system(size: 12, weight: .light, design: .monospaced))
                                .foregroundColor(.mtMuted)
                                .tracking(2)
                        }
                        Spacer()
                        
                        // Icon button
                        Button(action: { withAnimation { app.screen = .analytics }}) {
                            ZStack {
                                Circle()
                                    .fill(Color.mtSurface)
                                    .frame(width: 40, height: 40)
                                Image(systemName: "chart.xyaxis.line")
                                    .font(.system(size: 16))
                                    .foregroundColor(.white)
                            }
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 20)
                    .padding(.bottom, 32)
                    .opacity(appeared ? 1 : 0)
                    
                    // Main stability orb with cosmic ring
                    ZStack {
                        // Outer glow ring
                        Circle()
                            .stroke(
                                LinearGradient(
                                    colors: [Color.white.opacity(0.1), Color.clear],
                                    startPoint: .top,
                                    endPoint: .bottom
                                ),
                                lineWidth: 1
                            )
                            .frame(width: 220, height: 220)
                        
                        // Progress ring
                        Circle()
                            .stroke(Color.mtBorder, lineWidth: 8)
                            .frame(width: 180, height: 180)
                        
                        Circle()
                            .trim(from: 0, to: stabilityArc)
                            .stroke(
                                LinearGradient(
                                    colors: [Color.white, Color(hex: "#7B68EE").opacity(0.8), Color.white],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                style: StrokeStyle(lineWidth: 8, lineCap: .round)
                            )
                            .frame(width: 180, height: 180)
                            .rotationEffect(.degrees(-90))
                            .animation(.easeInOut(duration: 2.0), value: stabilityArc)
                        
                        // Inner circle with subtle gradient
                        Circle()
                            .fill(
                                RadialGradient(
                                    colors: [Color.mtSurface, Color.mtBg],
                                    center: .center,
                                    startRadius: 0,
                                    endRadius: 80
                                )
                            )
                            .frame(width: 160, height: 160)
                        
                        // Center content
                        VStack(spacing: 8) {
                            if let si = app.stabilityIndex {
                                Text("\(Int(si))")
                                    .font(.system(size: 56, weight: .ultraLight, design: .rounded))
                                    .foregroundColor(.white)
                                
                                Text("STABILITY")
                                    .font(.system(size: 10, weight: .medium, design: .monospaced))
                                    .foregroundColor(.mtMuted)
                                    .tracking(3)
                                
                                // Trend indicator
                                HStack(spacing: 4) {
                                    Image(systemName: app.stabilityTrend == "Improving" ? "arrow.up" : (app.stabilityTrend == "Declining" ? "arrow.down" : "minus"))
                                        .font(.system(size: 8))
                                    Text(app.stabilityTrend.uppercased())
                                        .font(.system(size: 8, weight: .semibold, design: .monospaced))
                                        .tracking(1)
                                }
                                .foregroundColor(
                                    app.stabilityTrend == "Improving" ? Color(hex: "#7B68EE") :
                                    (app.stabilityTrend == "Declining" ? .mtAccentR : .mtMuted)
                                )
                            } else if let s = latest {
                                Text("\(Int(s.clarityScore))")
                                    .font(.system(size: 56, weight: .ultraLight, design: .rounded))
                                    .foregroundColor(.white)
                                Text("CLARITY")
                                    .font(.system(size: 10, weight: .medium, design: .monospaced))
                                    .foregroundColor(.mtMuted)
                                    .tracking(3)
                            } else {
                                Text("—")
                                    .font(.system(size: 56, weight: .ultraLight, design: .rounded))
                                    .foregroundColor(.mtMuted)
                                Text("NO DATA")
                                    .font(.system(size: 10, weight: .medium, design: .monospaced))
                                    .foregroundColor(.mtMuted)
                                    .tracking(3)
                            }
                        }
                    }
                    .padding(.vertical, 40)
                    .scaleEffect(appeared ? 1 : 0.9)
                    .opacity(appeared ? 1 : 0)
                    .animation(.spring(response: 1.0, dampingFraction: 0.8).delay(0.2), value: appeared)
                    
                    // Metric cards
                    if let s = latest, let b = base {
                        VStack(spacing: 12) {
                            AstroMetricCard(
                                label: "REACTION",
                                value: "\(Int(s.reactionAvg))",
                                unit: "ms",
                                delta: pct(s.reactionAvg, b.reaction),
                                good: s.reactionAvg <= b.reaction * 1.08
                            )
                            
                            AstroMetricCard(
                                label: "MEMORY",
                                value: "\(Int(s.memoryScore * 100))",
                                unit: "%",
                                delta: pct(s.memoryScore * 100, b.memory * 100),
                                good: s.memoryScore >= b.memory * 0.92
                            )
                            
                            AstroMetricCard(
                                label: "FOCUS",
                                value: "\(Int(s.focusAccuracy * 100))",
                                unit: "%",
                                delta: pct(s.focusAccuracy * 100, b.focus * 100),
                                good: s.focusAccuracy >= b.focus * 0.92
                            )
                        }
                        .padding(.horizontal, 24)
                        .opacity(appeared ? 1 : 0)
                        .animation(.easeOut(duration: 0.6).delay(0.4), value: appeared)
                    }
                    
                    // Weather status
                    if app.sessions.count > 1 {
                        HStack(spacing: 8) {
                            Circle()
                                .fill(Color(hex: "#7B68EE").opacity(0.3))
                                .frame(width: 6, height: 6)
                            
                            Text(weather.rawValue.uppercased())
                                .font(.system(size: 11, weight: .semibold, design: .monospaced))
                                .foregroundColor(.mtMuted)
                                .tracking(3)
                        }
                        .padding(.top, 32)
                        .opacity(appeared ? 1 : 0)
                        .animation(.easeOut(duration: 0.6).delay(0.6), value: appeared)
                    }
                    
                    // CTA Button
                    Button(action: { withAnimation { app.screen = .intro }}) {
                        HStack(spacing: 10) {
                            Image(systemName: app.hasCompletedToday ? "arrow.clockwise" : "play.fill")
                                .font(.system(size: 14))
                            Text(app.hasCompletedToday ? "RUN AGAIN" : "START CHECK-IN")
                                .font(.system(size: 13, weight: .semibold, design: .monospaced))
                                .tracking(2)
                        }
                        .foregroundColor(.mtBg)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(
                            ZStack {
                                RoundedRectangle(cornerRadius: 28)
                                    .fill(Color.white)
                                
                                RoundedRectangle(cornerRadius: 28)
                                    .fill(
                                        LinearGradient(
                                            colors: [Color(hex: "#7B68EE").opacity(0.1), Color.clear],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                            }
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 28)
                                .stroke(Color.white.opacity(0.2), lineWidth: 1)
                        )
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 32)
                    .opacity(appeared ? 1 : 0)
                    .animation(.easeOut(duration: 0.6).delay(0.8), value: appeared)
                    
                    // Secondary actions
                    HStack(spacing: 12) {
                        AstroSecondaryButton(
                            icon: "chart.line.uptrend.xyaxis",
                            label: "ANALYSIS",
                            action: { withAnimation { app.screen = .analytics }}
                        )
                        
                        AstroSecondaryButton(
                            icon: "slider.horizontal.3",
                            label: "SETTINGS",
                            action: { withAnimation { app.screen = .calibrations }}
                        )
                        
                        if app.sessions.isEmpty {
                            AstroSecondaryButton(
                                icon: "sparkles",
                                label: "DEMO",
                                action: { app.loadDemo() }
                            )
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 12)
                    .opacity(appeared ? 1 : 0)
                    .animation(.easeOut(duration: 0.6).delay(1.0), value: appeared)
                    
                    // Footer
                    if let first = app.sessions.first {
                        Text("TRACKING SINCE \(DateFormatter.monthYear.string(from: first.date).uppercased())")
                            .font(.system(size: 9, weight: .light, design: .monospaced))
                            .foregroundColor(.mtMuted.opacity(0.5))
                            .tracking(2)
                            .padding(.top, 40)
                            .padding(.bottom, 40)
                    } else {
                        Spacer().frame(height: 60)
                    }
                }
            }
        }
        .onAppear {
            appeared = true
            withAnimation(.linear(duration: 28).repeatForever(autoreverses: false)) { orbitAngle = 360 }
            withAnimation(.easeInOut(duration: 2.4).repeatForever(autoreverses: true)) { ringPulse = true }
            withAnimation(.easeIn(duration: 1.2)) { starsOpacity = 0.5 }
            withAnimation(.linear(duration: 60).repeatForever(autoreverses: false)) { moonPhase = 360 }
        }
    }

    private var greetingText: String {
        switch Calendar.current.component(.hour, from: Date()) {
        case 5..<12: return "GOOD MORNING"
        case 12..<17: return "GOOD AFTERNOON"
        case 17..<21: return "GOOD EVENING"
        default: return "GOOD NIGHT"
        }
    }
    private var stabilityArc: Double { (app.stabilityIndex ?? latest?.clarityScore ?? 0) / 100 }
    private func pct(_ val: Double, _ base: Double) -> String {
        let d = ((val - base) / max(base, 0.001)) * 100
        return "\(d > 0 ? "+" : "")\(String(format: "%.0f", d))%"
    }
}

struct AstroMetricCard: View {
    let label: String
    let value: String
    let unit: String
    let delta: String
    let good: Bool
    
    var body: some View {
        HStack(spacing: 0) {
            // Left section - Label
            VStack(alignment: .leading, spacing: 4) {
                Text(label)
                    .font(.system(size: 10, weight: .semibold, design: .monospaced))
                    .foregroundColor(.mtMuted)
                    .tracking(2)
                
                HStack(spacing: 4) {
                    Text(value)
                        .font(.system(size: 28, weight: .ultraLight, design: .rounded))
                        .foregroundColor(.white)
                    Text(unit)
                        .font(.system(size: 12, weight: .light, design: .monospaced))
                        .foregroundColor(.mtMuted)
                        .padding(.top, 8)
                }
            }
            
            Spacer()
            
            // Right section - Delta
            VStack(alignment: .trailing, spacing: 4) {
                HStack(spacing: 4) {
                    Image(systemName: good ? "arrow.up.right" : "arrow.down.right")
                        .font(.system(size: 10))
                    Text(delta)
                        .font(.system(size: 12, weight: .semibold, design: .monospaced))
                }
                .foregroundColor(good ? Color(hex: "#7B68EE") : .mtAccentR)
                
                Text(good ? "OPTIMAL" : "BELOW")
                    .font(.system(size: 8, weight: .medium, design: .monospaced))
                    .foregroundColor(.mtMuted.opacity(0.6))
                    .tracking(1)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 20)
        .background(
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.mtSurface)
                
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.mtBorder, lineWidth: 1)
                
                // Subtle inner glow
                RoundedRectangle(cornerRadius: 16)
                    .stroke(
                        LinearGradient(
                            colors: [Color.white.opacity(0.05), Color.clear],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            }
        )
    }
}

struct AstroSecondaryButton: View {
    let icon: String
    let label: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundColor(.white)
                
                Text(label)
                    .font(.system(size: 9, weight: .medium, design: .monospaced))
                    .foregroundColor(.mtMuted)
                    .tracking(1)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 80)
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.mtSurface)
                    
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.mtBorder, lineWidth: 1)
                }
            )
        }
    }
}

struct CognitiveTimeline: View {
    @EnvironmentObject var app: AppState
    private var recent: [SessionResult] { Array(app.sessions.suffix(7)) }

    private func wx(_ s: SessionResult) -> CognitiveWeather {
        guard let b = app.baseline else { return .noData }
        var d = 0
        if s.reactionAvg > b.reaction * 1.12 { d += 1 }
        if s.memoryScore < b.memory * 0.88 { d += 1 }
        if s.focusAccuracy < b.focus * 0.88 { d += 1 }
        switch d {
        case 0: return .clear
        case 1: return .slightlyClouded
        case 2: return .variable
        default: return .fatigued
        }
    }
    private func dayLbl(_ d: Date) -> String {
        let f = DateFormatter(); f.dateFormat = "EEE"
        return String(f.string(from: d).prefix(2)).uppercased()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("7-DAY COGNITIVE WEATHER").font(.system(size: 9, weight: .semibold, design: .monospaced)).foregroundColor(.mtMuted).tracking(2)
            HStack(spacing: 6) {
                ForEach(recent) { s in
                    let w = wx(s)
                    VStack(spacing: 5) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 8).fill(Color.mtSurface).frame(width: 38, height: 38)
                            Image(systemName: w.icon).font(.system(size: 16)).foregroundColor(.mtAccentG)
                        }
                        Text(dayLbl(s.date)).font(.system(size: 8, design: .monospaced)).foregroundColor(.mtMuted)
                    }
                }
                ForEach(0..<max(0, 7 - recent.count), id: \.self) { _ in
                    VStack(spacing: 5) {
                        RoundedRectangle(cornerRadius: 8).fill(Color.mtSurface.opacity(0.5)).frame(width: 38, height: 38)
                        Text("—").font(.system(size: 8, design: .monospaced)).foregroundColor(Color.mtBorder)
                    }
                }
            }
        }
    }
}
