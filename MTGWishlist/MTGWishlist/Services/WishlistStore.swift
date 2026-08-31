import Foundation
import SwiftData

/// Data persistence helpers for the wishlist. Kept as a small stateless store
/// so view models and views stay thin and the logic is testable.
enum WishlistStore {

    /// Adds a card to the wishlist. Idempotent: if the card (by Scryfall ID) is
    /// already present it is updated in place instead of duplicated. This also
    /// avoids tripping the `@Attribute(.unique)` constraint on `scryfallID`.
    @discardableResult
    static func add(
        card: CardDisplay,
        finish: String,
        targetPrice: Double?,
        price: Double? = nil,
        context: ModelContext
    ) -> WishlistItem {
        let newPrice = price ?? card.currentPrice ?? 0

        if let existing = find(scryfallID: card.id, context: context) {
            existing.cardName = card.name
            existing.setName = card.setName
            existing.finish = finish
            existing.imageURL = card.imageURL
            existing.currentPrice = newPrice
            existing.targetPrice = targetPrice
            save(context)
            return existing
        }

        let item = WishlistItem(
            scryfallID: card.id,
            cardName: card.name,
            setName: card.setName,
            finish: finish,
            imageURL: card.imageURL,
            currentPrice: newPrice,
            targetPrice: targetPrice
        )
        context.insert(item)
        save(context)
        return item
    }

    /// Removes an already-fetched item by reference (used by swipe-to-delete).
    static func remove(_ item: WishlistItem, context: ModelContext) {
        context.delete(item)
        save(context)
    }

    /// Removes a card by Scryfall ID. Used by card-detail remove where we only
    /// hold an ID. No-op if the card isn't currently saved.
    static func deleteCard(scryfallID: String, context: ModelContext) {
        if let item = find(scryfallID: scryfallID, context: context) {
            context.delete(item)
            save(context)
        }
    }

    /// Restores a card from a value-type snapshot (undo). No-op/returns the
    /// existing item if the card is somehow already present.
    @discardableResult
    static func restore(_ snapshot: WishlistItemSnapshot, context: ModelContext) -> WishlistItem? {
        if let existing = find(scryfallID: snapshot.scryfallID, context: context) {
            return existing
        }
        let item = WishlistItem(
            scryfallID: snapshot.scryfallID,
            cardName: snapshot.cardName,
            setName: snapshot.setName,
            finish: snapshot.finish,
            imageURL: snapshot.imageURL,
            currentPrice: snapshot.currentPrice,
            targetPrice: snapshot.targetPrice
        )
        item.addedOn = snapshot.addedOn
        context.insert(item)
        save(context)
        return item
    }

    private static func find(scryfallID: String, context: ModelContext) -> WishlistItem? {
        let descriptor = FetchDescriptor<WishlistItem>(
            predicate: #Predicate { $0.scryfallID == scryfallID }
        )
        return (try? context.fetch(descriptor))?.first
    }

    static func save(_ context: ModelContext) {
        do {
            try context.save()
        } catch {
            assertionFailure("Failed to save context: \(error)")
        }
    }
}

/// Plain value copy of a `WishlistItem`, captured *before* deletion so it can be
/// restored later. `WishlistItem` itself won't survive `context.delete()` safely
/// for this purpose, so we copy the fields we need into a lightweight struct.
struct WishlistItemSnapshot {
    let scryfallID: String
    let cardName: String
    let setName: String
    let finish: String
    let imageURL: URL?
    let currentPrice: Double
    let targetPrice: Double?
    let addedOn: Date

    init(_ item: WishlistItem) {
        self.scryfallID = item.scryfallID
        self.cardName = item.cardName
        self.setName = item.setName
        self.finish = item.finish
        self.imageURL = item.imageURL
        self.currentPrice = item.currentPrice
        self.targetPrice = item.targetPrice
        self.addedOn = item.addedOn
    }
}