import Foundation

/// Thin async networking layer for the Scryfall REST API (free, no API key).
/// M1 scope: card search. M2 will add printing selection and price snapshots.
struct ScryfallClient {
    static let shared = ScryfallClient()

    private let session: URLSession
    private let baseURL = URL(string: "https://api.scryfall.com")!

    private init(session: URLSession = .shared) {
        self.session = session
    }

    enum ScryfallError: LocalizedError {
        case badURL
        case http(Int)

        var errorDescription: String? {
            switch self {
            case .badURL:
                return "Could not build a valid request URL."
            case .http(let code):
                return "Scryfall returned HTTP \(code). Please try again."
            }
        }
    }

    /// Search Scryfall by name fragment. Returns individual printings
    /// (each result is one card + one set), letting the user pick the exact
    /// printing to add.
    func search(_ query: String) async throws -> [ScryfallCard] {
        var components = URLComponents(url: baseURL, resolvingAgainstBaseURL: false)!
        components.path = "/cards/search"
        components.queryItems = [
            URLQueryItem(name: "q", value: query)
        ]
        guard let url = components.url else { throw ScryfallError.badURL }

        let (data, response) = try await session.data(from: url)
        if let http = response as? HTTPURLResponse, http.statusCode != 200 {
            throw ScryfallError.http(http.statusCode)
        }

        let decoded = try JSONDecoder().decode(ScryfallSearchResponse.self, from: data)
        return decoded.data
    }
}