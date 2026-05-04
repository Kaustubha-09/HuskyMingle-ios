import SwiftUI

struct LiveView: View {
    @State private var streams: [LiveStream] = []
    @State private var isLoading = false
    @State private var errorMessage: String?

    private let huskyRed = Color(red: 139/255, green: 0, blue: 0)

    var body: some View {
        Group {
            if isLoading && streams.isEmpty {
                ProgressView("Loading live streams...").frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let error = errorMessage, streams.isEmpty {
                ContentUnavailableView {
                    Label("Failed to Load", systemImage: "antenna.radiowaves.left.and.right")
                } description: { Text(error) } actions: {
                    Button("Retry") { Task { await load() } }.buttonStyle(.borderedProminent).tint(huskyRed)
                }
            } else if streams.isEmpty {
                ContentUnavailableView("No Live Streams", systemImage: "antenna.radiowaves.left.and.right",
                                       description: Text("No one is live right now."))
            } else {
                ScrollView {
                    LazyVStack(spacing: 14) {
                        ForEach(streams) { stream in
                            LiveStreamCard(stream: stream).padding(.horizontal)
                        }
                    }
                    .padding(.vertical, 8)
                }
                .refreshable { await load() }
            }
        }
        .navigationTitle("Live")
        .navigationBarTitleDisplayMode(.large)
        .task { await load() }
    }

    private func load() async {
        isLoading = true; errorMessage = nil
        do {
            let r: LiveStreamsResponse = try await APIService.shared.get("/streaming")
            streams = r.resolved
        } catch {
            do {
                let d: [LiveStream] = try await APIService.shared.get("/streaming")
                streams = d
            } catch { errorMessage = error.localizedDescription }
        }
        isLoading = false
    }
}

struct LiveStreamCard: View {
    let stream: LiveStream
    private let huskyRed = Color(red: 139/255, green: 0, blue: 0)

    var body: some View {
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 14).fill(Color(.systemGray6)).frame(height: 160)
            Image(systemName: "play.circle.fill")
                .font(.system(size: 44)).foregroundColor(huskyRed.opacity(0.4))
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 4) {
                    if stream.isActive == true {
                        Circle().fill(.red).frame(width: 8, height: 8)
                        Text("LIVE").font(.caption2.bold()).foregroundColor(.white)
                    }
                    Spacer()
                    if let viewers = stream.viewerCount {
                        Label("\(viewers)", systemImage: "eye.fill")
                            .font(.caption2.bold()).foregroundColor(.white)
                    }
                }
                .padding(10)

                Spacer()

                VStack(alignment: .leading, spacing: 3) {
                    Text(stream.title).font(.subheadline.weight(.semibold)).foregroundColor(.white).lineLimit(1)
                    if let host = stream.host {
                        Text(host.displayName).font(.caption).foregroundColor(.white.opacity(0.8))
                    }
                }
                .padding(10)
                .background(
                    LinearGradient(colors: [.black.opacity(0.7), .clear], startPoint: .bottom, endPoint: .top)
                )
                .cornerRadius(14)
            }
        }
        .cornerRadius(14)
        .shadow(color: .black.opacity(0.1), radius: 6, x: 0, y: 3)
    }
}
