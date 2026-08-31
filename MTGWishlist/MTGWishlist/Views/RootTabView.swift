import SwiftUI

struct RootTabView: View {
    var body: some View {
        TabView {
            WishlistView()
                .tabItem { Label("Wishlist", systemImage: "star") }
            SearchView()
                .tabItem { Label("Search", systemImage: "magnifyingglass") }
            SettingsView()
                .tabItem { Label("Settings", systemImage: "gearshape") }
        }
    }
}