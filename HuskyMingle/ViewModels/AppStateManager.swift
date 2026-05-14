import SwiftUI

/// Root state machine — drives which top-level view is shown.
@MainActor
final class AppStateManager: ObservableObject {

    enum Route: Equatable {
        case splash
        case auth
        case onboarding
        case biometricLock
        case main
    }

    @Published private(set) var route: Route = .splash

    private let auth: AuthService

    init(auth: AuthService) {
        self.auth = auth
    }

    /// Called once on app launch from HuskyMingleApp.
    func bootstrap() async {
        // Hold the SwiftUI splash long enough that it's visible after the
        // iOS launch screen dismisses (~500-800ms on simulator).
        try? await Task.sleep(for: .milliseconds(1400))

        await auth.restoreSession()
        await MainActor.run { sync() }
    }

    /// Sync the route to whatever the AuthService currently says.
    func sync() {
        if !auth.isLoggedIn {
            route = .auth
        } else if auth.needsOnboarding {
            route = .onboarding
        } else if BiometricSettings.isEnabled && BiometricService.shared.isAvailable {
            // Lock newly-logged-in users until they prove themselves with biometrics.
            route = .biometricLock
        } else {
            route = .main
        }
    }

    /// Called by BiometricLockView after a successful Face/Touch ID prompt.
    func unlock() {
        route = .main
    }
}
