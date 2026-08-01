import Foundation

enum TripListType: String, Codable, CaseIterable, Identifiable {
    case packing
    case itinerary

    var id: String { rawValue }

    var title: String {
        switch self {
        case .packing: return "Packing"
        case .itinerary: return "Itinerary"
        }
    }
}

enum PackingCategory: String, Codable, CaseIterable, Identifiable {
    case clothing
    case electronics
    case toiletries
    case documents
    case health
    case other

    var id: String { rawValue }

    var title: String {
        switch self {
        case .clothing: return "Clothing"
        case .electronics: return "Electronics"
        case .toiletries: return "Toiletries"
        case .documents: return "Documents"
        case .health: return "Health"
        case .other: return "Other"
        }
    }

    var symbol: String {
        switch self {
        case .clothing: return "tshirt.fill"
        case .electronics: return "headphones"
        case .toiletries: return "drop.fill"
        case .documents: return "doc.text.fill"
        case .health: return "cross.case.fill"
        case .other: return "shippingbox.fill"
        }
    }
}

struct TripItem: Identifiable, Codable, Equatable {
    var id: UUID
    var title: String
    var category: PackingCategory
    var isChecked: Bool

    init(
        id: UUID = UUID(),
        title: String,
        category: PackingCategory = .other,
        isChecked: Bool = false
    ) {
        self.id = id
        self.title = title
        self.category = category
        self.isChecked = isChecked
    }
}

struct TripList: Identifiable, Codable, Equatable {
    var id: UUID
    var title: String
    var type: TripListType
    var items: [TripItem]
    var destinationID: UUID?
    var createdAt: Date
    var completedCounted: Bool

    init(
        id: UUID = UUID(),
        title: String,
        type: TripListType,
        items: [TripItem] = [],
        destinationID: UUID? = nil,
        createdAt: Date = Date(),
        completedCounted: Bool = false
    ) {
        self.id = id
        self.title = title
        self.type = type
        self.items = items
        self.destinationID = destinationID
        self.createdAt = createdAt
        self.completedCounted = completedCounted
    }

    var isFullyChecked: Bool {
        !items.isEmpty && items.allSatisfy(\.isChecked)
    }
}
