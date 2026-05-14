import Foundation

/// Wraps a single edge from GET /users/:id/followers or /users/:id/following.
/// The backend returns the related user under different keys depending on direction.
struct FollowEdge: Codable, Identifiable {
    let id: String
    let follower: PublicProfile?
    let following: PublicProfile?

    /// The "other" user — whichever side of the edge isn't the profile being viewed.
    var user: PublicProfile? {
        follower ?? following
    }
}

/// Inline ListResponse conformance so the bare-array fallback in APIService.getList works.
struct FollowEdgesResponse: ListResponse {
    let edges: [FollowEdge]?
    let data: [FollowEdge]?
    let items: [FollowEdge]?

    var resolved: [FollowEdge] {
        edges ?? data ?? items ?? []
    }
}
