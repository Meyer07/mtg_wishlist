import XCTest
import SwiftData
@testable import MTGWishlist

final class MTGWishlistTests: XCTestCase {

    private var context: ModelContext!

    override func setUpWithError() throws {
        let schema = Schema([WishlistItem.self, PricePoint.self])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        // Use a detached context instead of `container.mainContext` (which is
        // MainActor-isolated and can deadlock inside an XCTest run loop).
        let container = try ModelContainer(for: schema, configurations: [config])
        context = ModelContext(container)
    }

    override func tearDownWithError() throws {
        context = nil
    }

    // MARK: - Helpers

    private func makeCard(id: String = "card-1", name: String = "Lightning Bolt") -> CardDisplay {
        let card = ScryfallCard(
            id: id,
            name: name,
            set: "lea",
            setName: "Limited Edition Alpha",
            typeLine: "Instant",
            manaCost: "{R}",
            oracleText: "Lightning Bolt deals 3 damage to any target.",
            rarity: "common",
            prices: .init(usd: "2.99", usdFoil: nil),
            imageUris: nil
        )
        return CardDisplay(scryfall: card)
    }

    private func count() -> Int {
        (try? context.fetchCount(FetchDescriptor<WishlistItem>())) ?? -1
    }

    private func findBy(id: String) -> WishlistItem? {
        let descriptor = FetchDescriptor<WishlistItem>(predicate: #Predicate { $0.scryfallID == id })
        return (try? context.fetch(descriptor))?.first
    }

    // MARK: - Tests

    func testAddInsertsAndPersists() {
        WishlistStore.add(card: makeCard(), finish: "nonfoil", targetPrice: nil, context: context)
        XCTAssertEqual(count(), 1)
        XCTAssertEqual(findBy(id: "card-1")?.cardName, "Lightning Bolt")
    }

    func testAddIsIdempotentByScryfallID() {
        let first = WishlistStore.add(card: makeCard(), finish: "nonfoil", targetPrice: 1.5, context: context)
        let second = WishlistStore.add(card: makeCard(), finish: "foil", targetPrice: 2.0, context: context)
        // Same underlying object, no duplicate row.
        XCTAssertEqual(first.scryfallID, second.scryfallID)
        XCTAssertEqual(count(), 1)
        // The existing row was updated in place.
        let stored = findBy(id: "card-1")
        XCTAssertEqual(stored?.finish, "foil")
        XCTAssertEqual(stored?.targetPrice, 2.0)
    }

    func testRemoveDeletes() {
        WishlistStore.add(card: makeCard(), finish: "nonfoil", targetPrice: nil, context: context)
        let item = try! XCTUnwrap(findBy(id: "card-1"))
        WishlistStore.remove(item, context: context)
        XCTAssertEqual(count(), 0)
    }

    func testDeleteCardById() {
        WishlistStore.add(card: makeCard(), finish: "nonfoil", targetPrice: nil, context: context)
        WishlistStore.deleteCard(scryfallID: "card-1", context: context)
        XCTAssertEqual(count(), 0)
        // Deleting an unknown ID is a safe no-op.
        WishlistStore.deleteCard(scryfallID: "does-not-exist", context: context)
        XCTAssertEqual(count(), 0)
    }

    func testSnapshotThenRestore() {
        let addedOn = Date().addingTimeInterval(-3600)
        let item = WishlistStore.add(card: makeCard(), finish: "foil", targetPrice: 1.25, context: context)
        item.addedOn = addedOn
        let snapshot = WishlistItemSnapshot(item)

        WishlistStore.remove(item, context: context)
        XCTAssertEqual(count(), 0)

        let restored = WishlistStore.restore(snapshot, context: context)
        XCTAssertEqual(count(), 1)
        XCTAssertEqual(restored?.cardName, "Lightning Bolt")
        XCTAssertEqual(restored?.targetPrice, 1.25)
        XCTAssertEqual(restored?.addedOn, addedOn)
        // Restoring twice doesn't duplicate.
        WishlistStore.restore(snapshot, context: context)
        XCTAssertEqual(count(), 1)
    }
}