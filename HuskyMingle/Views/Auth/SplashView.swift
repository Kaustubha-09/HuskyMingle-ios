import SwiftUI

/// Brand splash. Shown while AppStateManager bootstraps + restores session.
/// The iOS launch screen (Info.plist UIColorName = AccentColor) renders the
/// same husky-red background first, so the handoff to this view is seamless.
struct SplashView: View {
    @State private var pulse = false

    var body: some View {
        ZStack {
            AppTheme.Colors.brandGradient
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .ignoresSafeArea()

            VStack(spacing: AppTheme.Spacing.lg) {
                HuskyMingleLogoView(size: 130, showWordmark: false)
                    .scaleEffect(pulse ? 1.05 : 1.0)
                    .animation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true), value: pulse)

                VStack(spacing: AppTheme.Spacing.xs) {
                    Text("HuskyMingle")
                        .font(.system(size: 36, weight: .black, design: .rounded))
                        .foregroundColor(.white)
                    Text("Connect with Northeastern")
                        .font(AppTheme.Fonts.subheadline())
                        .foregroundColor(.white.opacity(0.85))
                }
            }
        }
        .onAppear { pulse = true }
    }
}

#Preview {
    SplashView()
}
