import SwiftUI
import SwiftData

@main
struct MTGWishlistApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([WishlistItem.self, PricePoint.self])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        do {
            return try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            RootTabView()
        }
        .modelContainer(sharedModelContainer)
    }
}