import SwiftUI

struct MarketplaceView: View {
    @State private var items: [MarketplaceItem] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var searchText = ""

    var filtered: [MarketplaceItem] {
        guard !searchText.isEmpty else { return items }
        return items.filter { $0.title.localizedCaseInsensitiveContains(searchText) }
    }

    var body: some View {
        NavigationStack {
            Group {
                if isLoading && items.isEmpty {
                    ProgressView("Loading marketplace...")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if let error = errorMessage, items.isEmpty {
                    ContentUnavailableView {
                        Label("Failed to Load", systemImage: "storefront")
                    } description: { Text(error) } actions: {
                        Button("Retry") { Task { await load() } }
                            .buttonStyle(.borderedProminent).tint(AppTheme.Colors.primary)
                    }
                } else if filtered.isEmpty {
                    ContentUnavailableView("No Listings", systemImage: "storefront",
                                           description: Text("Be the first to list something!"))
                } else {
                    ScrollView {
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())],
                                  spacing: AppTheme.Spacing.md) {
                            ForEach(filtered) { item in
                                NavigationLink {
                                    MarketplaceItemView(item: item)
                                } label: {
                                    MarketplaceCard(item: item)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding()
                    }
                    .searchable(text: $searchText, prompt: "Search listings...")
                    .refreshable { await load() }
                }
            }
            .navigationTitle("Marketplace")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { } label: {
                        Image(systemName: "plus.circle.fill")
                            .foregroundColor(AppTheme.Colors.primary)
                    }
                }
            }
        }
        .task { await load() }
    }

    private func load() async {
        isLoading = true; errorMessage = nil
        do {
            items = try await APIService.shared.getList(MarketplaceResponse.self, path: "/marketplace")
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}

// MARK: - Card

struct MarketplaceCard: View {
    let item: MarketplaceItem

    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
            ZStack {
                RoundedRectangle(cornerRadius: AppTheme.Radius.md)
                    .fill(Color(.systemGray6))
                    .frame(height: 110)

                AsyncCachedImage(urlString: item.imageUrl) {
                    Image(systemName: "photo.fill")
                        .font(.system(size: 32))
                        .foregroundColor(.secondary)
                }
                .frame(height: 110)
                .clipped()
                .cornerRadius(AppTheme.Radius.md)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(item.title).font(.caption.weight(.semibold)).lineLimit(2)
                if let price = item.price {
                    Text(String(format: "$%.2f", price))
                        .font(.subheadline.weight(.bold))
                        .foregroundColor(AppTheme.Colors.primary)
                }
                if let condition = item.condition {
                    Text(condition).font(.caption2).foregroundColor(.secondary)
                }
                if let seller = item.seller {
                    Text("By \(seller.displayName)").font(.caption2).foregroundColor(.secondary)
                }
            }
            .padding(.horizontal, 6)
            .padding(.bottom, AppTheme.Spacing.xs)
        }
        .background(AppTheme.Colors.surface)
        .cornerRadius(AppTheme.Radius.md)
        .shadow(color: .black.opacity(0.06), radius: 5, x: 0, y: 1)
    }
}
