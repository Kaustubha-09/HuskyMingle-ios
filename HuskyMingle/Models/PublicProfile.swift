import Foundation

/// Full public profile returned by `GET /users/:username`.
/// Includes follower / following / post counts via the backend's `_count` aggregate.
struct PublicProfile: Codable, Identifiable {
    let id: String
    let username: String
    let email: String?
    let profile: UserProfile?
    let isFollowing: Bool?
    let count: CountField?

    struct CountField: Codable {
        let followers: Int?
        let following: Int?
        let posts: Int?
    }

    enum CodingKeys: String, CodingKey {
        case id, username, email, profile, isFollowing
        case count = "_count"
    }

    var displayName: String   { profile?.name ?? username }
    var initials: String {
        let parts = displayName.split(separator: " ")
        if parts.count >= 2 {
            return String(parts[0].prefix(1) + parts[1].prefix(1)).uppercased()
        }
        return String(displayName.prefix(2)).uppercased()
    }
    var followers: Int        { count?.followers ?? 0 }
    var following: Int        { count?.following ?? 0 }
    var posts:     Int        { count?.posts ?? 0 }
}
