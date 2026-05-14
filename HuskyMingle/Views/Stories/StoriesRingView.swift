import SwiftUI

/// Horizontal scroll above the Feed: "Your Story" + every active story.
/// Tap the leading bubble to compose; tap any other bubble to view fullscreen.
struct StoriesRingView: View {
    @ObservedObject private var store = StoriesStore.shared
    @EnvironmentObject private var auth: AuthService
    @State private var showComposer = false
    @State private var viewingStory: HMStory?

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: AppTheme.Spacing.md) {
                composerBubble
                ForEach(store.active) { story in
                    Button {
                        viewingStory = story
                    } label: {
                        storyBubble(story)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal)
            .padding(.vertical, AppTheme.Spacing.xs)
        }
        .sheet(isPresented: $showComposer) {
            CreateStoryView()
        }
        .fullScreenCover(item: $viewingStory) { story in
            StoryViewerView(initialStory: story)
        }
        .task { store.reapExpired() }
    }

    // MARK: - Bubbles

    @ViewBuilder
    private var composerBubble: some View {
        Button {
            showComposer = true
        } label: {
            VStack(spacing: 6) {
                ZStack(alignment: .bottomTrailing) {
                    AvatarView(
                        initials: auth.currentUser?.avatarInitials ?? "HM",
                        size: 64
                    )
                    Image(systemName: "plus.circle.fill")
                        .font(.title3)
                        .foregroundStyle(.white, AppTheme.Colors.primary)
                        .background(Circle().fill(.white).padding(2))
                        .offset(x: 4, y: 4)
                }
                Text("Your Story")
                    .font(AppTheme.Fonts.caption2())
                    .foregroundColor(.primary)
                    .lineLimit(1)
            }
            .frame(width: 78)
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private func storyBubble(_ story: HMStory) -> some View {
        VStack(spacing: 6) {
            ZStack {
                Circle()
                    .stroke(AppTheme.Colors.brandGradient, lineWidth: 2.5)
                    .frame(width: 68, height: 68)

                if let url = store.imageURL(for: story),
                   let data = try? Data(contentsOf: url),
                   let uiImage = UIImage(data: data) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 60, height: 60)
                        .clipShape(Circle())
                } else {
                    AvatarView(initials: story.authorInitials, size: 60)
                }
            }
            Text(story.authorName)
                .font(AppTheme.Fonts.caption2())
                .foregroundColor(.primary)
                .lineLimit(1)
        }
        .frame(width: 78)
    }
}
