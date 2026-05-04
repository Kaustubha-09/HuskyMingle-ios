import SwiftUI

struct MarketplaceView: View {
    @State private var items: [MarketplaceItem] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var searchText = ""

    private let huskyRed = Color(red: 139/255, green: 0, blue: 0)
    private let gold = Color(red: 255/255, green: 215/255, blue: 0)

    var filtered: [MarketplaceItem] {
        guard !searchText.isEmpty else { return items }
        return items.filter { $0.title.localizedCaseInsensitiveContains(searchText) }
    }

    var body: some View {
        NavigationStack {
            Group {
                if isLoading && items.isEmpty {
                    ProgressView("Loading marketplace...").frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if let error = errorMessage, items.isEmpty {
                    ContentUnavailableView {
                        Label("Failed to Load", systemImage: "storefront")
                    } description: { Text(error) } actions: {
                        Button("Retry") { Task { await load() } }
                            .buttonStyle(.borderedProminent).tint(huskyRed)
                    }
                } else if filtered.isEmpty {
                    ContentUnavailableView("No Listings", systemImage: "storefront",
                                           description: Text("Be the first to list something!"))
                } else {
                    ScrollView {
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
                            ForEach(filtered) { item in
                                MarketplaceCard(item: item)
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
                        Image(systemName: "plus.circle.fill").foregroundColor(huskyRed)
                    }
                }
            }
        }
        .task { await load() }
    }

    private func load() async {
        isLoading = true; errorMessage = nil
        do {
            let r: MarketplaceResponse = try await APIService.shared.get("/marketplace")
            items = r.resolved
        } catch {
            do {
                let d: [MarketplaceItem] = try await APIService.shared.get("/marketplace")
                items = d
            } catch { errorMessage = error.localizedDescription }
        }
        isLoading = false
    }
}

struct MarketplaceCard: View {
    let item: MarketplaceItem
    private let huskyRed = Color(red: 139/255, green: 0, blue: 0)

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ZStack {
                RoundedRectangle(cornerRadius: 10).fill(Color(.systemGray6)).frame(height: 110)
                Image(systemName: "photo.fill").font(.system(size: 32)).foregroundColor(.secondary)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(item.title).font(.caption.weight(.semibold)).lineLimit(2)
                if let price = item.price {
                    Text(String(format: "$%.2f", price))
                        .font(.subheadline.weight(.bold)).foregroundColor(huskyRed)
                }
                if let condition = item.condition {
                    Text(condition).font(.caption2).foregroundColor(.secondary)
                }
                if let seller = item.seller {
                    Text("By \(seller.displayName)").font(.caption2).foregroundColor(.secondary)
                }
            }
            .padding(.horizontal, 6)
            .padding(.bottom, 8)
        }
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.06), radius: 5, x: 0, y: 1)
    }
}
