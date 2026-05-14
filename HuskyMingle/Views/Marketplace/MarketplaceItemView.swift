import SwiftUI

/// Detail page for a marketplace listing — mirror of UserProfileView in shape.
struct MarketplaceItemView: View {
    let item: MarketplaceItem
    @State private var contactMessage = "Hi! Is this still available?"
    @State private var showContact = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
                imageHero
                titleAndPrice
                metaRow

                if let description = item.description, !description.isEmpty {
                    section("Description") {
                        Text(description)
                            .font(AppTheme.Fonts.body())
                            .foregroundColor(.primary)
                    }
                }

                if let seller = item.seller {
                    section("Seller") {
                        sellerCard(seller: seller)
                    }
                }
            }
            .padding(.bottom, AppTheme.Spacing.xxl)
        }
        .safeAreaInset(edge: .bottom) { contactBar }
        .navigationTitle(item.title)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showContact) {
            contactSheet
        }
    }

    // MARK: - Hero image

    @ViewBuilder
    private var imageHero: some View {
        AsyncCachedImage(urlString: item.imageUrl) {
            placeholder
        }
        .frame(height: 280)
        .frame(maxWidth: .infinity)
        .clipped()
        .background(Color(.systemGray6))
    }

    private var placeholder: some View {
        Image(systemName: "photo.fill")
            .font(.system(size: 64))
            .foregroundColor(.secondary)
    }

    // MARK: - Title + price

    @ViewBuilder
    private var titleAndPrice: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
            Text(item.title)
                .font(AppTheme.Fonts.title2())
            if let price = item.price {
                Text(String(format: "$%.2f", price))
                    .font(AppTheme.Fonts.title(.heavy))
                    .foregroundColor(AppTheme.Colors.primary)
            }
        }
        .padding(.horizontal)
    }

    @ViewBuilder
    private var metaRow: some View {
        HStack(spacing: AppTheme.Spacing.sm) {
            if let condition = item.condition {
                HMChip(text: condition)
            }
            if let category = item.category {
                HMChip(text: category)
            }
            Spacer()
        }
        .padding(.horizontal)
    }

    // MARK: - Seller card

    @ViewBuilder
    private func sellerCard(seller: Author) -> some View {
        HStack(spacing: AppTheme.Spacing.sm) {
            AvatarView(initials: seller.initials, size: 44)
            VStack(alignment: .leading, spacing: 2) {
                Text(seller.displayName)
                    .font(AppTheme.Fonts.headline())
                if let username = seller.username {
                    Text("@\(username)")
                        .font(AppTheme.Fonts.caption())
                        .foregroundColor(.secondary)
                }
            }
            Spacer()
            if let username = seller.username {
                NavigationLink {
                    UserProfileView(username: username)
                } label: {
                    Text("View")
                        .font(AppTheme.Fonts.caption(.semibold))
                        .foregroundColor(AppTheme.Colors.primary)
                        .padding(.horizontal, AppTheme.Spacing.md)
                        .padding(.vertical, AppTheme.Spacing.xs)
                        .overlay(
                            Capsule().stroke(AppTheme.Colors.primary, lineWidth: 1.2)
                        )
                }
            }
        }
        .padding(AppTheme.Spacing.sm)
        .themeCard()
        .padding(.horizontal)
    }

    // MARK: - Contact bar

    @ViewBuilder
    private var contactBar: some View {
        HStack(spacing: AppTheme.Spacing.sm) {
            Button {
                // Save / bookmark — backend route TBD on /marketplace/:id/save
            } label: {
                Image(systemName: "bookmark")
                    .font(.title3)
                    .foregroundColor(AppTheme.Colors.primary)
                    .frame(width: 50, height: 50)
                    .background(AppTheme.Colors.primarySoft)
                    .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.md))
            }

            Button {
                showContact = true
            } label: {
                Text("Contact Seller")
                    .font(AppTheme.Fonts.headline())
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(AppTheme.Colors.primary)
                    .foregroundColor(.white)
                    .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.md))
            }
        }
        .padding()
        .background(.regularMaterial)
    }

    // MARK: - Contact sheet

    @ViewBuilder
    private var contactSheet: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
                Text("Message to \(item.seller?.displayName ?? "seller")")
                    .font(AppTheme.Fonts.headline())
                TextEditor(text: $contactMessage)
                    .frame(minHeight: 140)
                    .padding(8)
                    .background(Color(.systemGray6))
                    .cornerRadius(AppTheme.Radius.md)
                Spacer()
                Text("This will start a conversation with the seller in Messages.")
                    .font(AppTheme.Fonts.caption())
                    .foregroundColor(.secondary)
            }
            .padding()
            .navigationTitle("Contact")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { showContact = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Send") {
                        // TODO(backend): POST /conversations/open-with-user/:sellerId
                        // for now this is a no-op + dismiss.
                        showContact = false
                    }
                    .disabled(contactMessage.isEmpty)
                }
            }
        }
        .presentationDetents([.medium])
    }

    // MARK: - Section helper

    @ViewBuilder
    private func section<Content: View>(_ title: String, @ViewBuilder _ content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
            Text(title)
                .font(AppTheme.Fonts.subheadline(.semibold))
                .padding(.horizontal)
            content()
                .padding(.horizontal)
        }
    }
}
