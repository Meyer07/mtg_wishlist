import SwiftUI
import SwiftData

struct CardDetailView: View {
    let card: CardDisplay
    /// Pass `true` when this card is already on the wishlist (e.g. opened from
    /// the Wishlist tab) so the toolbar shows "Remove" instead of "Add".
    var isOnWishlist: Bool = false

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    @State private var showAddSheet = false
    @State private var showRemoveConfirm = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                if let url = card.imageURL {
                    AsyncImage(url: url) { phase in
                        switch phase {
                        case .success(let image):
                            image.resizable().scaledToFit()
                        case .failure:
                            Color.secondary.frame(height: 240)
                        default:
                            ProgressView().frame(height: 240)
                        }
                    }
                    .frame(maxWidth: .infinity)
                }

                Text(card.name)
                    .font(.largeTitle.bold())

                if let mana = card.manaCost {
                    Text("Mana: \(mana)").font(.title3)
                }
                if let type = card.typeLine {
                    Text(type)
                        .font(.headline)
                        .foregroundStyle(.secondary)
                }
                if let rarity = card.rarity {
                    Text(rarity.capitalized)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                if let price = card.currentPrice {
                    Text("TCGplayer Market: \(price, format: .currency(code: "USD"))")
                        .font(.title2.bold())
                        .foregroundStyle(.green)
                } else {
                    Text("Price not available")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                if let flavor = card.oracleText {
                    Divider()
                    Text(flavor)
                        .italic()
                        .foregroundStyle(.secondary)
                }
            }
            .padding()
        }
        .navigationTitle(card.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                if isOnWishlist {
                    Button(role: .destructive) {
                        showRemoveConfirm = true
                    } label: {
                        Label("Remove", systemImage: "trash")
                            .foregroundStyle(.red)
                    }
                } else {
                    Button {
                        showAddSheet = true
                    } label: {
                        Label("Add", systemImage: "plus.circle.fill")
                    }
                }
            }
        }
        .sheet(isPresented: $showAddSheet) {
            AddToWishlistSheet(card: card)
        }
        .confirmationDialog(
            "Remove \"\(card.name)\"?",
            isPresented: $showRemoveConfirm,
            titleVisibility: .visible
        ) {
            Button("Remove from Wishlist", role: .destructive) {
                removeFromWishlist()
            }
            Button("Cancel", role: .cancel) {}
        }
    }

    private func removeFromWishlist() {
        WishlistStore.deleteCard(scryfallID: card.id, context: context)
        dismiss()
    }
}