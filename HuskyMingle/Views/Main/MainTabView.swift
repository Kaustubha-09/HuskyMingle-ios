import SwiftUI

struct MainTabView: View {
    private let huskyRed = Color(red: 139/255, green: 0, blue: 0)

    var body: some View {
        TabView {
            FeedView()
                .tabItem { Label("Feed", systemImage: "house.fill") }

            ExploreView()
                .tabItem { Label("Explore", systemImage: "safari.fill") }

            ConversationsView()
                .tabItem { Label("Messages", systemImage: "message.fill") }

            MarketplaceView()
                .tabItem { Label("Market", systemImage: "storefront.fill") }

            ProfileView()
                .tabItem { Label("Profile", systemImage: "person.fill") }
        }
        .tint(huskyRed)
    }
}
