import SwiftUI

struct PollsView: View {
    @State private var polls: [Poll] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var votedPollIds: Set<String> = []

    private let huskyRed = Color(red: 139/255, green: 0, blue: 0)

    var body: some View {
        Group {
            if isLoading && polls.isEmpty {
                ProgressView("Loading polls...").frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let error = errorMessage, polls.isEmpty {
                ContentUnavailableView {
                    Label("Failed to Load", systemImage: "chart.bar.fill")
                } description: { Text(error) } actions: {
                    Button("Retry") { Task { await load() } }.buttonStyle(.borderedProminent).tint(huskyRed)
                }
            } else if polls.isEmpty {
                ContentUnavailableView("No Polls", systemImage: "chart.bar",
                                       description: Text("No active polls right now."))
            } else {
                ScrollView {
                    LazyVStack(spacing: 14) {
                        ForEach(polls) { poll in
                            PollCardView(poll: poll, hasVoted: votedPollIds.contains(poll.id)) { optionId in
                                await vote(poll: poll, optionId: optionId)
                            }
                            .padding(.horizontal)
                        }
                    }
                    .padding(.vertical, 8)
                }
                .refreshable { await load() }
            }
        }
        .navigationTitle("Polls")
        .navigationBarTitleDisplayMode(.large)
        .task { await load() }
    }

    private func load() async {
        isLoading = true; errorMessage = nil
        do {
            let r: PollsResponse = try await APIService.shared.get("/polls")
            polls = r.resolved
            votedPollIds = Set(polls.compactMap { $0.hasVoted == true ? $0.id : nil })
        } catch {
            do {
                let d: [Poll] = try await APIService.shared.get("/polls")
                polls = d
            } catch { errorMessage = error.localizedDescription }
        }
        isLoading = false
    }

    private func vote(poll: Poll, optionId: String) async {
        struct VoteBody: Encodable { let optionId: String }
        struct E: Decodable {}
        do {
            let _: E = try await APIService.shared.post("/polls/\(poll.id)/vote", body: VoteBody(optionId: optionId))
            votedPollIds.insert(poll.id)
        } catch {}
    }
}

struct PollCardView: View {
    let poll: Poll
    let hasVoted: Bool
    let onVote: (String) async -> Void

    private let huskyRed = Color(red: 139/255, green: 0, blue: 0)

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                if let author = poll.author {
                    AvatarView(initials: author.initials, size: 32)
                    VStack(alignment: .leading, spacing: 1) {
                        Text(author.displayName).font(.caption.weight(.semibold))
                        Text("Posted a poll").font(.caption2).foregroundColor(.secondary)
                    }
                }
                Spacer()
                if let total = poll.totalVotes {
                    Label("\(total) votes", systemImage: "person.fill")
                        .font(.caption2).foregroundColor(.secondary)
                }
            }

            Text(poll.question).font(.subheadline.weight(.semibold))

            if let options = poll.options {
                VStack(spacing: 8) {
                    ForEach(options) { option in
                        Button {
                            guard !hasVoted else { return }
                            Task { await onVote(option.id) }
                        } label: {
                            HStack {
                                Text(option.text).font(.subheadline).foregroundColor(.primary)
                                Spacer()
                                if hasVoted, let votes = option.voteCount {
                                    Text("\(votes)").font(.caption.weight(.semibold)).foregroundColor(huskyRed)
                                }
                            }
                            .padding(.horizontal, 14).padding(.vertical, 10)
                            .background(hasVoted ? huskyRed.opacity(0.07) : Color(.systemGray6))
                            .cornerRadius(10)
                            .overlay(RoundedRectangle(cornerRadius: 10).stroke(huskyRed.opacity(hasVoted ? 0.3 : 0), lineWidth: 1))
                        }
                    }
                }
            }
        }
        .padding(16)
        .background(Color(.systemBackground))
        .cornerRadius(14)
        .shadow(color: .black.opacity(0.06), radius: 6, x: 0, y: 2)
    }
}
