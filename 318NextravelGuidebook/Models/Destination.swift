import Foundation

struct Destination: Identifiable, Codable, Equatable {
    var id: UUID
    var name: String
    var country: String
    var note: String
    var plannedDate: Date?
    var visited: Bool
    var createdAt: Date
    /// Optional spend ceiling as a plain number (no currency).
    var spendLimit: Double?

    init(
        id: UUID = UUID(),
        name: String,
        country: String,
        note: String = "",
        plannedDate: Date? = nil,
        visited: Bool = false,
        createdAt: Date = Date(),
        spendLimit: Double? = nil
    ) {
        self.id = id
        self.name = name
        self.country = country
        self.note = note
        self.plannedDate = plannedDate
        self.visited = visited
        self.createdAt = createdAt
        self.spendLimit = spendLimit
    }

    enum CodingKeys: String, CodingKey {
        case id, name, country, note, plannedDate, visited, createdAt, spendLimit
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(UUID.self, forKey: .id)
        name = try c.decode(String.self, forKey: .name)
        country = try c.decode(String.self, forKey: .country)
        note = try c.decodeIfPresent(String.self, forKey: .note) ?? ""
        plannedDate = try c.decodeIfPresent(Date.self, forKey: .plannedDate)
        visited = try c.decodeIfPresent(Bool.self, forKey: .visited) ?? false
        createdAt = try c.decodeIfPresent(Date.self, forKey: .createdAt) ?? Date()
        spendLimit = try c.decodeIfPresent(Double.self, forKey: .spendLimit)
    }

    /// Days until planned date. Negative if past. Nil if none / visited.
    var daysUntilTrip: Int? {
        guard !visited, let plannedDate else { return nil }
        let start = Calendar.current.startOfDay(for: Date())
        let end = Calendar.current.startOfDay(for: plannedDate)
        return Calendar.current.dateComponents([.day], from: start, to: end).day
    }

    var countdownLabel: String? {
        guard let days = daysUntilTrip else { return nil }
        if days > 1 { return "\(days) DAYS LEFT" }
        if days == 1 { return "1 DAY LEFT" }
        if days == 0 { return "TODAY" }
        return "DEPARTED"
    }
}
