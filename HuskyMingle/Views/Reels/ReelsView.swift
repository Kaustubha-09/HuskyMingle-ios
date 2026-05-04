import SwiftUI

struct ReelsView: View {
    @State private var reels: [Reel] = []
    @State private var isLoading = false
    @State private var errorMessage: String?

    private let huskyRed = Color(red: 139/255, green: 0, blue: 0)

    var body: some View {
        Group {
            if isLoading && reels.isEmpty {
                ProgressView("Loading reels...").frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let error = errorMessage, reels.isEmpty {
                ContentUnavailableView {
                    Label("Failed to Load", systemImage: "play.rectangle.fill")
                } description: { Text(error) } actions: {
                    Button("Retry") { Task { await load() } }.buttonStyle(.borderedProminent).tint(huskyRed)
                }
            } else if reels.isEmpty {
                ContentUnavailableView("No Reels", systemImage: "play.rectangle",
                                       description: Text("No reels available yet."))
            } else {
                ScrollView {
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 2) {
                        ForEach(reels) { reel in
                            ReelThumbnailView(reel: reel)
                        }
                    }
                }
                .refreshable { await load() }
            }
        }
        .navigationTitle("Reels")
        .navigationBarTitleDisplayMode(.large)
        .task { await load() }
    }

    private func load() async {
        isLoading = true; errorMessage = nil
        do {
            let r: ReelsResponse = try await APIService.shared.get("/reels")
            reels = r.resolved
        } catch {
            do {
                let d: [Reel] = try await APIService.shared.get("/reels")
                reels = d
            } catch { errorMessage = error.localizedDescription }
        }
        isLoading = false
    }
}

struct ReelThumbnailView: View {
    let reel: Reel
    private let huskyRed = Color(red: 139/255, green: 0, blue: 0)

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            Rectangle()
                .fill(Color(.systemGray5))
                .aspectRatio(9/16, contentMode: .fit)
            Image(systemName: "play.fill")
                .foregroundColor(.white.opacity(0.7))
                .font(.title2)
            VStack(alignment: .leading, spacing: 4) {
                Spacer()
                if let likes = reel.likeCount {
                    Label("\(likes)", systemImage: "heart.fill")
                        .font(.caption2.bold()).foregroundColor(.white)
                }
            }
            .padding(6)
        }
        .clipShape(Rectangle())
    }
}
