import SwiftUI

struct PostCardView: View {
    let post: Post
    private let huskyRed = Color(red: 139/255, green: 0, blue: 0)

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Author row
            HStack(spacing: 10) {
                AvatarView(initials: post.author?.initials ?? "?", size: 40)
                VStack(alignment: .leading, spacing: 2) {
                    Text(post.author?.displayName ?? "Unknown")
                        .font(.subheadline.weight(.semibold))
                    Text("@\(post.author?.username ?? "user") · \(timeAgo(post.createdAt))")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Spacer()
                Image(systemName: "ellipsis")
                    .foregroundColor(.secondary)
            }

            // Content
            Text(post.content)
                .font(.body)
                .lineLimit(6)

            // Hashtags
            if !post.hashtags.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(post.hashtags.prefix(5), id: \.self) { tag in
                            Text("#\(tag)")
                                .font(.caption.weight(.medium))
                                .foregroundColor(huskyRed)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(huskyRed.opacity(0.08))
                                .cornerRadius(8)
                        }
                    }
                }
            }

            Divider()

            // Action bar
            HStack(spacing: 24) {
                actionButton(icon: post.isLiked == true ? "heart.fill" : "heart",
                             label: "\(post.likeCount)",
                             color: post.isLiked == true ? .red : .secondary)
                actionButton(icon: "bubble.right", label: "\(post.commentCount)", color: .secondary)
                actionButton(icon: "arrow.2.squarepath", label: "Share", color: .secondary)
                Spacer()
                actionButton(icon: "bookmark", label: "", color: .secondary)
            }
        }
        .padding(16)
        .background(Color(.systemBackground))
        .cornerRadius(14)
        .shadow(color: .black.opacity(0.06), radius: 6, x: 0, y: 2)
    }

    @ViewBuilder
    private func actionButton(icon: String, label: String, color: Color) -> some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
            if !label.isEmpty {
                Text(label)
                    .font(.caption)
            }
        }
        .foregroundColor(color)
    }

    private func timeAgo(_ isoString: String) -> String {
        let isoFormatter = ISO8601DateFormatter()
        isoFormatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        guard let date = isoFormatter.date(from: isoString) else {
            // Try without fractional seconds
            isoFormatter.formatOptions = [.withInternetDateTime]
            guard let d = isoFormatter.date(from: isoString) else { return "" }
            return relativeString(from: d)
        }
        return relativeString(from: date)
    }

    private func relativeString(from date: Date) -> String {
        let diff = Date().timeIntervalSince(date)
        if diff < 60 { return "just now" }
        if diff < 3600 { return "\(Int(diff/60))m" }
        if diff < 86400 { return "\(Int(diff/3600))h" }
        return "\(Int(diff/86400))d"
    }
}

struct AvatarView: View {
    let initials: String
    let size: CGFloat
    private let huskyRed = Color(red: 139/255, green: 0, blue: 0)
    private let gold = Color(red: 255/255, green: 215/255, blue: 0)

    var body: some View {
        ZStack {
            Circle().fill(huskyRed)
            Text(initials)
                .font(.system(size: size * 0.35, weight: .bold))
                .foregroundColor(gold)
        }
        .frame(width: size, height: size)
    }
}
