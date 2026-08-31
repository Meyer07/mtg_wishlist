import Foundation
import SwiftData

/// A card on the user's wishlist.
@Model
final class WishlistItem {
    @Attribute(.unique) var scryfallID: String
    var cardName: String
    var setName: String
    var finish: String // "nonfoil" | "foil"
    var imageURL: URL?
    var currentPrice: Double
    var targetPrice: Double? // optional personal "buy at" threshold
    var addedOn: Date

    init(
        scryfallID: String,
        cardName: String,
        setName: String,
        finish: String,
        imageURL: URL?,
        currentPrice: Double,
        targetPrice: Double?
    ) {
        self.scryfallID = scryfallID
        self.cardName = cardName
        self.setName = setName
        self.finish = finish
        self.imageURL = imageURL
        self.currentPrice = currentPrice
        self.targetPrice = targetPrice
        self.addedOn = Date()
    }
}