import SwiftUI

// MARK: - ParticleField (astro cosmic stars background)

struct ParticleField: View {
    let count: Int

    struct Particle: Identifiable {
        let id = UUID()
        let x, y, size, speed, opacity: Double
    }

    @State private var particles: [Particle] = []
    @State private var twinkle: Double = 0

    var body: some View {
        TimelineView(.animation) { tl in
            Canvas { ctx, size in
                let t = tl.date.timeIntervalSince1970
                for p in particles {
                    let yPos = (p.y * size.height + t * p.speed * 12)
                        .truncatingRemainder(dividingBy: size.height)
                    
                    // Twinkling effect with sine wave
                    let twinkleOpacity = p.opacity * (0.6 + 0.4 * sin(t * 2 + Double(p.id.hashValue)))
                    
                    ctx.fill(
                        Path(ellipseIn: CGRect(x: p.x * size.width, y: yPos, width: p.size, height: p.size)),
                        with: .color(.mtText.opacity(twinkleOpacity))
                    )
                }
            }
        }
        .onAppear {
            particles = (0..<count).map { _ in
                Particle(
                    x: Double.random(in: 0...1),
                    y: Double.random(in: 0...1),
                    size: Double.random(in: 0.5...2.0),
                    speed: Double.random(in: 0.05...0.25),
                    opacity: Double.random(in: 0.2...0.8)
                )
            }
        }
    }
}

// MARK: - NavBar

struct NavBar: View {
    let title: String
    let back: () -> Void

    var body: some View {
        HStack {
            Button(action: back) {
                HStack(spacing: 4) {
                    Image(systemName: "chevron.left").font(.system(size: 17, weight: .semibold))
                    Text("Back").font(.system(size: 15, design: .monospaced))
                }
                .foregroundColor(.mtMuted)
            }
            Spacer()
            Text(title)
                .font(.system(size: 17, weight: .semibold, design: .monospaced))
                .foregroundColor(.mtText).tracking(1)
            Spacer()
            Color.clear.frame(width: 50)
        }
        .padding(.horizontal, 20).padding(.vertical, 14)
        .background(Color.mtBg.opacity(0.98))
        .backdrop()
    }
}

// MARK: - Astro Card (styled for astro theme)

struct AstroCard<Content: View>: View {
    let content: Content
    var backgroundColor: Color = .mtSurface
    var borderColor: Color = .mtBorder
    
    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }
    
    init(backgroundColor: Color = .mtSurface, borderColor: Color = .mtBorder, @ViewBuilder content: () -> Content) {
        self.backgroundColor = backgroundColor
        self.borderColor = borderColor
        self.content = content()
    }
    
    var body: some View {
        content
            .padding(16)
            .background(backgroundColor)
            .border(borderColor, width: 1)
            .cornerRadius(12)
    }
}

// MARK: - Glow Effect (subtle cosmic glow)

struct GlowEffect: View {
    var color: Color = .mtAccentG
    var radius: CGFloat = 12
    
    var body: some View {
        Circle()
            .fill(color.opacity(0.2))
            .blur(radius: radius)
    }
}

// MARK: - Backdrop (frosted glass effect)

struct BackdropView: UIViewRepresentable {
    func makeUIView(context: Context) -> UIVisualEffectView {
        let view = UIVisualEffectView(effect: UIBlurEffect(style: .dark))
        return view
    }
    
    func updateUIView(_ uiView: UIVisualEffectView, context: Context) {}
}

extension View {
    func backdrop() -> some View {
        self.background(BackdropView().ignoresSafeArea())
    }
}

// MARK: - Scroll Transition Modifier

struct ScrollTransition: ViewModifier {
    @State private var scrollOffset: CGFloat = 0
    var threshold: CGFloat = 100
    
    func body(content: Content) -> some View {
        content
            .opacity(scrollOffset < threshold ? 0.5 + scrollOffset / (threshold * 2) : 1)
            .offset(y: scrollOffset < threshold ? 20 - (scrollOffset / 5) : 0)
    }
}

extension View {
    func scrollTransition() -> some View {
        modifier(ScrollTransition())
    }
}

// MARK: - Floating Moon (animated moon for dashboard)

struct FloatingMoon: View {
    let phase: Double
    
