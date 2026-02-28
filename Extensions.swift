import SwiftUI

// MARK: - Color (astro theme: black, white, grey palette)

extension Color {
    // Primary colors - DARK THEME (from COLOR_PALETTE.md)
    static let mtBg      = Color(hex: "#0A0E1A")      // Deep black
    static let mtSurface = Color(hex: "#1A1F2E")      // Dark grey surface
    static let mtBorder  = Color(hex: "#2D3748")      // Medium grey stroke
    static let mtCardBg  = Color(hex: "#141820")      // Card background

    // Primary colors - LIGHT THEME (for any light variants we may add later)
    static let mtBgLight      = Color(hex: "#FFFFFF")
    static let mtSurfaceLight = Color(hex: "#F7F7F8")
    static let mtBorderLight  = Color(hex: "#E1E1E3")
    static let mtCardBgLight  = Color(hex: "#F3F3F5")

    // Accent greys (silver → white), per COLOR_PALETTE.md
    static let mtAccentG = Color(hex: "#B8B8B8")      // Silver
    static let mtAccentB = Color(hex: "#FFFFFF")      // White highlight
    static let mtAccentP = Color(hex: "#A9A9A9")      // Dark grey accent
    static let mtAccentY = Color(hex: "#D4D4D4")      // Light grey
    static let mtAccentR = Color(hex: "#808080")      // Medium grey

    // Text colors - DARK THEME
    static let mtText    = Color(hex: "#FFFFFF")      // Primary text
    static let mtMuted   = Color(hex: "#D1D5DB")      // Muted copy (brighter for visibility)

    // Text colors - LIGHT THEME
    static let mtTextLight    = Color(hex: "#111827")
    static let mtMutedLight   = Color(hex: "#6B7280")
    
    // Accent colors for better UI clarity
    static let mtBlue    = Color(hex: "#4A9EFF")  // Primary blue
    static let mtPurple  = Color(hex: "#7B68EE")  // Secondary purple
    static let mtPink    = Color(hex: "#FF6B9D")  // Tertiary pink

    init(hex: String) {
        let h = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: h).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch h.count {
        case 6: (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default: (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(.sRGB,
                  red: Double(r) / 255,
                  green: Double(g) / 255,
                  blue: Double(b) / 255,
                  opacity: Double(a) / 255)
    }
}

// MARK: - Array (stats for real data: μ, σ)

extension Array where Element == Double {
    func avg() -> Double { isEmpty ? 0 : reduce(0, +) / Double(count) }
    func stdDev() -> Double {
        guard count > 1 else { return 0 }
        let m = avg()
        return sqrt(map { pow($0 - m, 2) }.avg())
    }
}

// MARK: - DateFormatter

extension DateFormatter {
    static let monthYear: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "MMMM yyyy"
        return f
    }()
}
