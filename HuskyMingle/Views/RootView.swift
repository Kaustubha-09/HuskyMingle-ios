import SwiftUI

/// Top-level router driven by `AppStateManager.route`.
/// Mirrors the Voya pattern — every top-level transition is animated
/// here in one place, never in individual screens.
struct RootView: View {
    @EnvironmentObject var appState: AppStateManager
    @EnvironmentObject var auth: AuthService

    var body: some View {
        ZStack {
            switch appState.route {
            case .splash:
                SplashView()
                    .transition(.opacity)
            case .auth:
                LoginView()
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
            case .onboarding:
                OnboardingView()
                    .transition(.opacity.combined(with: .move(edge: .trailing)))
            case .biometricLock:
                BiometricLockView { appState.unlock() }
                    .transition(.opacity)
            case .main:
                MainTabView()
                    .transition(.opacity.combined(with: .move(edge: .trailing)))
            }
        }
        .animation(.easeInOut(duration: 0.4), value: appState.route)
        .task { await appState.bootstrap() }
        // Re-sync the router whenever auth state shifts (login, logout, onboarding complete, 401).
        .onChange(of: auth.isLoggedIn)     { _, _ in appState.sync() }
        .onChange(of: auth.needsOnboarding) { _, _ in appState.sync() }
    }
}
