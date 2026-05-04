import SwiftUI

struct SearchView: View {
    @State private var query = ""
    @State private var results: [SearchResult] = []
    @State private var isLoading = false
    @State private var errorMessage: String?

    private let huskyRed = Color(red: 139/255, green: 0, blue: 0)

    var body: some View {
        Group {
            if isLoading {
                ProgressView("Searching...")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if results.isEmpty && !query.isEmpty {
                ContentUnavailableView.search(text: query)
            } else if results.isEmpty {
                VStack(spacing: 16) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 48))
                        .foregroundColor(.secondary)
                    Text("Search for Huskies, posts, events, and more")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List(results) { result in
                    SearchResultRowView(result: result)
                        .listRowSeparator(.hidden)
                }
                .listStyle(.plain)
            }
        }
        .navigationTitle("Search")
        .navigationBarTitleDisplayMode(.large)
        .searchable(text: $query, prompt: "Search HuskyMingle...")
        .onChange(of: query) { _, newValue in
            Task { await search(newValue) }
        }
    }

    private func search(_ q: String) async {
        guard !q.trimmingCharacters(in: .whitespaces).isEmpty else {
            results = []
            return
        }
        isLoading = true
        errorMessage = nil
        do {
            let encoded = q.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? q
            let response: SearchResponse = try await APIService.shared.get("/search?q=\(encoded)")
            results = response.resolved
        } catch {
            do {
                let encoded = q.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? q
                let direct: [SearchResult] = try await APIService.shared.get("/search?q=\(encoded)")
                results = direct
            } catch {
                errorMessage = error.localizedDescription
            }
        }
        isLoading = false
    }
}

struct SearchResultRowView: View {
    let result: SearchResult
    private let huskyRed = Color(red: 139/255, green: 0, blue: 0)

    var typeIcon: String {
        switch result.type?.lowercased() {
        case "user": return "person.circle.fill"
        case "post": return "doc.text.fill"
        case "event": return "calendar.circle.fill"
        case "job": return "briefcase.fill"
        case "community": return "person.3.fill"
        default: return "magnifyingglass.circle.fill"
        }
    }

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: typeIcon)
                .font(.title2)
                .foregroundColor(huskyRed)
                .frame(width: 44, height: 44)
                .background(huskyRed.opacity(0.1))
                .cornerRadius(10)

            VStack(alignment: .leading, spacing: 3) {
                Text(result.title ?? "Result")
                    .font(.subheadline.weight(.semibold))
                if let subtitle = result.subtitle {
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                if let type = result.type {
                    Text(type.capitalized)
                        .font(.caption2.weight(.medium))
                        .foregroundColor(huskyRed)
                }
            }
            Spacer()
        }
        .padding(.vertical, 6)
    }
}
