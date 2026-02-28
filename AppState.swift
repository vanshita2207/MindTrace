import SwiftUI

// MARK: - App State (single source of truth, local storage, SI from real data per spec)

final class AppState: ObservableObject {
    @Published var screen: Screen = .cinematic
    @Published var sessions: [SessionResult] = []

    var pendingSleep:            SessionResult.SleepTag  = .average
    var pendingStress:           SessionResult.StressTag = .medium
    var pendingReactionTimes:    [Double] = []
    var pendingMemoryLevels:     Int    = 0
    var pendingMemoryScore:      Double = 0
    var pendingMemoryErrors:     Int    = 0
    var pendingFocusHits:        Int    = 0
    var pendingFocusMisses:      Int    = 0
    var pendingFocusFalseTaps:   Int    = 0
    var pendingFocusResponseTimes: [Double] = []
    var pendingFocusDriftSamples: [Double] = []
    var pendingFocusMeanDrift:   Double = 0
    var pendingFocusDriftVariance: Double = 0
    var pendingFocusMaxDrift:    Double = 0

    enum Screen {
        case cinematic, dashboard, intro, reaction, memory, focus, focusDrift, analytics, calibrations, todaysClarity
        case orbitDashboard, orbitCalibration, orbitResult
    }

    var baseline: (reaction: Double, memory: Double, focus: Double, clarity: Double)? {
        let r = Array(sessions.suffix(10))
        guard r.count >= 3 else { return nil }
        return (r.map(\.reactionAvg).avg(),
                r.map(\.memoryScore).avg(),
                r.map(\.focusAccuracy).avg(),
                r.map(\.clarityScore).avg())
    }

    private var baselineSessions: [SessionResult] {
        let n = min(3, sessions.count)
        guard n >= 1 else { return [] }
        return Array(sessions.prefix(n))
    }

    /// Stability Index: SI = 0.4*R + 0.35*F + 0.25*M (real data only)
    var stabilityIndex: Double? {
        guard sessions.count >= 2 else { return nil }
        return computedSI(using: sessions)
    }

    private func computedSI(using list: [SessionResult]) -> Double? {
        guard let last = list.last, list.count >= 1 else { return nil }
        let base = Array(list.prefix(min(3, list.count - 1)))
        let baseForBaseline = base.isEmpty ? [last] : base
        let rSigmaBase = baseForBaseline.map(\.reactionVariability).avg()
        let rSigmaCur = last.reactionVariability
        let R: Double = rSigmaBase > 0
            ? max(0, min(100, 100 - (rSigmaCur / rSigmaBase) * 100))
            : (last.reactionTimes.count >= 2 ? 100 : 50)
        let focusScore: Double = {
            if let meanDrift = last.focusMeanDrift, meanDrift >= 0 {
                let maxD = last.focusMaxDrift ?? 50
                let norm = min(100, max(0, (maxD - meanDrift) / max(maxD, 1) * 50 + 50))
                return max(0, min(100, 100 - norm))
            }
            return last.focusAccuracy * 100
        }()
        let F = max(0, min(100, focusScore))
        let memConsistency = baseForBaseline.count >= 2 ? (1 - (baseForBaseline.map(\.memoryScore).stdDev() * 0.5)) : 1.0
        let M = max(0, min(100, last.memoryScore * 100 * max(0.5, memConsistency)))
        return 0.4 * R + 0.35 * F + 0.25 * M
    }

    var stabilityTrend: String {
        guard let cur = stabilityIndex, sessions.count >= 2,
              let prev = computedSI(using: Array(sessions.dropLast())) else { return "Stable" }
        if cur >= prev + 2 { return "Improving" }
        if cur <= prev - 2 { return "Declining" }
        return "Stable"
    }

    var reactionStabilityScore: Double? {
        guard let last = sessions.last, !baselineSessions.isEmpty else { return nil }
        let base = baselineSessions
        let rSigmaBase = base.map(\.reactionVariability).avg()
        let rSigmaCur = last.reactionVariability
        guard rSigmaBase > 0 else { return last.reactionTimes.count >= 2 ? 100 : 50 }
        return max(0, min(100, 100 - (rSigmaCur / rSigmaBase) * 100))
    }
    var focusStabilityScore: Double? {
        guard let last = sessions.last else { return nil }
        if let meanDrift = last.focusMeanDrift, meanDrift >= 0 {
            let maxD = last.focusMaxDrift ?? 50
            let norm = min(100, max(0, (maxD - meanDrift) / max(maxD, 1) * 50 + 50))
            return max(0, min(100, 100 - norm))
        }
        return last.focusAccuracy * 100
    }
    var memoryStabilityScore: Double? {
        sessions.last.map { max(0, min(100, $0.memoryScore * 100)) }
    }

    var todayWeather: CognitiveWeather {
        guard let last = sessions.last, let base = baseline else { return .noData }
        var d = 0
        if last.reactionAvg   > base.reaction * 1.12 { d += 1 }
        if last.memoryScore   < base.memory   * 0.88 { d += 1 }
        if last.focusAccuracy < base.focus    * 0.88 { d += 1 }
        switch d {
        case 0:  return .clear
        case 1:  return .slightlyClouded
        case 2:  return .variable
        default: return .fatigued
        }
    }

