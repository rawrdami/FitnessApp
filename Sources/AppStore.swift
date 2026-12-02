import SwiftUI

@MainActor
final class AppStore: ObservableObject {
    static let maxLevel = 4
    static let waterGoal = 2500
    static let calorieGoal = 2200

    private struct Snapshot: Codable {
        var name: String
        var stats: [String: StatState]
        var weightKg: Double
        var waterMl: Int
        var meals: [Meal]
        var dayKey: String
    }

    @Published var name: String { didSet { persist() } }
    @Published private(set) var stats: [StatKind: StatState]
    @Published private(set) var weightKg: Double
    @Published private(set) var waterMl: Int
    @Published private(set) var meals: [Meal]
    private var dayKey: String

    private let key = "fitness.snapshot.v1"

    init() {
        if let data = UserDefaults.standard.data(forKey: key),
           let snap = try? JSONDecoder().decode(Snapshot.self, from: data) {
            name = snap.name
            var s: [StatKind: StatState] = [:]
            for kind in StatKind.allCases { s[kind] = snap.stats[kind.rawValue] ?? StatState() }
            stats = s
            weightKg = snap.weightKg
            waterMl = snap.waterMl
            meals = snap.meals
            dayKey = snap.dayKey
        } else {
            name = "Jason"
            stats = [
                .strength: StatState(level: 3, progress: 0.75, lastSession: Date().addingTimeInterval(-3.5 * 3600)),
                .cardio: StatState(level: 1, progress: 0.8, lastSession: nil),
                .focus: StatState(level: 1, progress: 0.3, lastSession: nil)
            ]
            weightKg = 75
            waterMl = 0
            meals = []
            dayKey = Self.todayKey()
        }
        rolloverIfNeeded()
    }

    // MARK: - Stats

    func state(_ kind: StatKind) -> StatState { stats[kind] ?? StatState() }

    func isMaxed(_ kind: StatKind) -> Bool {
        let s = state(kind)
        return s.level >= Self.maxLevel && s.progress >= 1
    }

    /// 0...1 fill of the recovery ("workout window") bar.
    func windowProgress(_ kind: StatKind, at now: Date = Date()) -> Double {
        guard let last = state(kind).lastSession else { return 1 }
        return min(1, max(0, now.timeIntervalSince(last) / kind.cooldown))
    }

    func isReady(_ kind: StatKind, at now: Date = Date()) -> Bool {
        windowProgress(kind, at: now) >= 1
    }

    func remainingText(_ kind: StatKind, at now: Date = Date()) -> String {
        guard let last = state(kind).lastSession else { return "Ready" }
        let left = max(0, kind.cooldown - now.timeIntervalSince(last))
        if left <= 0 { return "Ready" }
        let h = Int(left) / 3600, m = (Int(left) % 3600) / 60
        return h > 0 ? "\(h)h \(m)m" : "\(max(m, 1))m"
    }

    /// Records a finished session. Returns true when it caused a level-up.
    @discardableResult
    func completeSession(_ kind: StatKind, minutes: Int) -> Bool {
        guard minutes > 0 else { return false }
        var s = state(kind)
        let ready = isReady(kind)
        // Sessions inside the recovery window only count half.
        let gain = (Double(minutes) / 20.0) * 0.34 * (ready ? 1 : 0.5)
        var leveled = false
        s.progress += gain
        while s.progress >= 1 {
            if s.level < Self.maxLevel {
                s.level += 1
                s.progress -= 1
                leveled = true
            } else {
                s.progress = 1
                break
            }
        }
        s.lastSession = Date()
        stats[kind] = s
        persist()
        return leveled
    }

    // MARK: - Body & nutrition

    var caloriesToday: Int { meals.reduce(0) { $0 + $1.calories } }

    func setWeight(_ kg: Double) {
        weightKg = min(max(kg, 30), 250)
        persist()
    }

    func addWater(_ ml: Int) {
        rolloverIfNeeded()
        waterMl = min(max(0, waterMl + ml), 6000)
        persist()
    }

    func addMeal(name: String, calories: Int) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard calories > 0, calories <= 5000 else { return }
        rolloverIfNeeded()
        meals.insert(Meal(name: trimmed.isEmpty ? "Meal" : trimmed, calories: calories), at: 0)
        persist()
    }

    func removeMeal(_ meal: Meal) {
        meals.removeAll { $0.id == meal.id }
        persist()
    }

    func status(at now: Date = Date()) -> HealthStatus {
        let hour = Calendar.current.component(.hour, from: now)
        if caloriesToday > Int(Double(Self.calorieGoal) * 1.2) { return .overfed }
        if hour >= 14 && waterMl < Self.waterGoal / 4 { return .dehydrated }
        if hour >= 14 && caloriesToday < 400 { return .hungry }
        return .healthy
    }

    // MARK: - Housekeeping

    func rolloverIfNeeded() {
        let today = Self.todayKey()
        guard today != dayKey else { return }
        dayKey = today
        waterMl = 0
        meals = []
        persist()
    }

    func resetAll() {
        UserDefaults.standard.removeObject(forKey: key)
        let fresh = AppStore()
        name = fresh.name
        stats = fresh.stats
        weightKg = fresh.weightKg
        waterMl = 0
        meals = []
        dayKey = Self.todayKey()
        persist()
    }

    private static func todayKey() -> String {
        let c = Calendar.current.dateComponents([.year, .month, .day], from: Date())
        return "\(c.year ?? 0)-\(c.month ?? 0)-\(c.day ?? 0)"
    }

    private func persist() {
        var raw: [String: StatState] = [:]
        for (k, v) in stats { raw[k.rawValue] = v }
        let snap = Snapshot(name: name, stats: raw, weightKg: weightKg,
                            waterMl: waterMl, meals: meals, dayKey: dayKey)
        if let data = try? JSONEncoder().encode(snap) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }
}
