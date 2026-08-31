import Foundation

/// A UI-ready, source-agnostic representation of a card.
/// Built either from a live `ScryfallCard` (search result) or from
/// a locally-stored `WishlistItem` (wishlist row).
struct CardDisplay: Identifiable, Hashable {
    let id: String
    let name: String
    let setName: String
    let typeLine: String?
    let manaCost: String?
    let oracleText: String?
    let rarity: String?
    let finish: String
    let currentPrice: Double?
    let imageURL: URL?

    init(scryfall card: ScryfallCard) {
        self.id = card.id
        self.name = card.name
        self.setName = card.setName
        self.typeLine = card.typeLine
        self.manaCost = card.manaCost
        self.oracleText = card.oracleText
        self.rarity = card.rarity
        self.finish = "nonfoil"
        self.currentPrice = card.marketPrice
        self.imageURL = card.imageUris?.small
    }

    init(wishlistItem item: WishlistItem) {
        self.id = item.scryfallID
        self.name = item.cardName
        self.setName = item.setName
        self.typeLine = nil
        self.manaCost = nil
        self.oracleText = nil
        self.rarity = nil
        self.finish = item.finish
        self.currentPrice = item.currentPrice
        self.imageURL = item.imageURL
    }
}