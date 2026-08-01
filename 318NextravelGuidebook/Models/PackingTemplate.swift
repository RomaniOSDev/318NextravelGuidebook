import Foundation

enum PackingTemplate: String, CaseIterable, Identifiable {
    case beach
    case city
    case winter

    var id: String { rawValue }

    var title: String {
        switch self {
        case .beach: return "Beach"
        case .city: return "City"
        case .winter: return "Winter"
        }
    }

    var symbol: String {
        switch self {
        case .beach: return "sun.max.fill"
        case .city: return "building.2.fill"
        case .winter: return "snowflake"
        }
    }

    var defaultListTitle: String {
        "\(title) Pack"
    }

    var items: [TripItem] {
        switch self {
        case .beach:
            return [
                TripItem(title: "Passport / ID", category: .documents),
                TripItem(title: "Swimwear", category: .clothing),
                TripItem(title: "Sunscreen", category: .toiletries),
                TripItem(title: "Sunglasses", category: .other),
                TripItem(title: "Flip-flops", category: .clothing),
                TripItem(title: "Phone charger", category: .electronics),
                TripItem(title: "Light jacket", category: .clothing),
                TripItem(title: "Reusable water bottle", category: .other)
            ]
        case .city:
            return [
                TripItem(title: "Passport / ID", category: .documents),
                TripItem(title: "Comfortable walking shoes", category: .clothing),
                TripItem(title: "City map / offline maps", category: .electronics),
                TripItem(title: "Power bank", category: .electronics),
                TripItem(title: "Adapter plug", category: .electronics),
                TripItem(title: "Toiletry kit", category: .toiletries),
                TripItem(title: "Day bag", category: .other),
                TripItem(title: "Medications", category: .health)
            ]
        case .winter:
            return [
                TripItem(title: "Passport / ID", category: .documents),
                TripItem(title: "Warm coat", category: .clothing),
                TripItem(title: "Thermal layers", category: .clothing),
                TripItem(title: "Gloves & scarf", category: .clothing),
                TripItem(title: "Waterproof boots", category: .clothing),
                TripItem(title: "Lip balm", category: .toiletries),
                TripItem(title: "Phone charger", category: .electronics),
                TripItem(title: "Hand warmers", category: .health)
            ]
        }
    }
}
