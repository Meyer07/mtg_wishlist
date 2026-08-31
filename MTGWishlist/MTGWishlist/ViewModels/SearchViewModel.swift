import SwiftUI

enum SearchState: Equatable {
    case idle
    case searching
    case empty
    case loaded
    case error(String)
}

@MainActor
final class SearchViewModel: ObservableObject {
    @Published var query = ""
    @Published var results: [ScryfallCard] = []
    @Published var state: SearchState = .idle

    private var task: Task<Void, Never>?

    func search() {
        task?.cancel()
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else {
            results = []
            state = .idle
            return
        }

        state = .searching
        let client = ScryfallClient.shared
        task = Task {
            do {
                // Debounce typing: cancel & wait 300ms before hitting the API.
                try await Task.sleep(nanoseconds: 300_000_000)
                let cards = try await client.search(q)
                guard !Task.isCancelled else { return }
                results = cards
                state = cards.isEmpty ? .empty : .loaded
            } catch is CancellationError {
                // Previous debounce cancelled — nothing to do.
            } catch {
                guard !Task.isCancelled else { return }
                state = .error(error.localizedDescription)
            }
        }
    }
}