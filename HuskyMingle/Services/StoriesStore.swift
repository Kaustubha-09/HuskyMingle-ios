import SwiftUI

/// Local store for Stories — single source of truth for active (non-expired) stories
/// plus the on-disk image files. Reactive via @Published.
///
/// Persistence strategy:
/// - Metadata (HMStory array) is encoded as JSON in UserDefaults.
/// - Image data is written to Documents/stories/<filename>.jpg to avoid
///   bloating UserDefaults with megabytes of base64.
/// - On every load we filter out expired entries and delete their image files.
@MainActor
final class StoriesStore: ObservableObject {
    static let shared = StoriesStore()

    @Published private(set) var active: [HMStory] = []

    private let storageKey = "hm_stories_v1"
    private let folderName = "stories"

    private init() {
        load()
    }

    // MARK: - Public API

    /// Persist a new story. Returns the created story.
    @discardableResult
    func add(image: UIImage, caption: String?, authorName: String, authorInitials: String) throws -> HMStory {
        let id = UUID().uuidString
        let filename = "\(id).jpg"
        try writeImage(image, named: filename)

        let story = HMStory(
            id: id,
            imageFilename: filename,
            caption: caption?.isBlank == false ? caption : nil,
            authorName: authorName,
            authorInitials: authorInitials,
            createdAt: Date()
        )
        active.insert(story, at: 0)
        save()
        return story
    }

    /// Returns the on-disk URL for a story's image, or nil if missing.
    func imageURL(for story: HMStory) -> URL? {
        let url = storiesDirectory().appendingPathComponent(story.imageFilename)
        return FileManager.default.fileExists(atPath: url.path) ? url : nil
    }

    /// Re-check expiry. Call on app foreground or when the Feed appears.
    func reapExpired() {
        let before = active.count
        let now = Date()
        var kept: [HMStory] = []
        for story in active {
            if now >= story.expiresAt {
                deleteImage(named: story.imageFilename)
            } else {
                kept.append(story)
            }
        }
        if kept.count != before {
            active = kept
            save()
        }
    }

    // MARK: - Persistence

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: storageKey) else { return }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        if let decoded = try? decoder.decode([HMStory].self, from: data) {
            active = decoded
            reapExpired()
        }
    }

    private func save() {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        if let data = try? encoder.encode(active) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }

    // MARK: - File I/O

    private func storiesDirectory() -> URL {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let dir = docs.appendingPathComponent(folderName, isDirectory: true)
        if !FileManager.default.fileExists(atPath: dir.path) {
            try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        }
        return dir
    }

    private func writeImage(_ image: UIImage, named filename: String) throws {
        guard let data = image.jpegData(compressionQuality: 0.8) else {
            throw NSError(domain: "StoriesStore", code: 1,
                          userInfo: [NSLocalizedDescriptionKey: "Couldn't encode JPEG"])
        }
        let url = storiesDirectory().appendingPathComponent(filename)
        try data.write(to: url, options: [.atomic])
    }

    private func deleteImage(named filename: String) {
        let url = storiesDirectory().appendingPathComponent(filename)
        try? FileManager.default.removeItem(at: url)
    }
}
