import Foundation
import SwiftUI

// MARK: - String

extension String {
    /// Convenience: nil or empty.
    var isBlank: Bool {
        trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}

// MARK: - Date / ISO8601

extension Date {
    /// Parses an ISO-8601 string with or without fractional seconds.
    static func fromISO8601(_ string: String?) -> Date? {
        guard let string else { return nil }
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let d = f.date(from: string) { return d }
        f.formatOptions = [.withInternetDateTime]
        return f.date(from: string)
    }

    /// "just now" / "2m" / "3h" / "5d" — small relative-time label.
    var shortRelative: String {
        let diff = Date().timeIntervalSince(self)
        if diff < 60      { return "just now" }
        if diff < 3600    { return "\(Int(diff/60))m" }
        if diff < 86400   { return "\(Int(diff/3600))h" }
        return "\(Int(diff/86400))d"
    }
}

// MARK: - View

extension View {
    /// Run an async task on a haptic-confirmed tap. Convenience for follow/like.
    func hapticTap(_ style: HapticService.Style = .selection, action: @escaping () -> Void) -> some View {
        onTapGesture {
            HapticService.trigger(style)
            action()
        }
    }
}
