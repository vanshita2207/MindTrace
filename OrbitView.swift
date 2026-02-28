import SwiftUI

// MARK: - Stability State (drives orbit shape, color, and animation)

enum StabilityState {
    case stable      // Perfect circle, blue, constant speed
    case slightDrift // Slight ellipse, orange, slight wobble
    case criticalDrift // Irregular orbit, red, uneven speed
}

// MARK: - Adaptive Orbit Visualization (astronaut-inspired cognitive stability)

/// Reusable SwiftUI view: glowing planet orbiting a center; orbit shape and color adapt to stability.
struct OrbitView: View {
    let stability: StabilityState
    var orbitRadius: CGFloat = 100
    var planetSize: CGFloat = 50
    var lineWidth: CGFloat = 2

    private var glowColor: Color {
        // Use silver / white greys from the shared palette
        switch stability {
        case .stable: return .mtAccentB        // bright white
        case .slightDrift: return .mtAccentG   // silver
        case .criticalDrift: return .mtAccentR // medium grey
        }
    }

    var body: some View {
        TimelineView(.animation) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            ZStack {
                // Orbit ring (path)
                orbitPath
                    .stroke(glowColor.opacity(0.5), style: StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round))

                // Center object (glowing circle)
                Circle()
                    .fill(glowColor.opacity(0.3))
                    .frame(width: planetSize * 0.5, height: planetSize * 0.5)
                    .shadow(color: glowColor.opacity(0.6), radius: 8)
                    .blur(radius: 2)

                // Animated planet on orbit
                planetPosition(at: t)
                    .shadow(color: glowColor.opacity(0.8), radius: 20)
            }
            .frame(width: (orbitRadius + planetSize) * 2.2, height: (orbitRadius + planetSize) * 2.2)
        }
    }

    /// Path for orbit: circle (stable), ellipse (slight drift), or irregular (critical).
    private var orbitPath: Path {
        let cx = (orbitRadius + planetSize) * 1.1
        let cy = cx
        switch stability {
        case .stable:
            return Path(ellipseIn: CGRect(x: cx - orbitRadius, y: cy - orbitRadius, width: orbitRadius * 2, height: orbitRadius * 2))
        case .slightDrift:
            let rx = orbitRadius * 1.08
            let ry = orbitRadius * 0.92
            return Path(ellipseIn: CGRect(x: cx - rx, y: cy - ry, width: rx * 2, height: ry * 2))
        case .criticalDrift:
            return irregularOrbitPath(centerX: cx, centerY: cy)
        }
    }

    /// Irregular orbit (critical drift): ellipse with sinusoidal radius variation.
    private func irregularOrbitPath(centerX: CGFloat, centerY: CGFloat) -> Path {
        var path = Path()
        let points = 64
        for i in 0..<points {
            let angle = (Double(i) / Double(points)) * 2 * .pi
            let wobble = 1.0 + 0.15 * sin(angle * 3)
            let r = orbitRadius * CGFloat(wobble)
            let x = centerX + r * cos(CGFloat(angle))
            let y = centerY + r * sin(CGFloat(angle))
            if i == 0 { path.move(to: CGPoint(x: x, y: y)) }
            else { path.addLine(to: CGPoint(x: x, y: y)) }
        }
        path.closeSubpath()
        return path
    }

    /// Planet position on orbit at time `t`; speed varies by state.
    private func planetPosition(at t: TimeInterval) -> some View {
        let (angle, wobble) = angleAndWobble(at: t)
        let cx = (orbitRadius + planetSize) * 1.1
        let cy = cx
        let (x, y) = positionOnOrbit(angle: angle, wobble: wobble, centerX: cx, centerY: cy)
        return Circle()
            .fill(glowColor.opacity(0.9))
            .frame(width: planetSize, height: planetSize)
            .position(x: x, y: y)
    }

    /// Angle (radians) and optional wobble offset for planet; speed varies by state.
    private func angleAndWobble(at t: TimeInterval) -> (CGFloat, CGFloat) {
        switch stability {
        case .stable:
            let angle = t * 0.5
            return (CGFloat(angle.truncatingRemainder(dividingBy: 2 * .pi)), 0)
        case .slightDrift:
            let angle = t * (0.48 + 0.04 * sin(t * 0.5))
            let wobble = 0.03 * sin(t * 2)
            return (CGFloat(angle.truncatingRemainder(dividingBy: 2 * .pi)), CGFloat(wobble))
        case .criticalDrift:
            let angle = t * (0.4 + 0.2 * sin(t * 0.3))
            let wobble = 0.08 * sin(t * 2.5)
            return (CGFloat(angle.truncatingRemainder(dividingBy: 2 * .pi)), CGFloat(wobble))
        }
    }

    /// X,Y position on orbit path for given angle and wobble.
    private func positionOnOrbit(angle: CGFloat, wobble: CGFloat, centerX: CGFloat, centerY: CGFloat) -> (CGFloat, CGFloat) {
        switch stability {
        case .stable:
            let r = orbitRadius
            return (centerX + r * cos(angle), centerY + r * sin(angle))
        case .slightDrift:
            let rx = orbitRadius * (1.08 + wobble)
            let ry = orbitRadius * (0.92 + wobble * 0.5)
            return (centerX + rx * cos(angle), centerY + ry * sin(angle))
        case .criticalDrift:
            let wobbleR = 1.0 + 0.15 * sin(angle * 3) + Double(wobble)
            let r = orbitRadius * CGFloat(wobbleR)
            return (centerX + r * cos(angle), centerY + r * sin(angle))
        }
    }
}