    var body: some View {
        ZStack {
            // Glow
            Circle()
                .fill(RadialGradient(
                    colors: [Color.white.opacity(0.2), Color.white.opacity(0.05), .clear],
                    center: .center,
                    startRadius: 30,
                    endRadius: 60
                ))
                .frame(width: 120, height: 120)
            
            // Moon body
            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color(hex: "#F5F5F5"), Color(hex: "#E0E0E0")],
                        center: UnitPoint(x: 0.3, y: 0.3),
                        startRadius: 0,
                        endRadius: 40
                    )
                )
                .frame(width: 80, height: 80)
                .shadow(color: Color.white.opacity(0.3), radius: 12)
            
            // Craters
            Circle()
                .fill(Color(hex: "#D0D0D0").opacity(0.4))
                .frame(width: 12, height: 12)
                .offset(x: -15, y: -10)
            
            Circle()
                .fill(Color(hex: "#D0D0D0").opacity(0.3))
                .frame(width: 8, height: 8)
                .offset(x: 10, y: 5)
            
            Circle()
                .fill(Color(hex: "#D0D0D0").opacity(0.35))
                .frame(width: 10, height: 10)
                .offset(x: 5, y: -15)
        }
        .rotationEffect(.degrees(phase))
        .offset(y: sin(phase * .pi / 180) * 10)
    }
}

// MARK: - Animated Moon

struct AnimatedMoon: View {
    var size: CGFloat = 200
    var opacity: Double = 0.9
    @State private var shimmer: Double = 0
    
    var body: some View {
        ZStack {
            // Glow
            Circle()
                .fill(RadialGradient(
                    colors: [Color.mtText.opacity(0.3), Color.mtText.opacity(0.05), .clear],
                    center: .center,
                    startRadius: size / 2 - 10,
                    endRadius: size
                ))
                .frame(width: size * 1.3, height: size * 1.3)
            
            // Moon
            Circle()
                .fill(RadialGradient(
                    colors: [Color(hex: "#F5F5F5"), Color(hex: "#E8E8E8"), Color(hex: "#D9D9D9")],
                    center: UnitPoint(x: 0.3, y: 0.3),
                    startRadius: 0,
                    endRadius: size / 2
                ))
                .frame(width: size, height: size)
                .shadow(color: Color.mtText.opacity(0.4), radius: 24, y: 12)
            
            // Texture/Craters (subtle details)
            Canvas { context, canvasSize in
                let craterCount = 12
                for i in 0..<craterCount {
                    let angle = Double(i) * (360 / Double(craterCount))
                    let radius = size * 0.35 + Double.random(in: -10...10)
                    let x = size / 2 + radius * cos(angle * .pi / 180)
                    let y = size / 2 + radius * sin(angle * .pi / 180)
                    
                    var path = Path()
                    path.addEllipse(in: CGRect(x: x - 3, y: y - 3, width: 6, height: 6))
                    context.fill(path, with: .color(Color.mtMuted.opacity(0.3)))
                }
            }
            .frame(width: size, height: size)
        }
        .opacity(opacity)
    }
}

// MARK: - Animated Star Field

struct AnimatedStarField: View {
    let count: Int
    @State private var stars: [StarParticle] = []
    @State private var twinkling: Double = 0
    
    struct StarParticle: Identifiable {
        let id = UUID()
        let x, y, size, speed: Double
        let baseOpacity: Double
    }
    
    var body: some View {
        TimelineView(.animation) { tl in
            Canvas { ctx, size in
                let t = tl.date.timeIntervalSince1970
                
                for star in stars {
                    let yPos = (star.y * size.height + t * star.speed * 8)
                        .truncatingRemainder(dividingBy: size.height)
                    
                    let twinkle = star.baseOpacity * (0.5 + 0.5 * sin(t * 3 + Double(star.id.hashValue)))
                    
                    ctx.fill(
                        Path(ellipseIn: CGRect(
                            x: star.x * size.width,
                            y: yPos,
                            width: star.size,
                            height: star.size
                        )),
                        with: .color(Color.mtText.opacity(twinkle))
                    )
                }
            }
        }
        .onAppear {
            stars = (0..<count).map { _ in
                StarParticle(
                    x: Double.random(in: 0...1),
                    y: Double.random(in: 0...1),
                    size: Double.random(in: 0.4...1.8),
                    speed: Double.random(in: 0.03...0.15),
                    baseOpacity: Double.random(in: 0.3...0.9)
                )
            }
        }
    }
}

// MARK: - Light Theme Background

struct LightThemeBackground: View {
    var body: some View {
        LinearGradient(
            colors: [Color(hex: "#FAFAFA"), Color(hex: "#F5F5F5"), Color(hex: "#FFFFFF")],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }
}
