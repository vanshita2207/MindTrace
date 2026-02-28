import SwiftUI

// MARK: - Welcome / Cinematic Intro (spec: quote + "Begin Baseline")

struct CinematicIntroView: View {
    @EnvironmentObject var app: AppState

    @State private var logoOpacity: Double = 0
    @State private var ctaOpacity: Double = 0
    @State private var ctaScale: CGFloat = 0.9

    var body: some View {
        ZStack {
            // Clean gradient background
            LinearGradient(
                colors: [Color(hex: "#0A0E1A"), Color(hex: "#141820"), Color(hex: "#0F1319")],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            // Subtle particle field
            ParticleField(count: 40).ignoresSafeArea().opacity(0.3)

            VStack {
                Spacer()
                VStack(spacing: 32) {
                    // Clean logo
                    VStack(spacing: 12) {
                        Text("MindTrace")
                            .font(.system(size: 48, weight: .bold, design: .monospaced))
                            .foregroundColor(.mtText).tracking(10)
                        
                        Text("Track your cognitive stability")
                            .font(.system(size: 18, weight: .light, design: .monospaced))
                            .foregroundColor(.mtMuted).tracking(1)
                    }
                    .opacity(logoOpacity)
                    
                    Button(action: enterApp) {
                        Text("Begin")
                            .font(.system(size: 20, weight: .semibold, design: .monospaced)).tracking(1)
                            .foregroundColor(.mtBg)
                            .frame(maxWidth: .infinity).frame(height: 56)
                            .background(Color.white)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                            .overlay(
                                RoundedRectangle(cornerRadius: 14)
                                    .stroke(Color(hex: "#7B68EE").opacity(0.3), lineWidth: 1)
                            )
                    }
                    .padding(.horizontal, 32)
                    .scaleEffect(ctaScale).opacity(ctaOpacity)
                    
                    if !app.sessions.isEmpty {
                        Button(action: { withAnimation { app.screen = .dashboard }}) {
                            Text("Dashboard")
                                .font(.system(size: 16, design: .monospaced))
                                .foregroundColor(.mtMuted).tracking(1)
                        }
                        .opacity(ctaOpacity)
                    }
                }
                .padding(.bottom, 80)
                Spacer()
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.8).delay(0.3)) { logoOpacity = 1.0 }
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.8)) { 
                ctaOpacity = 1
                ctaScale = 1.0 
            }
        }
    }

    func enterApp() {
        withAnimation { app.screen = .calibrations }
    }
}
