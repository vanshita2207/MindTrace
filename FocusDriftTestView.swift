import SwiftUI

// MARK: - Focus Stability Test (Sustained Attention - Track moving target)

struct FocusDriftTestView: View {
    @EnvironmentObject var app: AppState

    enum Phase { case intro, active, complete }

    @State private var phase: Phase = .intro
    @State private var timeLeft: Double = 30
    @State private var targetPosition: CGFloat = 0.5
    @State private var userTapPosition: CGFloat = 0.5
    @State private var driftSamples: [Double] = []
    @State private var gameTimer: Timer?
    @State private var score: Int = 0

    private var accuracy: Double {
        guard !driftSamples.isEmpty else { return 0 }
        let avgDrift = driftSamples.reduce(0, +) / Double(driftSamples.count)
        return max(0, min(100, (1 - avgDrift) * 100))
    }

    var body: some View {
        ZStack {
            Color.mtBg.ignoresSafeArea()
            VStack(spacing: 0) {
                NavBar(title: "FOCUS STABILITY", back: { stopTest(); app.screen = .memory })
                switch phase {
                case .intro: intro
                case .active: active
                case .complete: complete
                }
            }
        }
        .onDisappear { stopTest() }
    }

    private var intro: some View {
        VStack(spacing: 40) {
            Spacer()
            
            VStack(spacing: 16) {
                Text("FOCUS STABILITY").font(.system(size: 20, weight: .bold, design: .monospaced)).foregroundColor(.white).tracking(2)
                
                Text("Track the moving target\nfor 30 seconds")
                    .font(.system(size: 16, weight: .light, design: .monospaced))
                    .foregroundColor(.mtMuted)
                    .multilineTextAlignment(.center)
            }
            
            Button(action: startTest) {
                Text("Begin Test")
                    .font(.system(size: 20, weight: .semibold, design: .monospaced))
                    .foregroundColor(.mtBg)
                    .frame(maxWidth: .infinity)
                    .frame(height: 54)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(Color(hex: "#7B68EE").opacity(0.3), lineWidth: 1)
                    )
            }
            .padding(.horizontal, 32)
            
            Spacer()
        }
    }

    private var active: some View {
        GeometryReader { geometry in
            VStack(spacing: 24) {
                // Timer and score
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Time")
                            .font(.system(size: 13, weight: .medium, design: .monospaced))
                            .foregroundColor(.mtMuted)
                        Text("\(Int(timeLeft))s")
                            .font(.system(size: 24, weight: .semibold, design: .monospaced))
                            .foregroundColor(.white)
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("Score")
                            .font(.system(size: 13, weight: .medium, design: .monospaced))
                            .foregroundColor(.mtMuted)
                        Text("\(score)")
                            .font(.system(size: 24, weight: .semibold, design: .monospaced))
                            .foregroundColor(Color(hex: "#7B68EE"))
                    }
                }
                .padding(.horizontal, 32)
                .padding(.top, 20)
                
                Spacer()
                
                // Tracking area
                ZStack {
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color.mtSurface)
                        .frame(height: 200)
                        .overlay(
                            RoundedRectangle(cornerRadius: 20)
                                .stroke(Color.mtBorder, lineWidth: 1)
                        )
                    
                    // Target circle
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [Color(hex: "#7B68EE"), Color(hex: "#7B68EE").opacity(0.6)],
                                center: .center,
                                startRadius: 0,
                                endRadius: 25
                            )
                        )
                        .frame(width: 50, height: 50)
                        .position(
                            x: geometry.size.width * targetPosition,
                            y: 100
                        )
                        .shadow(color: Color(hex: "#7B68EE").opacity(0.5), radius: 12)
                }
                .padding(.horizontal, 32)
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { value in
                            userTapPosition = value.location.x / geometry.size.width
                            recordDrift()
                        }
                )
                
                Text("Hold and drag to follow the target")
                    .font(.system(size: 15, weight: .light, design: .monospaced))
                    .foregroundColor(.mtMuted)
                
                Spacer()
            }
        }
    }

    private var complete: some View {
        VStack(spacing: 32) {
            Spacer()
            
            VStack(spacing: 12) {
                Text("COMPLETE")
                    .font(.system(size: 20, weight: .bold, design: .monospaced))
                    .foregroundColor(.white).tracking(2)
                
                Text("\(Int(accuracy))% Accuracy")
                    .font(.system(size: 16, weight: .light, design: .monospaced))
                    .foregroundColor(.mtMuted)
            }
            
            ZStack {
                Circle()
                    .stroke(Color.mtBorder, lineWidth: 12)
                    .frame(width: 140, height: 140)
                
                Circle()
                    .trim(from: 0, to: accuracy / 100)
                    .stroke(
                        Color(hex: "#7B68EE"),
                        style: StrokeStyle(lineWidth: 12, lineCap: .round)
                    )
                    .frame(width: 140, height: 140)
                    .rotationEffect(.degrees(-90))
                
                Text("\(score)")
                    .font(.system(size: 48, weight: .thin, design: .monospaced))
                    .foregroundColor(.white)
            }
            
            Button(action: saveAndContinue) {
                Text("Continue")
                    .font(.system(size: 20, weight: .semibold, design: .monospaced))
                    .foregroundColor(.mtBg)
                    .frame(maxWidth: .infinity)
                    .frame(height: 54)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(Color(hex: "#7B68EE").opacity(0.3), lineWidth: 1)
                    )
            }
            .padding(.horizontal, 32)
            
            Spacer()
        }
    }

    // MARK: - Logic

    private func startTest() {
        phase = .active
        timeLeft = 30
        score = 0
        driftSamples = []
        targetPosition = 0.5
        userTapPosition = 0.5
        
        gameTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            DispatchQueue.main.async {
                tick()
            }
        }
    }

    private func tick() {
        timeLeft -= 0.1
        if timeLeft <= 0 {
            endTest()
            return
        }
        
        // Move target smoothly
        targetPosition += CGFloat.random(in: -0.02...0.02)
        targetPosition = max(0.1, min(0.9, targetPosition))
    }

    private func recordDrift() {
        let drift = abs(targetPosition - userTapPosition)
        driftSamples.append(Double(drift))
        
        // Award points for accuracy
        if drift < 0.05 {
            score += 10
        } else if drift < 0.1 {
            score += 5
        } else if drift < 0.15 {
            score += 2
        }
    }

    private func endTest() {
        stopTest()
        phase = .complete
    }

    private func stopTest() {
        gameTimer?.invalidate()
        gameTimer = nil
    }

    private func saveAndContinue() {
        // Calculate statistics
        let meanDrift = driftSamples.isEmpty ? 0 : driftSamples.reduce(0, +) / Double(driftSamples.count)
        let maxDrift = driftSamples.max() ?? 0
        let variance = driftSamples.isEmpty ? 0 : {
            let mean = meanDrift
            let squaredDiffs = driftSamples.map { pow($0 - mean, 2) }
            return squaredDiffs.reduce(0, +) / Double(driftSamples.count)
        }()
        
        app.pendingFocusHits = score
        app.pendingFocusMisses = 0
        app.pendingFocusFalseTaps = 0
        app.pendingFocusResponseTimes = []
        app.pendingFocusDriftSamples = driftSamples
        app.pendingFocusMeanDrift = meanDrift
        app.pendingFocusDriftVariance = variance
        app.pendingFocusMaxDrift = maxDrift
        
        app.commitSession()
        withAnimation { app.screen = .analytics }
    }
}
