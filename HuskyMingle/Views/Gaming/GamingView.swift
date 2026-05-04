import SwiftUI

struct GamingView: View {
    @State private var sessions: [GamingItem] = []
    @State private var isLoading = false
    @State private var errorMessage: String?

    private let huskyRed = Color(red: 139/255, green: 0, blue: 0)

    var body: some View {
        Group {
            if isLoading && sessions.isEmpty {
                ProgressView("Loading gaming sessions...").frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let error = errorMessage, sessions.isEmpty {
                ContentUnavailableView {
                    Label("Failed to Load", systemImage: "gamecontroller.fill")
                } description: { Text(error) } actions: {
                    Button("Retry") { Task { await load() } }.buttonStyle(.borderedProminent).tint(huskyRed)
                }
            } else if sessions.isEmpty {
                ContentUnavailableView("No Gaming Sessions", systemImage: "gamecontroller",
                                       description: Text("No active gaming sessions right now."))
            } else {
                List(sessions) { session in
                    GamingRowView(session: session)
                        .listRowSeparator(.hidden)
                        .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                }
                .listStyle(.plain)
                .refreshable { await load() }
            }
        }
        .navigationTitle("Gaming")
        .navigationBarTitleDisplayMode(.large)
        .task { await load() }
    }

    private func load() async {
        isLoading = true; errorMessage = nil
        do {
            let r: GamingResponse = try await APIService.shared.get("/gaming")
            sessions = r.resolved
        } catch {
            do {
                let d: [GamingItem] = try await APIService.shared.get("/gaming")
                sessions = d
            } catch { errorMessage = error.localizedDescription }
        }
        isLoading = false
    }
}

struct GamingRowView: View {
    let session: GamingItem
    private let huskyRed = Color(red: 139/255, green: 0, blue: 0)

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 10).fill(huskyRed.opacity(0.1)).frame(width: 48, height: 48)
                Image(systemName: "gamecontroller.fill").foregroundColor(huskyRed)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(session.title).font(.subheadline.weight(.semibold))
                if let game = session.game { Text(game).font(.caption).foregroundColor(huskyRed) }
                if let host = session.hostName {
                    Label("Hosted by \(host)", systemImage: "person.fill").font(.caption2).foregroundColor(.secondary)
                }
                if let players = session.playerCount, let max = session.maxPlayers {
                    Label("\(players)/\(max) players", systemImage: "person.3.fill").font(.caption2).foregroundColor(.secondary)
                }
            }
            Spacer()
            Button { } label: {
                Text("Join")
                    .font(.caption.weight(.semibold)).foregroundColor(.white)
                    .padding(.horizontal, 14).padding(.vertical, 7)
                    .background(huskyRed).cornerRadius(20)
            }
        }
        .padding(12)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 1)
    }
}
