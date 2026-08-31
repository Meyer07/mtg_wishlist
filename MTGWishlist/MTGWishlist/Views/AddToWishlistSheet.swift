import SwiftUI
import SwiftData

struct AddToWishlistSheet: View {
    let card: CardDisplay
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    @State private var finish = "nonfoil"
    @State private var targetPrice = ""

    private let finishes = ["nonfoil", "foil"]

    var body: some View {
        NavigationStack {
            Form {
                Section("Card") {
                    LabeledContent("Name") { Text(card.name) }
                    LabeledContent("Set") { Text(card.setName) }
                    if let price = card.currentPrice {
                        LabeledContent("Market") {
                            Text(price, format: .currency(code: "USD"))
                        }
                    }
                }

                Section("Options") {
                    Picker("Finish", selection: $finish) {
                        ForEach(finishes, id: \.self) { Text($0.capitalized) }
                    }
                    TextField("Buy-at price (optional)", text: $targetPrice)
                        .keyboardType(.decimalPad)
                }

                Section {
                    Button("Add to Wishlist") {
                        WishlistStore.add(
                            card: card,
                            finish: finish,
                            targetPrice: Double(targetPrice.replacingOccurrences(of: ",", with: ".")),
                            context: context
                        )
                        dismiss()
                    }
                }
            }
            .navigationTitle("Add to Wishlist")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}