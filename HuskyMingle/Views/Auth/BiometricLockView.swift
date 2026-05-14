import SwiftUI

/// Full-screen lock gate shown when the user opens the app with biometric lock enabled.
/// Calls back to `AppStateManager` via the `onUnlock` closure on success.
struct BiometricLockView: View {
    let onUnlock: () -> Void
    @State private var failed = false

    private let bio = BiometricService.shared

    init(onUnlock: @escaping () -> Void) {
        self.onUnlock = onUnlock
    }

    var body: some View {
        ZStack {
            AppTheme.Colors.brandGradient
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .ignoresSafeArea()

            VStack(spacing: AppTheme.Spacing.xl) {
                Spacer()

                Image(systemName: bio.systemImage)
                    .font(.system(size: 88, weight: .light))
                    .foregroundColor(.white)

                VStack(spacing: AppTheme.Spacing.xs) {
                    Text("HuskyMingle is locked")
                        .font(AppTheme.Fonts.title2(.bold))
                        .foregroundColor(.white)
                    Text("Unlock with \(bio.displayName) to continue")
                        .font(AppTheme.Fonts.subheadline())
                        .foregroundColor(.white.opacity(0.85))
                }

                Spacer()

                Button {
                    Task { await unlock() }
                } label: {
                    Text(failed ? "Try Again" : "Unlock")
                        .font(AppTheme.Fonts.headline())
                        .foregroundColor(AppTheme.Colors.primary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(.white)
                        .clipShape(Capsule())
                }
                .padding(.horizontal, AppTheme.Spacing.xl)
                .padding(.bottom, AppTheme.Spacing.xl)
            }
        }
        .task { await unlock() }
    }

    private func unlock() async {
        let ok = await bio.authenticate(reason: "Unlock HuskyMingle")
        if ok {
            HapticService.trigger(.success)
            await MainActor.run { onUnlock() }
        } else {
            HapticService.trigger(.error)
            failed = true
        }
    }
}
