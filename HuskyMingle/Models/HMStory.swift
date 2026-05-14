import Foundation

/// A 24-hour Story. The image is written to Documents/stories/<id>.jpg;
/// only the metadata is persisted in UserDefaults (Codable JSON).
///
/// Currently fully client-side — for the demo the user posts a story locally.
/// Backend follow-up: POST /stories with presigned-S3 image URL + 24h TTL job.
struct HMStory: Codable, Identifiable {
    let id: String
    let imageFilename: String          // file name only — joined with Documents/stories/ at read time
    let caption: String?
    let authorName: String
    let authorInitials: String
    let createdAt: Date

    /// Stories expire 24 hours after creation, classic Instagram TTL.
    var expiresAt: Date {
        createdAt.addingTimeInterval(24 * 60 * 60)
    }

    var isExpired: Bool {
        Date() >= expiresAt
    }
}
