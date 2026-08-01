import SwiftUI

enum AppearanceMode: String, CaseIterable, Identifiable, Codable {
    case system
    case dark
    case light

    var id: String { rawValue }

    var title: String {
        switch self {
        case .system: return "System"
        case .dark: return "Dark"
        case .light: return "Light"
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .dark: return .dark
        case .light: return .light
        }
    }
}

enum AccentStyle: String, CaseIterable, Identifiable, Codable {
    case forest
    case ocean
    case ember
    case sand

    var id: String { rawValue }

    var title: String {
        switch self {
        case .forest: return "Forest"
        case .ocean: return "Ocean"
        case .ember: return "Ember"
        case .sand: return "Sand"
        }
    }

    static var current: AccentStyle {
        AccentStyle(rawValue: UserDefaults.standard.string(forKey: "AppPrefs.accentStyle") ?? "") ?? .forest
    }

    var primary: Color {
        switch self {
        case .forest: return Color(red: 0.184, green: 0.667, blue: 0.322)
        case .ocean: return Color(red: 0.16, green: 0.48, blue: 0.78)
        case .ember: return Color(red: 0.86, green: 0.34, blue: 0.24)
        case .sand: return Color(red: 0.74, green: 0.56, blue: 0.30)
        }
    }

    var accent: Color {
        switch self {
        case .forest: return Color(red: 0.349, green: 0.733, blue: 0.459)
        case .ocean: return Color(red: 0.38, green: 0.74, blue: 0.90)
        case .ember: return Color(red: 0.95, green: 0.58, blue: 0.36)
        case .sand: return Color(red: 0.90, green: 0.78, blue: 0.48)
        }
    }
}

enum AwardsSortMode: String, CaseIterable, Identifiable, Codable {
    case defaultOrder
    case unlockedFirst
    case progressFirst

    var id: String { rawValue }

    var title: String {
        switch self {
        case .defaultOrder: return "Default"
        case .unlockedFirst: return "Unlocked first"
        case .progressFirst: return "Near unlock"
        }
    }
}

enum DestinationFilter: String, CaseIterable, Identifiable {
    case all
    case planned
    case visited

    var id: String { rawValue }

    var title: String {
        switch self {
        case .all: return "All"
        case .planned: return "Planned"
        case .visited: return "Visited"
        }
    }
}
