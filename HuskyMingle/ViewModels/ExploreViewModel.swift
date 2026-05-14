import SwiftUI

@MainActor
final class ExploreViewModel: ObservableObject {
    @Published var matches: [MatchUser] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var followingIds: Set<String> = []

    private let api: APIService

    init(api: APIService = .shared) {
        self.api = api
    }

    func loadMatches() async {
        isLoading = true
        errorMessage = nil
        do {
            matches = try await api.getList(MatchesResponse.self, path: "/matching/recommendations")
            followingIds = Set(matches.compactMap { $0.isFollowing == true ? $0.id : nil })
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    func toggleFollow(_ match: MatchUser) async {
        let wasFollowing = followingIds.contains(match.id)

        // The backend has a single idempotent endpoint that toggles and returns
        // `{ following: bool }` — there is NO separate /unfollow route.
        // Optimistic update; revert on failure or mismatched server truth.
        if wasFollowing { followingIds.remove(match.id) } else { followingIds.insert(match.id) }
        HapticService.trigger(wasFollowing ? .selection : .success)

        struct EmptyBody: Encodable {}
        struct FollowResponse: Decodable { let following: Bool? }
        do {
            let resp: FollowResponse = try await api.post(
                "/users/\(match.id)/follow",
                body: EmptyBody()
            )
            if let serverFollowing = resp.following {
                if serverFollowing { followingIds.insert(match.id) }
                else               { followingIds.remove(match.id) }
            }
        } catch {
            HapticService.trigger(.error)
            if wasFollowing { followingIds.insert(match.id) } else { followingIds.remove(match.id) }
        }
    }
}
