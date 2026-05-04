import SwiftUI

struct CoursesView: View {
    @State private var courses: [Course] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var searchText = ""

    private let huskyRed = Color(red: 139/255, green: 0, blue: 0)

    var filtered: [Course] {
        guard !searchText.isEmpty else { return courses }
        return courses.filter {
            $0.title.localizedCaseInsensitiveContains(searchText) ||
            ($0.code?.localizedCaseInsensitiveContains(searchText) ?? false)
        }
    }

    var body: some View {
        Group {
            if isLoading && courses.isEmpty {
                ProgressView("Loading courses...").frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let error = errorMessage, courses.isEmpty {
                ContentUnavailableView {
                    Label("Failed to Load", systemImage: "book.closed.fill")
                } description: { Text(error) } actions: {
                    Button("Retry") { Task { await load() } }.buttonStyle(.borderedProminent).tint(huskyRed)
                }
            } else {
                List(filtered) { course in
                    CourseRowView(course: course)
                        .listRowSeparator(.hidden)
                        .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                }
                .listStyle(.plain)
                .searchable(text: $searchText, prompt: "Search courses...")
                .refreshable { await load() }
            }
        }
        .navigationTitle("Courses")
        .navigationBarTitleDisplayMode(.large)
        .task { await load() }
    }

    private func load() async {
        isLoading = true; errorMessage = nil
        do {
            let r: CoursesResponse = try await APIService.shared.get("/courses")
            courses = r.resolved
        } catch {
            do {
                let d: [Course] = try await APIService.shared.get("/courses")
                courses = d
            } catch { errorMessage = error.localizedDescription }
        }
        isLoading = false
    }
}

struct CourseRowView: View {
    let course: Course
    private let huskyRed = Color(red: 139/255, green: 0, blue: 0)
    private let gold = Color(red: 255/255, green: 215/255, blue: 0)

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    if let code = course.code {
                        Text(code).font(.caption.weight(.bold)).foregroundColor(huskyRed)
                    }
                    Text(course.title).font(.subheadline.weight(.semibold)).lineLimit(2)
                }
                Spacer()
                if let credits = course.credits {
                    Text("\(credits) cr")
                        .font(.caption.weight(.semibold)).foregroundColor(.white)
                        .padding(.horizontal, 8).padding(.vertical, 4)
                        .background(huskyRed).cornerRadius(6)
                }
            }
            if let instructor = course.instructor {
                Label(instructor, systemImage: "person.fill").font(.caption).foregroundColor(.secondary)
            }
            HStack(spacing: 12) {
                if let rating = course.rating {
                    HStack(spacing: 3) {
                        Image(systemName: "star.fill").foregroundColor(gold).font(.caption)
                        Text(String(format: "%.1f", rating)).font(.caption).foregroundColor(.secondary)
                    }
                }
                if let enrolled = course.enrolledCount {
                    Label("\(enrolled) enrolled", systemImage: "person.2.fill").font(.caption).foregroundColor(.secondary)
                }
            }
            if let desc = course.description {
                Text(desc).font(.caption).foregroundColor(.secondary).lineLimit(2)
            }
        }
        .padding(14)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 1)
    }
}
