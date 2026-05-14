import Foundation

/// A Northeastern course catalog entry. Loaded from bundled neu_courses.json
/// by `CourseCatalogService` on launch.
///
/// Note: this overrides the looser `Course` shape used by the (currently unused)
/// `/courses` backend endpoint — that one had `id`, `title`, optional `instructor`, etc.
/// We rename the new one `NEUCourse` to avoid type collision.
struct NEUCourse: Codable, Identifiable, Hashable {
    let code: String        // "CS 2510"
    let title: String       // "Fundamentals of Computer Science 2"
    let credits: Int
    let department: String  // "Khoury (CS)"

    /// Course code doubles as a stable ID.
    var id: String { code }

    /// "CS" / "ENGW" / "MATH" — useful for grouping + filtering.
    var prefix: String {
        code.split(separator: " ").first.map(String.init) ?? code
    }
}
