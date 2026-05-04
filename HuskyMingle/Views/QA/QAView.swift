import SwiftUI

struct QAView: View {
    @State private var questions: [QAPost] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var searchText = ""

    private let huskyRed = Color(red: 139/255, green: 0, blue: 0)

    var filtered: [QAPost] {
        guard !searchText.isEmpty else { return questions }
        return questions.filter { $0.question.localizedCaseInsensitiveContains(searchText) }
    }

    var body: some View {
        Group {
            if isLoading && questions.isEmpty {
                ProgressView("Loading Q&A...").frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let error = errorMessage, questions.isEmpty {
                ContentUnavailableView {
                    Label("Failed to Load", systemImage: "questionmark.bubble.fill")
                } description: { Text(error) } actions: {
                    Button("Retry") { Task { await load() } }.buttonStyle(.borderedProminent).tint(huskyRed)
                }
            } else {
                List(filtered) { qa in
                    QARowView(qa: qa)
                        .listRowSeparator(.hidden)
                        .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                }
                .listStyle(.plain)
                .searchable(text: $searchText, prompt: "Search questions...")
                .refreshable { await load() }
            }
        }
        .navigationTitle("Q&A")
        .navigationBarTitleDisplayMode(.large)
        .task { await load() }
    }

    private func load() async {
        isLoading = true; errorMessage = nil
        do {
            let r: QAResponse = try await APIService.shared.get("/qa")
            questions = r.resolved
        } catch {
            do {
                let d: [QAPost] = try await APIService.shared.get("/qa")
                questions = d
            } catch { errorMessage = error.localizedDescription }
        }
        isLoading = false
    }
}

struct QARowView: View {
    let qa: QAPost
    private let huskyRed = Color(red: 139/255, green: 0, blue: 0)

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(qa.question).font(.subheadline.weight(.semibold)).lineLimit(3)
                    if let body = qa.body { Text(body).font(.caption).foregroundColor(.secondary).lineLimit(2) }
                }
                Spacer()
                if qa.isAnswered == true {
                    Image(systemName: "checkmark.circle.fill").foregroundColor(.green)
                }
            }
            HStack(spacing: 16) {
                Label("\(qa.answerCount ?? 0) answers", systemImage: "bubble.right.fill")
                    .font(.caption).foregroundColor(.secondary)
                Label("\(qa.voteCount ?? 0) votes", systemImage: "arrow.up.circle.fill")
                    .font(.caption).foregroundColor(.secondary)
            }
            if let tags = qa.tags, !tags.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(tags.prefix(3), id: \.self) { tag in
                            Text(tag).font(.caption2.weight(.medium))
                                .foregroundColor(huskyRed)
                                .padding(.horizontal, 8).padding(.vertical, 3)
                                .background(huskyRed.opacity(0.09)).cornerRadius(6)
                        }
                    }
                }
            }
        }
        .padding(12)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 1)
    }
}
