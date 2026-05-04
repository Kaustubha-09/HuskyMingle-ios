import SwiftUI

struct CommunitiesView: View {
    @State private var communities: [Community] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var joinedIds: Set<String> = []

    private let huskyRed = Color(red: 139/255, green: 0, blue: 0)

    var body: some View {
        Group {
            if isLoading && communities.isEmpty {
                ProgressView("Loading communities...")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let error = errorMessage, communities.isEmpty {
                ContentUnavailableView {
                    Label("Failed to Load", systemImage: "person.3.sequence.fill")
                } description: { Text(error) } actions: {
                    Button("Retry") { Task { await load() } }
                        .buttonStyle(.borderedProminent).tint(huskyRed)
                }
            } else {
                List(communities) { community in
                    CommunityRowView(community: community, isJoined: joinedIds.contains(community.id)) {
                        await toggleJoin(community)
                    }
                    .listRowSeparator(.hidden)
                    .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                }
                .listStyle(.plain)
                .refreshable { await load() }
            }
        }
        .navigationTitle("Communities")
        .navigationBarTitleDisplayMode(.large)
        .task { await load() }
    }

    private func load() async {
        isLoading = true; errorMessage = nil
        do {
            let r: CommunitiesResponse = try await APIService.shared.get("/communities")
            communities = r.resolved
            joinedIds = Set(communities.compactMap { $0.isJoined == true ? $0.id : nil })
        } catch {
            do {
                let d: [Community] = try await APIService.shared.get("/communities")
                communities = d
            } catch { errorMessage = error.localizedDescription }
        }
        isLoading = false
    }

    private func toggleJoin(_ c: Community) async {
        let path = joinedIds.contains(c.id) ? "/communities/\(c.id)/leave" : "/communities/\(c.id)/join"
        struct E: Decodable {}; struct EB: Encodable {}
        do {
            let _: E = try await APIService.shared.post(path, body: EB())
            if joinedIds.contains(c.id) { joinedIds.remove(c.id) } else { joinedIds.insert(c.id) }
        } catch {}
    }
}

struct CommunityRowView: View {
    let community: Community
    let isJoined: Bool
    let onJoin: () async -> Void
    private let huskyRed = Color(red: 139/255, green: 0, blue: 0)

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 10).fill(huskyRed.opacity(0.12)).frame(width: 48, height: 48)
                Image(systemName: "person.3.fill").foregroundColor(huskyRed)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(community.name).font(.subheadline.weight(.semibold))
                if let desc = community.description { Text(desc).font(.caption).foregroundColor(.secondary).lineLimit(1) }
                if let count = community.memberCount {
                    Label("\(count) members", systemImage: "person.fill").font(.caption2).foregroundColor(.secondary)
                }
            }
            Spacer()
            Button { Task { await onJoin() } } label: {
                Text(isJoined ? "Joined" : "Join")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(isJoined ? huskyRed : .white)
                    .padding(.horizontal, 14).padding(.vertical, 7)
                    .background(isJoined ? Color.clear : huskyRed)
                    .overlay(RoundedRectangle(cornerRadius: 20).stroke(huskyRed, lineWidth: isJoined ? 1.5 : 0))
                    .cornerRadius(20)
            }
        }
        .padding(12)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 1)
    }
}
