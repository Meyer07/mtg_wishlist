import Foundation
import SwiftData

/// One daily price observation for a card. Accumulated by a background task
/// as the app runs (M2). Used later to power the buy-timing signals and chart.
@Model
final class PricePoint {
    var scryfallID: String
    var date: Date
    var usd: Double

    init(scryfallID: String, date: Date, usd: Double) {
        self.scryfallID = scryfallID
        self.date = date
        self.usd = usd
    }
}