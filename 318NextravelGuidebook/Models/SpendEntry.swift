import Foundation

struct SpendEntry: Identifiable, Codable, Equatable {
    var id: UUID
    var destinationID: UUID
    var title: String
    /// Plain numeric amount — never formatted as currency.
    var amount: Double
    var createdAt: Date

    init(
        id: UUID = UUID(),
        destinationID: UUID,
        title: String,
        amount: Double,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.destinationID = destinationID
        self.title = title
        self.amount = amount
        self.createdAt = createdAt
    }
}
