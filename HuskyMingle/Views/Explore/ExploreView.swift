import SwiftUI

struct ExploreView: View {
    @State private var matches: [MatchUser] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var followingIds: Set<String> = []

    private let huskyRed = Color(red: 139/255, green: 0, blue: 0)
    private let gold = Color(red: 255/255, green: 215/255, blue: 0)

    var body: some View {
        NavigationStack {
            Group {
                if isLoading && matches.isEmpty {
                    ProgressView("Finding Huskies...")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if let error = errorMessage, matches.isEmpty {
                    ContentUnavailableView {
                        Label("Unable to Load", systemImage: "person.2.slash")
                    } description: {
                        Text(error)
                    } actions: {
                        Button("Retry") { Task { await loadMatches() } }
                            .buttonStyle(.borderedProminent).tint(huskyRed)
                    }
                } else {
                    ScrollView {
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                            ForEach(matches) { match in
                                MatchCard(match: match, isFollowing: followingIds.contains(match.id)) {
                                    await toggleFollow(match)
                                }
                            }
                        }
                        .padding()
                    }
                    .refreshable { await loadMatches() }
                }
            }
            .navigationTitle("Explore")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    NavigationLink { SearchView() } label: {
                        Image(systemName: "magnifyingglass").foregroundColor(huskyRed)
                    }
                }
            }
        }
        .task { await loadMatches() }
    }

    private func loadMatches() async {
        isLoading = true
        errorMessage = nil
        do {
            let response: MatchesResponse = try await APIService.shared.get("/matching/recommendations")
            matches = response.resolved
            followingIds = Set(matches.compactMap { $0.isFollowing == true ? $0.id : nil })
        } catch {
            do {
                let direct: [MatchUser] = try await APIService.shared.get("/matching/recommendations")
                matches = direct
            } catch {
                errorMessage = error.localizedDescription
            }
        }
        isLoading = false
    }

    private func toggleFollow(_ match: MatchUser) async {
        let path = followingIds.contains(match.id) ? "/users/\(match.id)/unfollow" : "/users/\(match.id)/follow"
        struct Empty: Decodable {}
        struct EmptyBody: Encodable {}
        do {
            let _: Empty = try await APIService.shared.post(path, body: EmptyBody())
            if followingIds.contains(match.id) {
                followingIds.remove(match.id)
            } else {
                followingIds.insert(match.id)
            }
        } catch {
            // Ignore follow errors silently
        }
    }
}

struct MatchCard: View {
    let match: MatchUser
    let isFollowing: Bool
    let onFollow: () async -> Void

    private let huskyRed = Color(red: 139/255, green: 0, blue: 0)
    private let gold = Color(red: 255/255, green: 215/255, blue: 0)

    var body: some View {
        VStack(spacing: 10) {
            // Avatar
            AvatarView(initials: match.initials, size: 56)

            // Name & major
            VStack(spacing: 3) {
                Text(match.displayName)
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(1)
                if let major = match.major {
                    Text(major)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }
            }

            // Match score badge
            if match.matchScore != nil && match.matchScore! > 0 {
                Text("\(match.matchPercentage)% match")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(huskyRed)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(huskyRed.opacity(0.1))
                    .cornerRadius(8)
            }

            // Interest chips
            if let interests = match.interests, !interests.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 4) {
                        ForEach(interests.prefix(3), id: \.self) { interest in
                            Text(interest)
                                .font(.system(size: 10))
                                .foregroundColor(.secondary)
                                .padding(.horizontal, 6).padding(.vertical, 3)
                                .background(Color(.systemGray6))
                                .cornerRadius(6)
                        }
                    }
                }
            }

            // Follow button
            Button {
                Task { await onFollow() }
            } label: {
                Text(isFollowing ? "Following" : "Follow")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(isFollowing ? huskyRed : .white)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 7)
                    .background(isFollowing ? Color.clear : huskyRed)
                    .overlay(RoundedRectangle(cornerRadius: 20).stroke(huskyRed, lineWidth: isFollowing ? 1.5 : 0))
                    .cornerRadius(20)
            }
        }
        .padding(14)
        .background(Color(.systemBackground))
        .cornerRadius(14)
        .shadow(color: .black.opacity(0.07), radius: 6, x: 0, y: 2)
    }
}
