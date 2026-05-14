import SwiftUI

struct CircleDetailView: View {
    let circle: HMCircle
    @State private var draft = ""

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
                    header
                    Divider().padding(.vertical, AppTheme.Spacing.xs)
                    membersSection
                    Divider().padding(.vertical, AppTheme.Spacing.xs)
                    placeholderChat
                }
                .padding(.bottom, AppTheme.Spacing.xl)
            }

            composer
        }
        .navigationTitle(circle.emoji + " " + circle.name)
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    private var header: some View {
        VStack(spacing: AppTheme.Spacing.xs) {
            ZStack {
                Circle().fill(AppTheme.Colors.primarySoft).frame(width: 88, height: 88)
                Text(circle.emoji).font(.system(size: 44))
            }
            Text(circle.name)
                .font(AppTheme.Fonts.title2(.semibold))
            Text("\(circle.memberHandles.count) member\(circle.memberHandles.count == 1 ? "" : "s")")
                .font(AppTheme.Fonts.caption())
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, AppTheme.Spacing.md)
    }

    @ViewBuilder
    private var membersSection: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
            Text("Members")
                .font(AppTheme.Fonts.headline())
                .padding(.horizontal)
            if circle.memberHandles.isEmpty {
                Text("Add members by tapping ⋯ → Edit.")
                    .font(AppTheme.Fonts.caption())
                    .foregroundColor(.secondary)
                    .padding(.horizontal)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: AppTheme.Spacing.sm) {
                        ForEach(circle.memberHandles, id: \.self) { handle in
                            VStack(spacing: 4) {
                                AvatarView(initials: initials(from: handle), size: 56)
                                Text("@\(handle)")
                                    .font(AppTheme.Fonts.caption2())
                                    .lineLimit(1)
                            }
                            .frame(width: 70)
                        }
                    }
                    .padding(.horizontal)
                }
            }
        }
    }

    @ViewBuilder
    private var placeholderChat: some View {
        VStack(spacing: AppTheme.Spacing.sm) {
            Image(systemName: "bubble.left.and.bubble.right")
                .font(.system(size: 48))
                .foregroundColor(.secondary)
            Text("Group chat coming soon")
                .font(AppTheme.Fonts.subheadline(.semibold))
            Text("Once the backend supports many-participant conversations, this Circle becomes a group chat with read receipts.")
                .font(AppTheme.Fonts.caption())
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, AppTheme.Spacing.xl)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, AppTheme.Spacing.lg)
    }

    @ViewBuilder
    private var composer: some View {
        HStack(spacing: AppTheme.Spacing.sm) {
            TextField("Share with this Circle…", text: $draft, axis: .vertical)
                .lineLimit(1...3)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(Color(.systemGray6))
                .cornerRadius(20)
            Button {
                HapticService.trigger(.soft)
                draft = ""
            } label: {
                Image(systemName: "paperplane.fill")
                    .foregroundColor(.white)
                    .padding(10)
                    .background(draft.isEmpty ? Color.gray : AppTheme.Colors.primary)
                    .clipShape(Circle())
            }
            .disabled(draft.isEmpty)
        }
        .padding(.horizontal)
        .padding(.vertical, 10)
        .background(AppTheme.Colors.surface)
        .overlay(Divider(), alignment: .top)
    }

    private func initials(from handle: String) -> String {
        String(handle.prefix(2)).uppercased()
    }
}
