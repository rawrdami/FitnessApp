import SwiftUI

enum StatKind: String, Codable, CaseIterable, Identifiable {
    case strength, cardio, focus
    var id: String { rawValue }

    var title: String {
        switch self {
        case .strength: return "Strength Workout"
        case .cardio: return "Cardio Workout"
        case .focus: return "Focus"
        }
    }
    var icon: String {
        switch self {
        case .strength: return "heart.fill"
        case .cardio: return "bolt.fill"
        case .focus: return "eye.fill"
        }
    }
    var color: Color {
        switch self {
        case .strength: return Theme.strength
        case .cardio: return Theme.cardio
        case .focus: return Theme.focus
        }
    }
    var verb: String {
        switch self {
        case .strength: return "Lift"
        case .cardio: return "Run"
        case .focus: return "Meditate"
        }
    }
    /// Recovery time before the next session counts again.
    var cooldown: TimeInterval {
        switch self {
        case .strength: return 6 * 3600
        case .cardio: return 4 * 3600
        case .focus: return 2 * 3600
        }
    }
}

struct StatState: Codable, Equatable {
    var level: Int = 1
    var progress: Double = 0
    var lastSession: Date?
}

struct Meal: Codable, Identifiable, Equatable {
    var id = UUID()
    var name: String
    var calories: Int
    var date = Date()
}

enum HealthStatus {
    case healthy, hungry, dehydrated, overfed

    var label: String {
        switch self {
        case .healthy: return "Healthy"
        case .hungry: return "Hungry"
        case .dehydrated: return "Dehydrated"
        case .overfed: return "Overfed"
        }
    }
    var color: Color {
        switch self {
        case .healthy: return Theme.healthy
        case .hungry, .dehydrated: return Theme.warning
        case .overfed: return Theme.danger
        }
    }
}
