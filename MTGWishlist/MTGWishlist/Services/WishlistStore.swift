import Foundation
import SwiftData

/// Data persistence helpers for the wishlist. Kept as a small stateless store
/// so view models and views stay thin and the logic is testable.
enum WishlistStore {

    @discardableResult
    static func add(
        card: CardDisplay,
        finish: String,
        targetPrice: Double?,
        price: Double? = nil,
        context: ModelContext
    ) -> WishlistItem {
        let item = WishlistItem(
            scryfallID: card.id,
            cardName: card.name,
            setName: card.setName,
            finish: finish,
            imageURL: card.imageURL,
            currentPrice: price ?? card.currentPrice ?? 0,
            targetPrice: targetPrice
        )
        context.insert(item)
        save(context)
        return item
    }

    static func remove(_ item: WishlistItem, context: ModelContext) {
        context.delete(item)
        save(context)
    }

    static func save(_ context: ModelContext) {
        do {
            try context.save()
        } catch {
            assertionFailure("Failed to save context: \(error)")
        }
    }
}