import SwiftUI

@MainActor
final class UserProfileViewModel: ObservableObject {
    @Published var profile: PublicProfile?
    @Published var isFollowing = false
    @Published var isLoading = false
    @Published var isMutating = false
    @Published var errorMessage: String?

    /// Either a known username we'll resolve, or a fallback handle if loading fails.
    let username: String
    /// Optional seed data from the source list (e.g. Explore's MatchCard) — lets us
    /// paint the avatar + name immediately while the full profile is loading.
    let seed: MatchUser?

    private let api: APIService

    init(username: String, seed: MatchUser? = nil, api: APIService = .shared) {
        self.username = username
        self.seed = seed
        self.isFollowing = seed?.isFollowing ?? false
        self.api = api
    }

    var displayName: String {
        profile?.displayName ?? seed?.displayName ?? username
    }

    var initials: String {
        profile?.initials ?? seed?.initials ?? "?"
    }

    var resolvedProfile: UserProfile? {
        profile?.profile
    }

    func load() async {
        isLoading = true
        errorMessage = nil
        do {
            let p: PublicProfile = try await api.get("/users/\(username)")
            profile = p
            isFollowing = p.isFollowing ?? isFollowing
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    func toggleFollow() async {
        guard let userId = profile?.id ?? seed?.id else { return }
        let wasFollowing = isFollowing
        isFollowing.toggle()
        isMutating = true

        struct EmptyBody: Encodable {}
        struct FollowResponse: Decodable { let following: Bool? }
        do {
            let resp: FollowResponse = try await api.post(
                "/users/\(userId)/follow",
                body: EmptyBody()
            )
            if let serverFollowing = resp.following {
                isFollowing = serverFollowing
            }
        } catch {
            isFollowing = wasFollowing
        }
        isMutating = false
    }
}
