import SwiftUI

/// Segmented mode picker. Wraps an @AppStorage-backed enum so any screen can read
/// the user's current mode without a parent observable.
struct ModeSwitcher: View {
    @AppStorage(HMMode.storageKey) private var rawMode: String = HMMode.study.rawValue

    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
            HStack(spacing: 6) {
                Image(systemName: "sparkles")
                    .foregroundColor(AppTheme.Colors.primary)
                Text("I'm here to find a…")
                    .font(AppTheme.Fonts.caption(.semibold))
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: AppTheme.Spacing.xs) {
                    ForEach(HMMode.allCases) { mode in
                        ModePill(mode: mode, isSelected: rawMode == mode.rawValue) {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                                rawMode = mode.rawValue
                            }
                        }
                    }
                }
                .padding(.horizontal)
            }
        }
    }
}

private struct ModePill: View {
    let mode: HMMode
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 6) {
                Image(systemName: mode.systemImage)
                    .font(.caption.weight(.semibold))
                Text(mode.verboseLabel)
                    .font(AppTheme.Fonts.caption(.semibold))
            }
            .padding(.horizontal, AppTheme.Spacing.md)
            .padding(.vertical, AppTheme.Spacing.xs + 2)
            .foregroundColor(isSelected ? .white : AppTheme.Colors.primary)
            .background(isSelected ? AppTheme.Colors.primary : AppTheme.Colors.primarySoft)
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

/// Compact read-only badge — used on UserProfileView to show another user's mode.
struct ModeBadge: View {
    let mode: HMMode

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: mode.systemImage)
            Text(mode.verboseLabel)
        }
        .font(AppTheme.Fonts.caption(.semibold))
        .foregroundColor(AppTheme.Colors.primary)
        .padding(.horizontal, AppTheme.Spacing.sm)
        .padding(.vertical, 4)
        .overlay(Capsule().stroke(AppTheme.Colors.primary, lineWidth: 1.2))
    }
}
