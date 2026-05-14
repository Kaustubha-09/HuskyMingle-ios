import UIKit

/// Lightweight haptic helper. Calls map to the four common UIKit feedback
/// generators so the rest of the app doesn't need to know about them.
enum HapticService {

    enum Style {
        case selection   // a single tab/picker change
        case success     // confirming a positive action (follow, post, send)
        case error       // confirming a failed action
        case soft        // light tap (long-press / minor confirmation)
        case rigid       // firm tap (irreversible action)
    }

    static func trigger(_ style: Style) {
        switch style {
        case .selection:
            UISelectionFeedbackGenerator().selectionChanged()
        case .success:
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        case .error:
            UINotificationFeedbackGenerator().notificationOccurred(.error)
        case .soft:
            UIImpactFeedbackGenerator(style: .soft).impactOccurred()
        case .rigid:
            UIImpactFeedbackGenerator(style: .rigid).impactOccurred()
        }
    }
}
