import SwiftUI

/// Full-screen story viewer with auto-advance + tap-to-skip.
/// Single-story for now; can be extended to a chain of stories per author.
struct StoryViewerView: View {
    let initialStory: HMStory

    @Environment(\.dismiss) private var dismiss
    @State private var progress: Double = 0
    @State private var timer: Timer?

    private let durationSeconds: Double = 5
    private let tickInterval: TimeInterval = 0.05

    var body: some View {
        ZStack(alignment: .top) {
            Color.black.ignoresSafeArea()

            if let url = StoriesStore.shared.imageURL(for: initialStory),
               let data = try? Data(contentsOf: url),
               let uiImage = UIImage(data: data) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .ignoresSafeArea()
            } else {
                VStack {
                    Spacer()
                    Text("Image not found")
                        .foregroundColor(.white)
                    Spacer()
                }
            }

            // Progress bar
            VStack(spacing: AppTheme.Spacing.xs) {
                ProgressView(value: progress)
                    .progressViewStyle(.linear)
                    .tint(.white)
                    .background(Color.white.opacity(0.2))

                HStack(spacing: AppTheme.Spacing.sm) {
                    AvatarView(initials: initialStory.authorInitials, size: 32)
                    VStack(alignment: .leading, spacing: 0) {
                        Text(initialStory.authorName)
                            .font(AppTheme.Fonts.caption(.semibold))
                            .foregroundColor(.white)
                        Text(initialStory.createdAt.shortRelative + " ago")
                            .font(AppTheme.Fonts.caption2())
                            .foregroundColor(.white.opacity(0.8))
                    }
                    Spacer()
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.title3)
                            .foregroundColor(.white)
                            .padding(8)
                            .background(Color.black.opacity(0.3))
                            .clipShape(Circle())
                    }
                }
            }
            .padding(.horizontal)
            .padding(.top, AppTheme.Spacing.sm)

            if let caption = initialStory.caption {
                VStack {
                    Spacer()
                    Text(caption)
                        .font(AppTheme.Fonts.headline())
                        .foregroundColor(.white)
                        .padding(.horizontal, AppTheme.Spacing.md)
                        .padding(.vertical, AppTheme.Spacing.xs)
                        .background(Color.black.opacity(0.45))
                        .clipShape(Capsule())
                        .padding(.bottom, AppTheme.Spacing.xl)
                }
            }
        }
        .onTapGesture {
            dismiss()
        }
        .onAppear { startTimer() }
        .onDisappear { timer?.invalidate() }
    }

    private func startTimer() {
        progress = 0
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: tickInterval, repeats: true) { t in
            let inc = tickInterval / durationSeconds
            Task { @MainActor in
                if progress >= 1.0 {
                    t.invalidate()
                    dismiss()
                } else {
                    progress += inc
                }
            }
        }
    }
}
