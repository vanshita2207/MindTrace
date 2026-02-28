import SwiftUI

// MARK: - Session Intro (context + Begin Assessment)

struct SessionIntroView: View {
    @EnvironmentObject var app: AppState
    @State private var sleep: SessionResult.SleepTag = .average
    @State private var stress: SessionResult.StressTag = .medium
    @State private var appeared = false

    var body: some View {
        ZStack {
            Color.mtBg.ignoresSafeArea()
            VStack(spacing: 50) {
//                NavBar(title: "Before We Begin", back: { app.screen = .dashboard })
                
//                Spacer()
                VStack(spacing: 60) {
                    VStack(spacing: 20) {
                        Text("Quick Context")
                            .font(.system(size: 32, weight: .bold, design: .monospaced))
                            .foregroundColor(.mtText).tracking(3)
                        Text("Optional · helps surface patterns over time")
                            .font(.system(size: 14, weight: .light, design: .monospaced))
                            .foregroundColor(.mtMuted).tracking(1)
                    }
                    ContextSelector(
                        title: "Sleep Quality",
                        options: SessionResult.SleepTag.allCases.map(\.rawValue),
                        selected: Binding(get: { sleep.rawValue }, set: { sleep = SessionResult.SleepTag(rawValue: $0) ?? .average }),
                        colors: [.mtAccentG, .mtAccentY, .mtAccentR]
                    )
                    ContextSelector(
                        title: "Stress Level",
                        options: SessionResult.StressTag.allCases.map(\.rawValue),
                        selected: Binding(get: { stress.rawValue }, set: { stress = SessionResult.StressTag(rawValue: $0) ?? .medium }),
                        colors: [.mtAccentG, .mtAccentY, .mtAccentR]
                    )
                }
                .padding(.horizontal, 28)
                .opacity(appeared ? 1 : 0).animation(.easeOut(duration: 0.5).delay(0.1), value: appeared)
                Spacer()
                VStack(spacing: 40) {
                    Text("TODAY'S 3-PART ASSESSMENT")
                        .font(.system(size: 12, weight: .semibold, design: .monospaced))
                        .foregroundColor(.mtMuted).tracking(2)
                    HStack(spacing: 20) {
                        TestChip(num: "01", label: "Reaction", sub: "10 rounds", icon: "bolt.fill", color: .mtAccentB)
                        TestChip(num: "02", label: "Memory", sub: "Up to Lv 9", icon: "brain", color: .mtAccentP)
                        TestChip(num: "03", label: "Focus", sub: "20 sec hold", icon: "eye.fill", color: .mtAccentY)
                    }
                }
                .padding(.horizontal, 24)
                .opacity(appeared ? 1 : 0).animation(.easeOut(duration: 0.5).delay(0.3), value: appeared)
                Button(action: {
                    app.pendingSleep = sleep
                    app.pendingStress = stress
                    withAnimation { app.screen = .reaction }
                }) {
                    HStack(spacing: 8) {
                        Image(systemName: "play.fill").font(.system(size: 16))
                        Text("Begin Assessment")
                            .font(.system(size: 18, weight: .semibold, design: .monospaced)).tracking(1)
                    }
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
                .padding(.horizontal, 24).padding(.top, 20).padding(.bottom, 50)
                .opacity(appeared ? 1 : 0).animation(.easeOut(duration: 0.5).delay(0.5), value: appeared)
            }
        }
        .onAppear { appeared = true }
    }
}

struct ContextSelector: View {
    let title: String
    let options: [String]
    @Binding var selected: String
    let colors: [Color]
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title.uppercased()).font(.system(size: 12, weight: .semibold, design: .monospaced)).foregroundColor(.mtMuted).tracking(2)
            HStack(spacing: 10) {
                ForEach(Array(options.enumerated()), id: \.1) { i, opt in
                    Button(action: { withAnimation(.spring(response: 0.28)) { selected = opt }}) {
                        Text(opt)
                            .font(.system(size: 16, weight: selected == opt ? .semibold : .regular, design: .monospaced))
                            .foregroundColor(selected == opt ? .mtBg : .mtMuted)
                            .frame(maxWidth: .infinity).frame(height: 40)
                            .background(selected == opt ? colors[min(i, colors.count - 1)] : Color.mtSurface)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                            .overlay(RoundedRectangle(cornerRadius: 10).stroke(selected == opt ? Color.clear : Color.mtBorder, lineWidth: 1))
                    }
                }
            }
        }
    }
}

struct TestChip: View {
    let num, label, sub, icon: String
    let color: Color
    var body: some View {
        VStack(spacing: 7) {
            Text(num).font(.system(size: 11, weight: .semibold, design: .monospaced)).foregroundColor(.mtMuted).tracking(1)
            Image(systemName: icon).font(.system(size: 24)).foregroundColor(color)
            Text(label).font(.system(size: 15, weight: .semibold, design: .monospaced)).foregroundColor(.mtText)
            Text(sub).font(.system(size: 11, weight: .light, design: .monospaced)).foregroundColor(.mtMuted).tracking(0.5).multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity).padding(.vertical, 14).background(Color.mtSurface).clipShape(RoundedRectangle(cornerRadius: 12)).overlay(RoundedRectangle(cornerRadius: 12).stroke(color.opacity(0.2), lineWidth: 1))
    }
}
