import Foundation

struct User: Codable, Identifiable {
    let id: String
    let email: String
    let username: String
    let profile: UserProfile?

    var displayName: String {
        profile?.name ?? username
    }

    var avatarInitials: String {
        let name = profile?.name ?? username
        let parts = name.split(separator: " ")
        if parts.count >= 2 {
            return String(parts[0].prefix(1) + parts[1].prefix(1)).uppercased()
        }
        return String(name.prefix(2)).uppercased()
    }
}

struct UserProfile: Codable {
    let name: String
    let avatar: String?
    let university: String?
    let major: String?
    let interests: [String]
    let skills: [String]
    let languages: [String]
    let bio: String?
    let hasOnboarded: Bool

    init(
        name: String,
        avatar: String? = nil,
        university: String? = nil,
        major: String? = nil,
        interests: [String] = [],
        skills: [String] = [],
        languages: [String] = [],
        bio: String? = nil,
        hasOnboarded: Bool = false
    ) {
        self.name = name
        self.avatar = avatar
        self.university = university
        self.major = major
        self.interests = interests
        self.skills = skills
        self.languages = languages
        self.bio = bio
        self.hasOnboarded = hasOnboarded
    }
}

struct Author: Codable {
    let id: String?
    let username: String?
    let name: String?
    let avatar: String?

    var displayName: String {
        name ?? username ?? "Unknown"
    }

    var initials: String {
        let n = displayName
        let parts = n.split(separator: " ")
        if parts.count >= 2 {
            return String(parts[0].prefix(1) + parts[1].prefix(1)).uppercased()
        }
        return String(n.prefix(2)).uppercased()
    }
}
