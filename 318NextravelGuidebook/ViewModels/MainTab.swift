import Foundation

enum MainTab: Int, CaseIterable, Identifiable {
    case destinations
    case packGo
    case awards
    case settings

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .destinations: return "Trips"
        case .packGo: return "Pack"
        case .awards: return "Awards"
        case .settings: return "Settings"
        }
    }

    var symbol: String {
        switch self {
        case .destinations: return "airplane"
        case .packGo: return "suitcase.fill"
        case .awards: return "medal.fill"
        case .settings: return "gearshape.fill"
        }
    }
}

enum PackGoSegment: String, CaseIterable, Identifiable {
    case packing
    case itinerary
    case phrases

    var id: String { rawValue }

    var title: String {
        switch self {
        case .packing: return "Packing"
        case .itinerary: return "Itinerary"
        case .phrases: return "Phrases"
        }
    }
}
