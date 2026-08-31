import Foundation

// MARK: - Scryfall DTOs (subset of the full card object)

struct ScryfallSearchResponse: Decodable {
    let data: [ScryfallCard]
}

struct ScryfallCard: Decodable, Hashable, Identifiable {
    let id: String
    let name: String
    let set: String          // set code, e.g. "fdn"
    let setName: String
    let typeLine: String?
    let manaCost: String?
    let oracleText: String?
    let rarity: String?
    let prices: ScryfallPrices?
    let imageUris: ScryfallImageUris?

    /// TCGplayer market price in USD for the chosen finish. Scryfall returns
    /// string values (or null), so we parse defensively.
    var marketPrice: Double? {
        Double(prices?.usd ?? "")
    }

    enum CodingKeys: String, CodingKey {
        case id, name, set, rarity, prices
        case setName = "set_name"
        case typeLine = "type_line"
        case manaCost = "mana_cost"
        case oracleText = "oracle_text"
        case imageUris = "image_uris"
    }
}

struct ScryfallPrices: Decodable, Hashable {
    let usd: String?
    let usdFoil: String?
}

struct ScryfallImageUris: Decodable, Hashable {
    let small: URL?
    let normal: URL?
}