import SwiftUI
import PhotosUI

struct CreateStoryView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var auth: AuthService

    @State private var pickerItem: PhotosPickerItem?
    @State private var selectedImage: UIImage?
    @State private var caption: String = ""
    @State private var isPosting = false
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                preview

                VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
                    PhotosPicker(selection: $pickerItem, matching: .images, photoLibrary: .shared()) {
                        Label(selectedImage == nil ? "Choose Photo" : "Change Photo",
                              systemImage: "photo.on.rectangle.angled")
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(AppTheme.Colors.primarySoft)
                            .foregroundColor(AppTheme.Colors.primary)
                            .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.md))
                    }
                    .onChange(of: pickerItem) { _, newValue in
                        Task { await loadPicked(newValue) }
                    }

                    TextField("Caption (optional)…", text: $caption, axis: .vertical)
                        .lineLimit(1...3)
                        .padding()
                        .background(Color(.systemGray6))
                        .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.md))

                    if let errorMessage {
                        Text(errorMessage)
                            .font(AppTheme.Fonts.caption())
                            .foregroundColor(.red)
                    }

                    Spacer(minLength: 0)
                }
                .padding()
            }
            .navigationTitle("New Story")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Share") {
                        Task { await post() }
                    }
                    .disabled(selectedImage == nil || isPosting)
                    .fontWeight(.semibold)
                }
            }
        }
    }

    // MARK: - Preview

    @ViewBuilder
    private var preview: some View {
        ZStack {
            AppTheme.Colors.brandGradient
                .ignoresSafeArea(edges: .top)
            if let image = selectedImage {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .clipped()
            } else {
                VStack(spacing: AppTheme.Spacing.sm) {
                    Image(systemName: "photo.stack")
                        .font(.system(size: 56))
                        .foregroundColor(.white.opacity(0.8))
                    Text("Pick a photo to share for 24 hours")
                        .font(AppTheme.Fonts.subheadline())
                        .foregroundColor(.white.opacity(0.9))
                }
            }
            if let caption = trimmedCaption {
                VStack {
                    Spacer()
                    Text(caption)
                        .font(AppTheme.Fonts.headline())
                        .foregroundColor(.white)
                        .padding(.horizontal, AppTheme.Spacing.md)
                        .padding(.vertical, AppTheme.Spacing.xs)
                        .background(Color.black.opacity(0.45))
                        .clipShape(Capsule())
                        .padding(.bottom, AppTheme.Spacing.lg)
                }
            }
        }
        .frame(height: 320)
        .clipped()
    }

    private var trimmedCaption: String? {
        let t = caption.trimmingCharacters(in: .whitespacesAndNewlines)
        return t.isEmpty ? nil : t
    }

    // MARK: - Actions

    private func loadPicked(_ item: PhotosPickerItem?) async {
        guard let item else { return }
        do {
            if let data = try await item.loadTransferable(type: Data.self),
               let image = UIImage(data: data) {
                selectedImage = image
                HapticService.trigger(.soft)
            }
        } catch {
            errorMessage = "Couldn't load that photo."
        }
    }

    private func post() async {
        guard let image = selectedImage else { return }
        isPosting = true
        defer { isPosting = false }
        do {
            _ = try await Task.detached(priority: .userInitiated) { @MainActor in
                try StoriesStore.shared.add(
                    image: image,
                    caption: trimmedCaption,
                    authorName: auth.currentUser?.displayName ?? "Husky",
                    authorInitials: auth.currentUser?.avatarInitials ?? "HM"
                )
            }.value
            HapticService.trigger(.success)
            dismiss()
        } catch {
            errorMessage = error.localizedDescription
            HapticService.trigger(.error)
        }
    }
}
