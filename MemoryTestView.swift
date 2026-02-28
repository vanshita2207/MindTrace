import SwiftUI

// MARK: - Memory Precision Test (spec: random sequence, user reproduces, accuracy = correct/total)

struct MemoryTestView: View {
    @EnvironmentObject var app: AppState

    enum Phase { case intro, showing, input, feedback, complete }
    @State private var phase: Phase = .intro
    @State private var level = 1
    @State private var lives = 3
    @State private var sequence: [Int] = []
    @State private var userInput: [Int] = []
    @State private var highlightIndex: Int? = nil
    @State private var cellFill: [Int: Color] = [:]
    @State private var feedbackOK = true
    @State private var totalErrors = 0
    @State private var maxLevel = 0

    let palette: [Color] = [.mtAccentG, Color(hex: "#FFFFFF"), .mtAccentP, Color(hex: "#D4D4D4"), .mtAccentR, Color(hex: "#A9A9A9"), Color(hex: "#808080")]

    private var memScore: Double { max(0, min(1, Double(maxLevel) / 9.0 - Double(totalErrors) * 0.04)) }

    var body: some View {
        ZStack {
            Color.mtBg.ignoresSafeArea()
            VStack(spacing: 0) {
                NavBar(title: "MEMORY TEST", back: { app.screen = .reaction })
                
                Spacer()
                
                phaseLabel.padding(.bottom, 24)
                VStack(spacing: 10) {
                    ForEach(0..<3, id: \.self) { row in
                        HStack(spacing: 10) {
                            ForEach(0..<3, id: \.self) { col in
                                let idx = row * 3 + col
                                MemCell(fill: cellFill[idx], highlighted: highlightIndex == idx, inputPhase: phase == .input)
                                    .onTapGesture { if phase == .input { handleTap(idx) } }
                            }
                        }
                    }
                }
                .padding(.horizontal, 24)
                
                Spacer()
                
                if phase == .intro {
                    Button(action: { startLevel() }) {
                        Text("Start Memory Test")
                            .font(.system(size: 18, weight: .semibold, design: .monospaced))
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
                    .padding(.horizontal, 24).padding(.bottom, 50)
                } else if phase == .complete {
                    Button(action: {
                            app.pendingMemoryLevels = maxLevel
                            app.pendingMemoryScore = memScore
                            app.pendingMemoryErrors = totalErrors
                            withAnimation { app.screen = .focusDrift }
                        }) {
                            HStack(spacing: 8) {
                                Text("Next: Focus Test")
                                Image(systemName: "arrow.right")
                            }
                            .font(.system(size: 18, weight: .semibold, design: .monospaced))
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
                        .padding(.horizontal, 24)
                        .padding(.bottom, 50)
                } else { Color.clear.frame(height: 104) }
            }
        }
    }

    @ViewBuilder private var phaseLabel: some View {
        switch phase {
        case .intro:
            VStack(spacing: 16) {
                Text("MEMORY SEQUENCE").font(.system(size: 20, weight: .bold, design: .monospaced)).foregroundColor(.white).tracking(2)
                Text("Watch the pattern, then repeat it")
                    .font(.system(size: 15, weight: .light, design: .monospaced)).foregroundColor(.mtMuted)
                    .tracking(0.5).multilineTextAlignment(.center).padding(.horizontal, 40)
            }
        case .showing:
            Text("OBSERVE").font(.system(size: 18, weight: .bold, design: .monospaced)).foregroundColor(.white).tracking(2)
        case .input:
            VStack(spacing: 6) {
                Text("REPEAT").font(.system(size: 18, weight: .bold, design: .monospaced)).foregroundColor(.white).tracking(2)
                Text("Level \(level)  ·  \(userInput.count)/\(sequence.count)").font(.system(size: 13, design: .monospaced)).foregroundColor(.mtMuted)
            }
        case .feedback:
            Text(feedbackOK ? "CORRECT" : "INCORRECT").font(.system(size: 18, weight: .bold, design: .monospaced)).foregroundColor(feedbackOK ? Color(hex: "#7B68EE") : .mtAccentR).tracking(2)
        case .complete:
            VStack(spacing: 6) {
                Text("COMPLETE").font(.system(size: 18, weight: .bold, design: .monospaced)).foregroundColor(.white).tracking(2)
                Text("Level \(maxLevel)  ·  \(Int(memScore * 100))% Score").font(.system(size: 13, design: .monospaced)).foregroundColor(.mtMuted)
            }
        }
    }

    private func startLevel() {
        sequence = (0..<(level + 1)).map { _ in Int.random(in: 0..<9) }
        userInput = []; phase = .showing; cellFill = [:]; highlightIndex = nil
        for (i, idx) in sequence.enumerated() {
            let c = palette[i % palette.count]
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.72 + 0.35) {
                withAnimation(.easeInOut(duration: 0.14)) { highlightIndex = idx; cellFill[idx] = c }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.48) {
                    withAnimation { highlightIndex = nil; cellFill[idx] = nil }
                    if i == sequence.count - 1 { DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { phase = .input } }
                }
            }
        }
    }

    private func handleTap(_ idx: Int) {
        let expected = sequence[userInput.count]
        let c = palette[userInput.count % palette.count]
        withAnimation { cellFill[idx] = c }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.22) { withAnimation { cellFill[idx] = nil } }
        if idx == expected {
            userInput.append(idx)
            if userInput.count == sequence.count {
                maxLevel = max(maxLevel, level)
                feedbackOK = true; phase = .feedback
                level += 1
                if level > 9 { DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) { phase = .complete } }
                else { DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { startLevel() } }
            }
        } else {
            totalErrors += 1; lives -= 1
            feedbackOK = false; phase = .feedback; userInput = []
            if lives <= 0 { DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) { phase = .complete } }
            else { DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { startLevel() } }
        }
    }
}

struct MemCell: View {
    let fill: Color?
    let highlighted: Bool
    let inputPhase: Bool
    var body: some View {
        RoundedRectangle(cornerRadius: 12)
            .fill(fill ?? Color.mtSurface)
            .frame(width: 90, height: 90)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(highlighted ? Color.white.opacity(0.6) : Color.mtBorder, lineWidth: 1))
            .shadow(color: (fill ?? .clear).opacity(0.45), radius: 12)
            .scaleEffect(highlighted ? 0.91 : (inputPhase ? 1.02 : 1.0))
            .animation(.spring(response: 0.18, dampingFraction: 0.6), value: highlighted)
            .animation(.spring(response: 0.2, dampingFraction: 0.6), value: fill != nil)
    }
}
