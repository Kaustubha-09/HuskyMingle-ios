import SwiftUI

/// Public profile screen — pushed from Explore, Search, comments, etc.
/// Shows avatar, name, university/major, bio, stats, interests/skills, follow CTA.
struct UserProfileView: View {
    @StateObject private var vm: UserProfileViewModel
    /// Client-side mode of the *viewing* user — for now we don't have a mode
    /// stored per-user on the backend, so we display our own mode here as a
    /// preview of how it will look once the backend wires it up.
    @AppStorage(HMMode.storageKey) private var rawMode: String = HMMode.study.rawValue

    init(username: String, seed: MatchUser? = nil) {
        _vm = StateObject(wrappedValue: UserProfileViewModel(username: username, seed: seed))
    }

    /// Convenience: build directly from a MatchCard's data (Explore tab).
    init(match: MatchUser) {
        let username = match.username ?? match.id
        _vm = StateObject(wrappedValue: UserProfileViewModel(username: username, seed: match))
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                header
                Divider().padding(.vertical, AppTheme.Spacing.sm)
                statsRow
                Divider().padding(.vertical, AppTheme.Spacing.sm)
                tagSections
                if let error = vm.errorMessage {
                    Text(error)
                        .font(AppTheme.Fonts.caption())
                        .foregroundColor(.secondary)
                        .padding()
                }
            }
        }
        .navigationTitle(vm.displayName)
        .navigationBarTitleDisplayMode(.inline)
        .task { await vm.load() }
    }

    // MARK: - Header

    @ViewBuilder
    private var header: some View {
        VStack(spacing: AppTheme.Spacing.sm) {
            AvatarView(initials: vm.initials, size: 92)
                .padding(.top, AppTheme.Spacing.xl)

            VStack(spacing: AppTheme.Spacing.xxs) {
                Text(vm.displayName)
                    .font(AppTheme.Fonts.title2(.bold))
                Text("@\(vm.profile?.username ?? vm.username)")
                    .font(AppTheme.Fonts.subheadline())
                    .foregroundColor(.secondary)

                if let university = vm.resolvedProfile?.university {
                    Label(university, systemImage: "building.columns.fill")
                        .font(AppTheme.Fonts.caption(.semibold))
                        .foregroundColor(AppTheme.Colors.primary)
                        .padding(.top, 2)
                }

                if let major = vm.resolvedProfile?.major {
                    Text(major)
                        .font(AppTheme.Fonts.caption())
                        .foregroundColor(.secondary)
                }

                if let bio = vm.resolvedProfile?.bio, !bio.isEmpty {
                    Text(bio)
                        .font(AppTheme.Fonts.subheadline())
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, AppTheme.Spacing.xl)
                        .padding(.top, AppTheme.Spacing.xs)
                }

                if let mode = HMMode(rawValue: rawMode) {
                    ModeBadge(mode: mode)
                        .padding(.top, AppTheme.Spacing.xs)
                }
            }

            HStack(spacing: AppTheme.Spacing.sm) {
                followButton
                Button {
                    // Reserved: open a DM thread with this user.
                } label: {
                    Text("Message")
                        .font(AppTheme.Fonts.headline())
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(AppTheme.Colors.primary.opacity(0.10))
                        .foregroundColor(AppTheme.Colors.primary)
                        .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous))
                }
                .disabled(true) // not wired until conversations support /open-with-user
                .opacity(0.5)
            }
            .padding(.horizontal, AppTheme.Spacing.lg)
            .padding(.top, AppTheme.Spacing.xs)
        }
        .frame(maxWidth: .infinity)
        .padding(.bottom, AppTheme.Spacing.md)
    }

    @ViewBuilder
    private var followButton: some View {
        Button {
            Task { await vm.toggleFollow() }
        } label: {
            HStack(spacing: 6) {
                if vm.isMutating { ProgressView().tint(.white) }
                Image(systemName: vm.isFollowing ? "checkmark" : "plus")
                Text(vm.isFollowing ? "Following" : "Follow")
            }
            .font(AppTheme.Fonts.headline())
            .foregroundColor(vm.isFollowing ? AppTheme.Colors.primary : .white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(vm.isFollowing ? Color.clear : AppTheme.Colors.primary)
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous)
                    .stroke(AppTheme.Colors.primary, lineWidth: vm.isFollowing ? 1.5 : 0)
            )
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous))
        }
        .disabled(vm.isMutating)
    }

    // MARK: - Stats

    @ViewBuilder
    private var statsRow: some View {
        HStack {
            statItem(label: "Posts", value: "\(vm.profile?.posts ?? 0)")
            Divider().frame(height: 30)
            NavigationLink {
                if let id = vm.profile?.id ?? vm.seed?.id {
                    UserListView(userId: id, mode: .followers)
                }
            } label: {
                statItem(label: "Followers", value: "\(vm.profile?.followers ?? 0)")
            }
            .buttonStyle(.plain)
            Divider().frame(height: 30)
            NavigationLink {
                if let id = vm.profile?.id ?? vm.seed?.id {
                    UserListView(userId: id, mode: .following)
                }
            } label: {
                statItem(label: "Following", value: "\(vm.profile?.following ?? 0)")
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal)
    }

    @ViewBuilder
    private func statItem(label: String, value: String) -> some View {
        VStack(spacing: AppTheme.Spacing.xxs) {
            Text(value)
                .font(AppTheme.Fonts.headline())
            Text(label)
                .font(AppTheme.Fonts.caption())
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Tag sections

    @ViewBuilder
    private var tagSections: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
            if let interests = vm.resolvedProfile?.interests, !interests.isEmpty {
                tagBlock(title: "Interests", values: interests)
            }
            if let skills = vm.resolvedProfile?.skills, !skills.isEmpty {
                tagBlock(title: "Skills", values: skills)
            }
            if let languages = vm.resolvedProfile?.languages, !languages.isEmpty {
                tagBlock(title: "Languages", values: languages)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.bottom, AppTheme.Spacing.lg)
    }

    @ViewBuilder
    private func tagBlock(title: String, values: [String]) -> some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
            Text(title)
                .font(AppTheme.Fonts.subheadline(.semibold))
                .padding(.horizontal)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: AppTheme.Spacing.xs) {
                    ForEach(values, id: \.self) { v in HMChip(text: v) }
                }
                .padding(.horizontal)
            }
        }
    }
}
