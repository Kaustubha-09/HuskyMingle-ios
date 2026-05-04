import SwiftUI

struct BookmarksView: View {
    @State private var bookmarks: [BookmarkItem] = []
    @State private var isLoading = false
    @State private var errorMessage: String?

    private let huskyRed = Color(red: 139/255, green: 0, blue: 0)

    var body: some View {
        Group {
            if isLoading && bookmarks.isEmpty {
                ProgressView("Loading bookmarks...").frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let error = errorMessage, bookmarks.isEmpty {
                ContentUnavailableView {
                    Label("Failed to Load", systemImage: "bookmark.slash.fill")
                } description: { Text(error) } actions: {
                    Button("Retry") { Task { await load() } }.buttonStyle(.borderedProminent).tint(huskyRed)
                }
            } else if bookmarks.isEmpty {
                ContentUnavailableView("No Bookmarks", systemImage: "bookmark",
                                       description: Text("Bookmark posts, events, and jobs to see them here."))
            } else {
                List(bookmarks) { bookmark in
                    BookmarkRowView(bookmark: bookmark)
                        .listRowSeparator(.hidden)
                        .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                }
                .listStyle(.plain)
                .refreshable { await load() }
            }
        }
        .navigationTitle("Bookmarks")
        .navigationBarTitleDisplayMode(.large)
        .task { await load() }
    }

    private func load() async {
        isLoading = true; errorMessage = nil
        do {
            let r: BookmarksResponse = try await APIService.shared.get("/bookmarks")
            bookmarks = r.resolved
        } catch {
            do {
                let d: [BookmarkItem] = try await APIService.shared.get("/bookmarks")
                bookmarks = d
            } catch { errorMessage = error.localizedDescription }
        }
        isLoading = false
    }
}

struct BookmarkRowView: View {
    let bookmark: BookmarkItem
    private let huskyRed = Color(red: 139/255, green: 0, blue: 0)

    var icon: String {
        switch bookmark.type?.lowercased() {
        case "post": return "doc.text.fill"
        case "event": return "calendar.circle.fill"
        case "job": return "briefcase.fill"
        default: return "bookmark.fill"
        }
    }

    var title: String {
        if let post = bookmark.post { return post.content }
        if let event = bookmark.event { return event.title }
        if let job = bookmark.job { return job.title }
        return "Bookmarked item"
    }

    var subtitle: String? {
        if let event = bookmark.event { return event.formattedDate }
        if let job = bookmark.job { return job.company }
        return nil
    }

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 10).fill(huskyRed.opacity(0.1)).frame(width: 44, height: 44)
                Image(systemName: icon).foregroundColor(huskyRed)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.subheadline).lineLimit(2)
                if let sub = subtitle { Text(sub).font(.caption).foregroundColor(.secondary) }
                if let type = bookmark.type {
                    Text(type.capitalized).font(.caption2.weight(.medium)).foregroundColor(huskyRed)
                }
            }
            Spacer()
            Image(systemName: "bookmark.fill").foregroundColor(huskyRed).font(.caption)
        }
        .padding(12)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.04), radius: 4, x: 0, y: 1)
    }
}
