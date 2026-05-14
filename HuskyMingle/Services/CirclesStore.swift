import SwiftUI

/// Local persistence for Circles. JSON-encoded to UserDefaults.
@MainActor
final class CirclesStore: ObservableObject {
    static let shared = CirclesStore()

    @Published private(set) var circles: [HMCircle] = []

    private let storageKey = "hm_circles_v1"

    private init() {
        load()
    }

    @discardableResult
    func create(name: String, emoji: String, members: [String]) -> HMCircle {
        let circle = HMCircle(name: name, emoji: emoji, memberHandles: members)
        circles.insert(circle, at: 0)
        save()
        return circle
    }

    func update(_ circle: HMCircle) {
        guard let idx = circles.firstIndex(where: { $0.id == circle.id }) else { return }
        circles[idx] = circle
        save()
    }

    func delete(_ circle: HMCircle) {
        circles.removeAll { $0.id == circle.id }
        save()
    }

    // MARK: - Persistence

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: storageKey) else { return }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        if let decoded = try? decoder.decode([HMCircle].self, from: data) {
            circles = decoded
        }
    }

    private func save() {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        if let data = try? encoder.encode(circles) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }
}