    var hasCompletedToday: Bool {
        guard let last = sessions.last else { return false }
        return Calendar.current.isDateInToday(last.date)
    }

    func commitSession() {
        let rt = pendingReactionTimes
        let frt = pendingFocusResponseTimes
        let totalF = pendingFocusHits + pendingFocusMisses + pendingFocusFalseTaps
        let focAcc = totalF == 0 ? 0.0
            : Double(pendingFocusHits) / Double(max(pendingFocusHits + pendingFocusFalseTaps, 1))
        let hasDrift = !pendingFocusDriftSamples.isEmpty
        let s = SessionResult(
            date: Date(),
            reactionTimes: rt,
            reactionAvg: rt.isEmpty ? 300 : rt.avg(),
            reactionVariability: rt.stdDev(),
            reactionBest: rt.min() ?? 300,
            memoryLevelsCompleted: pendingMemoryLevels,
            memoryScore: max(0, min(1, pendingMemoryScore)),
            memoryErrors: pendingMemoryErrors,
            focusHits: pendingFocusHits,
            focusMisses: pendingFocusMisses,
            focusFalseTaps: pendingFocusFalseTaps,
            focusAccuracy: max(0, min(1, focAcc)),
            focusAvgResponseTime: frt.isEmpty ? 0 : frt.avg(),
            focusDriftSamples: hasDrift ? pendingFocusDriftSamples : nil,
            focusMeanDrift: hasDrift ? pendingFocusMeanDrift : nil,
            focusDriftVariance: hasDrift ? pendingFocusDriftVariance : nil,
            focusMaxDrift: hasDrift ? pendingFocusMaxDrift : nil,
            sleepTag: pendingSleep,
            stressTag: pendingStress,
            timeOfDay: SessionResult.TimeOfDay.current()
        )
        sessions.append(s)
        save()
        resetPending()
    }

    private func resetPending() {
        pendingReactionTimes = []
        pendingMemoryLevels = 0
        pendingMemoryScore = 0
        pendingMemoryErrors = 0
        pendingFocusHits = 0
        pendingFocusMisses = 0
        pendingFocusFalseTaps = 0
        pendingFocusResponseTimes = []
        pendingFocusDriftSamples = []
        pendingFocusMeanDrift = 0
        pendingFocusDriftVariance = 0
        pendingFocusMaxDrift = 0
    }

    func save() {
        if let d = try? JSONEncoder().encode(sessions) {
            UserDefaults.standard.set(d, forKey: "mt_v3_sessions")
        }
    }

    func load() {
        if let d = UserDefaults.standard.data(forKey: "mt_v3_sessions"),
           let dec = try? JSONDecoder().decode([SessionResult].self, from: d) {
            sessions = dec
        }
    }

    func loadDemo() {
        let cal = Calendar.current
        let rBase = Double.random(in: 265...310)
        let mBase = Double.random(in: 0.70...0.88)
        let fBase = Double.random(in: 0.74...0.90)
        var demo: [SessionResult] = []
        for i in 0..<12 {
            let date = cal.date(byAdding: .day, value: -i, to: Date())!
            let sl: SessionResult.SleepTag = [.good, .good, .average, .poor].randomElement()!
            let st: SessionResult.StressTag = [.low, .medium, .medium, .high].randomElement()!
            let sMod = sl == .good ? -20.0 : (sl == .poor ? 40.0 : 0)
            let tMod = st == .high ? 25.0 : (st == .low ? -10.0 : 0)
            let rv = rBase + sMod + tMod + Double.random(in: -15...15)
            let rts = (0..<7).map { _ in rv + Double.random(in: -30...30) }
            demo.append(SessionResult(
                date: date,
                reactionTimes: rts,
                reactionAvg: rts.avg(),
                reactionVariability: rts.stdDev(),
                reactionBest: rts.min()!,
                memoryLevelsCompleted: Int.random(in: 3...9),
                memoryScore: min(1, mBase + (sl == .good ? 0.06 : -0.06) + Double.random(in: -0.08...0.08)),
                memoryErrors: Int.random(in: 0...4),
                focusHits: Int.random(in: 14...28),
                focusMisses: Int.random(in: 0...5),
                focusFalseTaps: Int.random(in: 0...4),
                focusAccuracy: min(1, fBase + (st == .low ? 0.06 : -0.05) + Double.random(in: -0.07...0.07)),
                focusAvgResponseTime: Double.random(in: 270...530),
                focusDriftSamples: nil,
                focusMeanDrift: nil,
                focusDriftVariance: nil,
                focusMaxDrift: nil,
                sleepTag: sl,
                stressTag: st,
                timeOfDay: [.morning, .afternoon, .evening, .night].randomElement()!
            ))
        }
        sessions = demo.reversed()
        save()
    }
}
