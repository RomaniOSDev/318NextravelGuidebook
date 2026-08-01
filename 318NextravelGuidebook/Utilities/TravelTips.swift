import Foundation

enum TravelTips {
    private static let tips: [String] = [
        "Pack a photocopy of your passport separately from the original.",
        "Charge devices overnight before an early departure.",
        "Put liquids in a clear pouch before airport security.",
        "Save offline maps for your first day in a new city.",
        "Wear your bulkiest shoes on travel day to free suitcase space.",
        "Keep a small first-aid kit in your carry-on.",
        "Photograph your luggage before checking it in.",
        "Confirm hotel check-in time the day before you arrive.",
        "Roll soft clothes to reduce wrinkles and save space.",
        "Leave one packing cube half-empty for souvenirs.",
        "Note local emergency numbers before you land.",
        "Keep snacks and a refillable bottle handy on long transfers."
    ]

    static func tip(for date: Date = Date()) -> String {
        let day = Calendar.current.ordinality(of: .day, in: .year, for: date) ?? 1
        return tips[day % tips.count]
    }
}
