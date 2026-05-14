import SwiftUI

@main
struct HuskyMingleApp: App {
    @StateObject private var auth: AuthService
    @StateObject private var appState: AppStateManager

    init() {
        let auth = AuthService()
        // Both StateObjects are initialized exactly once here, sharing the
        // same `auth` instance. Initializing them via the field-default would
        // create two separate AuthServices.
        _auth     = StateObject(wrappedValue: auth)
        _appState = StateObject(wrappedValue: AppStateManager(auth: auth))
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(auth)
                .environmentObject(appState)
        }
    }
}
