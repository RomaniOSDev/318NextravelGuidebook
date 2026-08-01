import Foundation
import UserNotifications

enum ReminderScheduler {
    private static let prefix = "trip-reminder-"

    static func requestPermissionIfNeeded(completion: ((Bool) -> Void)? = nil) {
        let center = UNUserNotificationCenter.current()
        center.getNotificationSettings { settings in
            switch settings.authorizationStatus {
            case .authorized, .provisional, .ephemeral:
                DispatchQueue.main.async { completion?(true) }
            case .notDetermined:
                center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
                    DispatchQueue.main.async { completion?(granted) }
                }
            default:
                DispatchQueue.main.async { completion?(false) }
            }
        }
    }

    static func reschedule(destinations: [Destination], daysBefore: Int, enabled: Bool) {
        let center = UNUserNotificationCenter.current()
        center.getPendingNotificationRequests { requests in
            let ids = requests
                .map(\.identifier)
                .filter { $0.hasPrefix(prefix) }
            center.removePendingNotificationRequests(withIdentifiers: ids)

            guard enabled, daysBefore > 0 else { return }

            let calendar = Calendar.current
            for destination in destinations {
                guard !destination.visited, let planned = destination.plannedDate else { continue }
                guard let fireDate = calendar.date(byAdding: .day, value: -daysBefore, to: planned) else { continue }

                var components = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: fireDate)
                if components.hour == nil {
                    components.hour = 9
                    components.minute = 0
                }

                // Skip reminders that would fire in the past.
                if let triggerDate = calendar.date(from: components), triggerDate <= Date() {
                    continue
                }

                let content = UNMutableNotificationContent()
                content.title = "Trip checklist"
                content.body = "\(destination.name): check passport and packing list before departure."
                content.sound = .default

                let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
                let request = UNNotificationRequest(
                    identifier: prefix + destination.id.uuidString,
                    content: content,
                    trigger: trigger
                )
                center.add(request, withCompletionHandler: nil)
            }
        }
    }

    static func cancel(for destinationID: UUID) {
        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(withIdentifiers: [prefix + destinationID.uuidString])
    }
}
