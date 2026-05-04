import SwiftUI

struct AudioView: View {
    @State private var rooms: [AudioRoom] = []
    @State private var isLoading = false
    @State private var errorMessage: String?

    private let huskyRed = Color(red: 139/255, green: 0, blue: 0)

    var body: some View {
        Group {
            if isLoading && rooms.isEmpty {
                ProgressView("Loading audio rooms...").frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let error = errorMessage, rooms.isEmpty {
                ContentUnavailableView {
                    Label("Failed to Load", systemImage: "mic.fill")
                } description: { Text(error) } actions: {
                    Button("Retry") { Task { await load() } }.buttonStyle(.borderedProminent).tint(huskyRed)
                }
            } else if rooms.isEmpty {
                ContentUnavailableView("No Audio Rooms", systemImage: "waveform",
                                       description: Text("No live audio rooms right now."))
            } else {
                ScrollView {
                    LazyVStack(spacing: 14) {
                        ForEach(rooms) { room in
                            AudioRoomCard(room: room).padding(.horizontal)
                        }
                    }
                    .padding(.vertical, 8)
                }
                .refreshable { await load() }
            }
        }
        .navigationTitle("Audio Rooms")
        .navigationBarTitleDisplayMode(.large)
        .task { await load() }
    }

    private func load() async {
        isLoading = true; errorMessage = nil
        do {
            let r: AudioResponse = try await APIService.shared.get("/audio")
            rooms = r.resolved
        } catch {
            do {
                let d: [AudioRoom] = try await APIService.shared.get("/audio")
                rooms = d
            } catch { errorMessage = error.localizedDescription }
        }
        isLoading = false
    }
}

struct AudioRoomCard: View {
    let room: AudioRoom
    private let huskyRed = Color(red: 139/255, green: 0, blue: 0)

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                if room.isLive == true {
                    HStack(spacing: 4) {
                        Circle().fill(.red).frame(width: 8, height: 8)
                        Text("LIVE").font(.caption2.weight(.bold)).foregroundColor(.red)
                    }
                    .padding(.horizontal, 8).padding(.vertical, 4)
                    .background(Color.red.opacity(0.1)).cornerRadius(8)
                }
                Spacer()
                if let count = room.listenerCount {
                    Label("\(count) listening", systemImage: "ear.fill").font(.caption).foregroundColor(.secondary)
                }
            }
            Text(room.title).font(.subheadline.weight(.semibold))
            if let topic = room.topic { Text(topic).font(.caption).foregroundColor(.secondary).lineLimit(2) }
            if let host = room.host {
                HStack(spacing: 8) {
                    AvatarView(initials: host.initials, size: 28)
                    Text("Hosted by \(host.displayName)").font(.caption).foregroundColor(.secondary)
                }
            }
            Button { } label: {
                Label("Join Room", systemImage: "headphones")
                    .font(.subheadline.weight(.semibold)).foregroundColor(.white)
                    .frame(maxWidth: .infinity).padding(.vertical, 10)
                    .background(huskyRed).cornerRadius(12)
            }
        }
        .padding(16)
        .background(Color(.systemBackground))
        .cornerRadius(14)
        .shadow(color: .black.opacity(0.06), radius: 6, x: 0, y: 2)
    }
}
