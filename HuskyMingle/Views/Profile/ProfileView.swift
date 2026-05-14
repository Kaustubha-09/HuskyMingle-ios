import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var auth: AuthService
    @State private var showSettings = false

    private let huskyRed = Color.huskyRed
    private let gold = Color.huskyGold

    private var moreItems: [(String, String, AnyView)] {
        [
            ("Circles", "person.3.sequence.fill", AnyView(CirclesView())),
            ("Courses", "book.fill", AnyView(CoursesView())),
            ("Events", "calendar", AnyView(EventsView())),
            ("Jobs", "briefcase.fill", AnyView(JobsView())),
            ("Communities", "person.3.fill", AnyView(CommunitiesView())),
            ("Notifications", "bell.fill", AnyView(NotificationsView())),
            ("Polls", "chart.bar.fill", AnyView(PollsView())),
            ("Q&A", "questionmark.bubble.fill", AnyView(QAView())),
            ("Gaming", "gamecontroller.fill", AnyView(GamingView())),
            ("Audio Rooms", "waveform", AnyView(AudioView())),
            ("Reels", "play.rectangle.fill", AnyView(ReelsView())),
            ("Live", "antenna.radiowaves.left.and.right", AnyView(LiveView())),
            ("Bookmarks", "bookmark.fill", AnyView(BookmarksView()))
        ]
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    profileHeader

                    Divider().padding(.vertical, 8)

                    // Mode switcher — the academic-Bumble mode picker.
                    ModeSwitcher()
                        .padding(.vertical, AppTheme.Spacing.xs)

                    Divider().padding(.vertical, 8)

                    // Followers / Following navigation
                    if let currentId = auth.currentUser?.id {
                        followNavRow(currentId: currentId)
                        Divider().padding(.vertical, 8)
                    }

                    if let interests = auth.currentUser?.profile?.interests, !interests.isEmpty {
                        interestsSection(interests)
                        Divider().padding(.vertical, 8)
                    }

                    moreSection
                }
            }
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showSettings = true
                    } label: {
                        Image(systemName: "gear").foregroundColor(huskyRed)
                    }
                }
            }
            .sheet(isPresented: $showSettings) {
                SettingsView()
            }
        }
    }

    @ViewBuilder
    private var profileHeader: some View {
        VStack(spacing: 12) {
            AvatarView(initials: auth.currentUser?.avatarInitials ?? "HM", size: 80)
                .padding(.top, 20)

            VStack(spacing: 4) {
                Text(auth.currentUser?.displayName ?? "Husky")
                    .font(.title2.bold())
                Text("@\(auth.currentUser?.username ?? "huskymingle")")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                if let university = auth.currentUser?.profile?.university {
                    Label(university, systemImage: "building.columns.fill")
                        .font(.caption)
                        .foregroundColor(huskyRed)
                }
                if let major = auth.currentUser?.profile?.major {
                    Text(major)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                if let bio = auth.currentUser?.profile?.bio {
                    Text(bio)
                        .font(.subheadline)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                        .padding(.top, 4)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.bottom, 16)
    }

    @ViewBuilder
    private func followNavRow(currentId: String) -> some View {
        HStack(spacing: AppTheme.Spacing.sm) {
            NavigationLink {
                UserListView(userId: currentId, mode: .followers)
            } label: {
                VStack(spacing: 2) {
                    Image(systemName: "person.2.fill")
                        .foregroundColor(AppTheme.Colors.primary)
                    Text("Followers")
                        .font(AppTheme.Fonts.caption(.semibold))
                        .foregroundColor(.primary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, AppTheme.Spacing.sm)
                .background(AppTheme.Colors.primarySoft)
                .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.md))
            }
            .buttonStyle(.plain)

            NavigationLink {
                UserListView(userId: currentId, mode: .following)
            } label: {
                VStack(spacing: 2) {
                    Image(systemName: "person.fill.checkmark")
                        .foregroundColor(AppTheme.Colors.primary)
                    Text("Following")
                        .font(AppTheme.Fonts.caption(.semibold))
                        .foregroundColor(.primary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, AppTheme.Spacing.sm)
                .background(AppTheme.Colors.primarySoft)
                .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.md))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal)
    }

    @ViewBuilder
    private func interestsSection(_ interests: [String]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Interests")
                .font(.subheadline.weight(.semibold))
                .padding(.horizontal)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(interests, id: \.self) { interest in
                        Text(interest)
                            .font(.caption.weight(.medium))
                            .foregroundColor(huskyRed)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(huskyRed.opacity(0.1))
                            .cornerRadius(10)
                    }
                }
                .padding(.horizontal)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private var moreSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("More")
                .font(.subheadline.weight(.semibold))
                .foregroundColor(.secondary)
                .padding(.horizontal)
                .padding(.top, 4)
                .padding(.bottom, 8)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(moreItems, id: \.0) { item in
                    NavigationLink(destination: item.2) {
                        VStack(spacing: 8) {
                            Image(systemName: item.1)
                                .font(.title3)
                                .foregroundColor(huskyRed)
                                .frame(width: 44, height: 44)
                                .background(huskyRed.opacity(0.08))
                                .cornerRadius(12)
                            Text(item.0)
                                .font(.caption)
                                .foregroundColor(.primary)
                                .lineLimit(1)
                        }
                        .padding(.vertical, 8)
                        .frame(maxWidth: .infinity)
                        .background(Color(.systemBackground))
                        .cornerRadius(12)
                        .shadow(color: .black.opacity(0.04), radius: 4, x: 0, y: 1)
                    }
                }
            }
            .padding(.horizontal)
            .padding(.bottom, 20)
        }
    }
}
