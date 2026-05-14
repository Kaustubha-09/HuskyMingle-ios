import SwiftUI

/// Branded avatar — shows initials on a husky-red disc.
/// Used as the fallback when an image URL is missing or fails to load.
struct AvatarView: View {
    let initials: String
    let size: CGFloat

    var body: some View {
        ZStack {
            Circle().fill(AppTheme.Colors.brandGradient)
            Text(initials)
                .font(.system(size: size * 0.35, weight: .bold, design: .rounded))
                .foregroundColor(AppTheme.Colors.gold)
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

/// Avatar that prefers a remote image and falls back to initials.
struct RemoteAvatarView: View {
    let url: String?
    let initials: String
    let size: CGFloat

    var body: some View {
        AsyncCachedImage(urlString: url) {
            AvatarView(initials: initials, size: size)
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
    }
}
