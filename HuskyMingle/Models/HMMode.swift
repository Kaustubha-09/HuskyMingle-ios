import SwiftUI

/// The HuskyMingle "what are you here for?" mode.
///
/// **This is the differentiator** — a single `.edu`-verified identity can present
/// itself differently depending on context. Inspired by Bumble's BFF / Bizz mode
/// switcher, adapted for the academic context (study / project / friend / network).
///
/// Currently persisted **client-side only** via `@AppStorage`. To wire across
/// devices and into the matching algorithm we'd need a `mode` column on the
/// Profile model (Prisma) + a PATCH /users/profile update. Tracked in roadmap.
enum HMMode: String, CaseIterable, Identifiable {
    case study   // looking for a study partner / classmate
    case project // looking for a project collaborator (hackathon, side-project, capstone)
    case friend  // looking to make friends on campus
    case network // looking for professional connections / co-op leads

    var id: String { rawValue }

    var label: String {
        switch self {
        case .study:   "Study"
        case .project: "Project"
        case .friend:  "Friend"
        case .network: "Network"
        }
    }

    var verboseLabel: String {
        switch self {
        case .study:   "Study buddy"
        case .project: "Project partner"
        case .friend:  "New friends"
        case .network: "Networking"
        }
    }

    var systemImage: String {
        switch self {
        case .study:   "book.closed.fill"
        case .project: "hammer.fill"
        case .friend:  "person.2.fill"
        case .network: "briefcase.fill"
        }
    }
}

/// Convenience to read the user's current mode from anywhere.
/// Use `@AppStorage(HMMode.storageKey) var mode = HMMode.study.rawValue` in views.
extension HMMode {
    static let storageKey = "hm_current_mode"
}
