import SwiftUI

struct ExploreView: View {
    @StateObject private var vm = ExploreViewModel()

    var body: some View {
        NavigationStack {
            Group {
                if vm.isLoading && vm.matches.isEmpty {
                    ProgressView("Finding Huskies...")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if let error = vm.errorMessage, vm.matches.isEmpty {
                    ContentUnavailableView {
                        Label("Unable to Load", systemImage: "person.2.slash")
                    } description: {
                        Text(error)
                    } actions: {
                        Button("Retry") { Task { await vm.loadMatches() } }
                            .buttonStyle(.borderedProminent)
                            .tint(AppTheme.Colors.primary)
                    }
                } else {
                    ScrollView {
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())],
                                  spacing: AppTheme.Spacing.md) {
                            ForEach(vm.matches) { match in
                                NavigationLink {
                                    UserProfileView(match: match)
                                } label: {
                                    MatchCard(match: match,
                                              isFollowing: vm.followingIds.contains(match.id)) {
                                        await vm.toggleFollow(match)
                                    }
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding()
                    }
                    .refreshable { await vm.loadMatches() }
                }
            }
            .navigationTitle("Explore")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    NavigationLink { SearchView() } label: {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(AppTheme.Colors.primary)
                    }
                }
            }
        }
        .task { await vm.loadMatches() }
    }
}

struct MatchCard: View {
    let match: MatchUser
    let isFollowing: Bool
    let onFollow: () async -> Void

    var body: some View {
        VStack(spacing: AppTheme.Spacing.sm) {
            AvatarView(initials: match.initials, size: 56)

            VStack(spacing: 3) {
                Text(match.displayName)
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(1)
                if let major = match.major {
                    Text(major)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }
            }

            if let score = match.matchScore, score > 0 {
                Text("\(match.matchPercentage)% match")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(AppTheme.Colors.primary)
                    .padding(.horizontal, AppTheme.Spacing.xs)
                    .padding(.vertical, 3)
                    .background(AppTheme.Colors.primarySoft)
                    .cornerRadius(AppTheme.Radius.sm)
            }

            if let interests = match.interests, !interests.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: AppTheme.Spacing.xxs) {
                        ForEach(interests.prefix(3), id: \.self) { interest in
                            Text(interest)
                                .font(.system(size: 10))
                                .foregroundColor(.secondary)
                                .padding(.horizontal, 6).padding(.vertical, 3)
                                .background(Color(.systemGray6))
                                .cornerRadius(6)
                        }
                    }
                }
            }

            Button {
                Task { await onFollow() }
            } label: {
                Text(isFollowing ? "Following" : "Follow")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(isFollowing ? AppTheme.Colors.primary : .white)
                    .padding(.horizontal, AppTheme.Spacing.lg)
                    .padding(.vertical, 7)
                    .background(isFollowing ? Color.clear : AppTheme.Colors.primary)
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(AppTheme.Colors.primary, lineWidth: isFollowing ? 1.5 : 0)
                    )
                    .cornerRadius(20)
            }
            .accessibilityLabel(isFollowing ? "Unfollow \(match.displayName)" : "Follow \(match.displayName)")
        }
        .padding(14)
        .themeCard()
    }
}
