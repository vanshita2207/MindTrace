import SwiftUI

// MARK: - Session Result (local storage, Codable — per spec: real behavioral data only)

struct SessionResult: Codable, Identifiable {
    var id: UUID = UUID()
    var date: Date
    // Reaction: real tap timestamps → mean, σ, best
    var reactionTimes: [Double]
    var reactionAvg: Double
    var reactionVariability: Double
    var reactionBest: Double
    // Memory: accuracy, levels, errors from actual input
    var memoryLevelsCompleted: Int
    var memoryScore: Double
    var memoryErrors: Int
    // Focus (tap-based)
    var focusHits: Int
    var focusMisses: Int
    var focusFalseTaps: Int
    var focusAccuracy: Double
    var focusAvgResponseTime: Double
    // Focus drift (finger-in-circle): distance-from-center samples
    var focusDriftSamples: [Double]?
    var focusMeanDrift: Double?
    var focusDriftVariance: Double?
    var focusMaxDrift: Double?
    // Context
    var sleepTag: SleepTag
    var stressTag: StressTag
    var timeOfDay: TimeOfDay

    enum SleepTag: String, Codable, CaseIterable { case good = "Good", average = "Average", poor = "Poor" }
    enum StressTag: String, Codable, CaseIterable { case low = "Low", medium = "Medium", high = "High" }
    enum TimeOfDay: String, Codable {
        case morning = "Morning", afternoon = "Afternoon", evening = "Evening", night = "Night"
        static func current() -> TimeOfDay {
            switch Calendar.current.component(.hour, from: Date()) {
            case 5..<12:  return .morning
            case 12..<17: return .afternoon
            case 17..<21: return .evening
            default:      return .night
            }
        }
    }

    /// Composite 0–100 (fallback when Stability Index not yet computed)
    var clarityScore: Double {
        let r = max(0, min(1, 1 - ((reactionAvg - 200) / 400)))
        return (r * 0.33 + memoryScore * 0.33 + focusAccuracy * 0.34) * 100
    }
}

// MARK: - Cognitive Weather (derived from session vs baseline)

enum CognitiveWeather: String {
    case clear = "Clear"
    case slightlyClouded = "Slightly Clouded"
    case variable = "Variable"
    case fatigued = "Fatigued"
    case noData = "—"

    var icon: String {
        switch self {
        case .clear:           return "sun.max.fill"
        case .slightlyClouded: return "cloud.sun.fill"
        case .variable:        return "cloud.fill"
        case .fatigued:        return "cloud.heavyrain.fill"
        case .noData:          return "moon.stars.fill"
        }
    }
    var gradient: [Color] {
        switch self {
        case .clear:           return [.mtAccentG, Color(hex: "#D4D4D4")]
        case .slightlyClouded: return [.mtAccentY, Color(hex: "#A9A9A9")]
        case .variable:        return [Color(hex: "#B8B8B8"), Color(hex: "#808080")]
        case .fatigued:        return [.mtAccentR, Color(hex: "#696969")]
        case .noData:          return [.mtMuted, Color(hex: "#4A4A4A")]
        }
    }
    var narrative: String {
        switch self {
        case .clear:           return "Your clarity is steady within your usual range."
        case .slightlyClouded: return "Slight variability detected vs your recent norm."
        case .variable:        return "Focus shows more fluctuation than typical today."
        case .fatigued:        return "Multiple signals suggest reduced mental clarity."
        case .noData:          return "Complete your first session to begin tracking."
        }
    }
}
