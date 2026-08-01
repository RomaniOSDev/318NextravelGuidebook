import Foundation

enum AchievementID: String, Codable, CaseIterable, Identifiable {
    case firstStep
    case worldExplorer
    case readyTraveler
    case powerUser
    case activeUser
    case dedicatedUser
    case threeDayStreak
    case weekLongHabit

    var id: String { rawValue }

    var title: String {
        switch self {
        case .firstStep: return "First Step"
        case .worldExplorer: return "World Explorer"
        case .readyTraveler: return "Ready Traveler"
        case .powerUser: return "Power User"
        case .activeUser: return "Active User"
        case .dedicatedUser: return "Dedicated User"
        case .threeDayStreak: return "Three-Day Streak"
        case .weekLongHabit: return "Week-Long Habit"
        }
    }

    var detail: String {
        switch self {
        case .firstStep: return "Add your first destination"
        case .worldExplorer: return "Add 10 destinations"
        case .readyTraveler: return "Complete a packing checklist"
        case .powerUser: return "Add 50 destinations"
        case .activeUser: return "Mark 10 trips as visited"
        case .dedicatedUser: return "Mark 50 trips as visited"
        case .threeDayStreak: return "Stay active for 3 days"
        case .weekLongHabit: return "Stay active for 7 days"
        }
    }

    var symbolName: String {
        switch self {
        case .firstStep: return "flag.fill"
        case .worldExplorer: return "globe.americas.fill"
        case .readyTraveler: return "suitcase.fill"
        case .powerUser: return "bolt.fill"
        case .activeUser: return "airplane.circle.fill"
        case .dedicatedUser: return "trophy.fill"
        case .threeDayStreak: return "flame.fill"
        case .weekLongHabit: return "calendar.badge.checkmark"
        }
    }

    var targetValue: Int {
        switch self {
        case .firstStep: return 1
        case .worldExplorer: return 10
        case .readyTraveler: return 1
        case .powerUser: return 50
        case .activeUser: return 10
        case .dedicatedUser: return 50
        case .threeDayStreak: return 3
        case .weekLongHabit: return 7
        }
    }

    func currentValue(in store: AppDataStore) -> Int {
        switch self {
        case .firstStep, .worldExplorer, .powerUser:
            return store.destinationsAdded
        case .readyTraveler:
            return store.checklistsCompleted
        case .activeUser, .dedicatedUser:
            return store.tripsCompleted
        case .threeDayStreak, .weekLongHabit:
            return store.streakDays
        }
    }

    func progress(in store: AppDataStore) -> Double {
        min(1, Double(currentValue(in: store)) / Double(max(targetValue, 1)))
    }
}
