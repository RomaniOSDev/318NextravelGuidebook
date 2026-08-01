import SwiftUI

extension Color {
    /// Theme-aware brand primary (follows AccentStyle).
    static var appPrimary: Color { AccentStyle.current.primary }

    /// Theme-aware brand accent (follows AccentStyle).
    static var appAccent: Color { AccentStyle.current.accent }
}
