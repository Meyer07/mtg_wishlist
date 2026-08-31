import SwiftUI
import SwiftData

struct WishlistView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \WishlistItem.addedOn, order: .reverse) private var items: [WishlistItem]

    var body: some View {
        NavigationStack {
            Group {
                if items.isEmpty {
                    ContentUnavailableView(
                        "Your wishlist is empty",
                        systemImage: "star",
                        description: Text("Search for a card and tap Add to save it here.")
                    )
                } else {
                    List {
                        ForEach(items) { item in
                            NavigationLink {
                                CardDetailView(card: CardDisplay(wishlistItem: item))
                            } label: {
                                WishlistRow(item: item)
                            }
                        }
                        .onDelete { indexSet in
                            for index in indexSet {
                                WishlistStore.remove(items[index], context: context)
                            }
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Wishlist")
        }
    }
}

private struct WishlistRow: View {
    let item: WishlistItem

    var body: some View {
        HStack {
            if let url = item.imageURL {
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
                Text(item.cardName).font(.headline)
                Text(item.setName).font(.subheadline).foregroundStyle(.secondary)
            }
            Spacer()
            Text(item.currentPrice, format: .currency(code: "USD"))
                .font(.subheadline)
                .foregroundStyle(.green)
        }
    }
}