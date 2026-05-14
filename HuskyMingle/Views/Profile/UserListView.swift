import SwiftUI

/// Generic "list of users" — backs both Followers and Following from any profile.
struct UserListView: View {
    enum Mode {
        case followers, following

        var title: String {
            switch self {
            case .followers: "Followers"
            case .following: "Following"
            }
        }

        func path(userId: String) -> String {
            switch self {
            case .followers: "/users/\(userId)/followers"
            case .following: "/users/\(userId)/following"
            }
        }
    }

    let userId: String
    let mode: Mode

    @State private var edges: [FollowEdge] = []
    @State private var isLoading = false
    @State private var errorMessage: String?

    var body: some View {
        Group {
            if isLoading && edges.isEmpty {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let error = errorMessage, edges.isEmpty {
                ContentUnavailableView {
                    Label("Failed to load", systemImage: "person.2.slash")
                } description: {
                    Text(error)
                } actions: {
                    Button("Retry") { Task { await load() } }
                        .buttonStyle(.borderedProminent)
                        .tint(AppTheme.Colors.primary)
                }
            } else if edges.isEmpty {
                ContentUnavailableView(
                    mode == .followers ? "No followers yet" : "Not following anyone yet",
                    systemImage: "person.2"
                )
            } else {
                List(edges) { edge in
                    if let user = edge.user {
                        NavigationLink {
                            UserProfileView(username: user.username)
                        } label: {
                            UserRowView(user: user)
                        }
                        .listRowSeparator(.hidden)
                        .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                    }
                }
                .listStyle(.plain)
                .refreshable { await load() }
            }
        }
        .navigationTitle(mode.title)
        .navigationBarTitleDisplayMode(.inline)
        .task { await load() }
    }

    private func load() async {
        isLoading = true
        errorMessage = nil
        do {
            edges = try await APIService.shared.getList(
                FollowEdgesResponse.self,
                path: mode.path(userId: userId)
            )
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}

// MARK: - Row

struct UserRowView: View {
    let user: PublicProfile

    var body: some View {
        HStack(spacing: AppTheme.Spacing.sm) {
            AvatarView(initials: user.initials, size: 48)

            VStack(alignment: .leading, spacing: 2) {
                Text(user.displayName)
                    .font(AppTheme.Fonts.subheadline(.semibold))
                Text("@\(user.username)")
                    .font(AppTheme.Fonts.caption())
                    .foregroundColor(.secondary)
                if let university = user.profile?.university {
                    Text(university)
                        .font(AppTheme.Fonts.caption2())
                        .foregroundColor(AppTheme.Colors.primary)
                }
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .contentShape(Rectangle())
    }
}
