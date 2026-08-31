import SwiftUI

struct CardDetailView: View {
    let card: CardDisplay
    @State private var showAddSheet = false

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
                Button {
                    showAddSheet = true
                } label: {
                    Label("Add", systemImage: "plus.circle.fill")
                }
            }
        }
        .sheet(isPresented: $showAddSheet) {
            AddToWishlistSheet(card: card)
        }
    }
}