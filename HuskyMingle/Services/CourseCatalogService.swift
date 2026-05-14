import Foundation

/// Loads the bundled NEU course catalog from Resources/neu_courses.json.
/// Cached as a single decode on first access.
@MainActor
final class CourseCatalogService: ObservableObject {
    static let shared = CourseCatalogService()

    @Published private(set) var allCourses: [NEUCourse] = []

    private init() {
        load()
    }

    /// Unique departments, alphabetized.
    var departments: [String] {
        Array(Set(allCourses.map(\.department))).sorted()
    }

    func search(_ query: String, department: String? = nil) -> [NEUCourse] {
        var pool = allCourses
        if let department, !department.isEmpty {
            pool = pool.filter { $0.department == department }
        }
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return pool }
        return pool.filter {
            $0.code.localizedCaseInsensitiveContains(q)
            || $0.title.localizedCaseInsensitiveContains(q)
        }
    }

    private func load() {
        guard let url = Bundle.main.url(forResource: "neu_courses", withExtension: "json"),
              let data = try? Data(contentsOf: url) else {
            assertionFailure("neu_courses.json missing from bundle Resources/")
            return
        }
        do {
            allCourses = try JSONDecoder().decode([NEUCourse].self, from: data)
        } catch {
            assertionFailure("Failed to decode neu_courses.json: \(error)")
        }
    }
}
