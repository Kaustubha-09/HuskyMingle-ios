import SwiftUI

struct CreateCircleView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var emoji = "👥"
    @State private var memberText = ""

    private let emojiChoices = ["👥", "📚", "💼", "🎨", "🎮", "🏈", "🎓", "🔬", "🎵", "🌱"]

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespaces)
    }

    private var members: [String] {
        memberText
            .split(whereSeparator: { ",\n ".contains($0) })
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Name") {
                    TextField("e.g. CS 4530 study squad", text: $name)
                }
                Section("Emoji") {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: AppTheme.Spacing.sm) {
                            ForEach(emojiChoices, id: \.self) { e in
                                Button {
                                    HapticService.trigger(.selection)
                                    emoji = e
                                } label: {
                                    Text(e)
                                        .font(.title)
                                        .frame(width: 44, height: 44)
                                        .background(emoji == e ? AppTheme.Colors.primarySoft : Color.clear)
                                        .clipShape(Circle())
                                        .overlay(
                                            Circle().stroke(
                                                emoji == e ? AppTheme.Colors.primary : Color.clear,
                                                lineWidth: 1.5
                                            )
                                        )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.vertical, AppTheme.Spacing.xs)
                    }
                }
                Section("Members") {
                    TextField("Usernames, comma-separated", text: $memberText, axis: .vertical)
                        .lineLimit(2...5)
                    if !members.isEmpty {
                        Text("\(members.count) member\(members.count == 1 ? "" : "s")")
                            .font(AppTheme.Fonts.caption())
                            .foregroundColor(.secondary)
                    }
                }
                Section {
                    Text("Circles are private. Posts you share to a Circle are only visible to its members.")
                        .font(AppTheme.Fonts.caption())
                        .foregroundColor(.secondary)
                }
            }
            .navigationTitle("New Circle")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") {
                        CirclesStore.shared.create(
                            name: trimmedName,
                            emoji: emoji,
                            members: members
                        )
                        HapticService.trigger(.success)
                        dismiss()
                    }
                    .disabled(trimmedName.isEmpty)
                    .fontWeight(.semibold)
                }
            }
        }
    }
}
