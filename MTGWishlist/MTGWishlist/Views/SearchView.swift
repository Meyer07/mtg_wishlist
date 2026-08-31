import SwiftUI

struct SearchView: View {
    @StateObject private var viewModel = SearchViewModel()

    var body: some View {
        NavigationStack {
            Group {
                switch viewModel.state {
                case .idle:
                    ContentUnavailableView(
                        "Search cards",
                        systemImage: "magnifyingglass",
                        description: Text("Find a Magic card to add to your wishlist.")
                    )
                case .searching:
                    ProgressView("Searching…")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                case .empty:
                    ContentUnavailableView(
                        "No cards found",
                        systemImage: "questionmark",
                        description: Text("Try a different name.")
                    )
                case .error(let message):
                    ContentUnavailableView(
                        "Something went wrong",
                        systemImage: "exclamationmark.triangle",
                        description: Text(message)
                    )
                case .loaded:
                    List(viewModel.results) { card in
                        NavigationLink {
                            CardDetailView(card: CardDisplay(scryfall: card))
                        } label: {
                            SearchResultRow(card: card)
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .searchable(text: $viewModel.query, prompt: "Card name")
            .onChange(of: viewModel.query) { _, _ in
                viewModel.search()
            }
            .navigationTitle("Search")
        }
    }
}

private struct SearchResultRow: View {
    let card: ScryfallCard

    var body: some View {
        HStack {
            if let url = card.imageUris?.small {
                AsyncImage(url: url) { phase in
                    if let image = phase.image {
                        image.resizable().scaledToFit()
                    } else {
                        Color.secondary
                    }
                }
                .frame(width: 34, height: 48)
                .clipShape(RoundedRectangle(cornerRadius: 4))
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(card.name).font(.headline)
                Text("\(card.setName) · \(card.set.uppercased())")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            if let price = card.marketPrice {
                Text(price, format: .currency(code: "USD"))
                    .font(.subheadline)
                    .foregroundStyle(.green)
            }
        }
    }
}