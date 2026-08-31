import SwiftUI
import SwiftData

struct WishlistView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \WishlistItem.addedOn, order: .reverse) private var items: [WishlistItem]

    @State private var pendingDelete: WishlistItem?
    @State private var showDeleteConfirm = false

    // Most recently removed item, kept briefly so the user can undo.
    @State private var lastDeleted: WishlistItemSnapshot?
    @State private var undoTask: Task<Void, Never>?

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
                                CardDetailView(card: CardDisplay(wishlistItem: item), isOnWishlist: true)
                            } label: {
                                WishlistRow(item: item)
                            }
                            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                Button("Remove", role: .destructive) {
                                    requestDelete(item)
                                }
                            }
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Wishlist")
            .animation(.snappy, value: items.count)
        }
        .overlay(alignment: .top) {
            if let snapshot = lastDeleted {
                UndoBanner(cardName: snapshot.cardName) {
                    undoRemoval()
                }
                .transition(.move(edge: .top).combined(with: .opacity))
                .padding(.horizontal, 12)
            }
        }
        .confirmationDialog(
            "Remove \"\(pendingDelete?.cardName ?? "")\"?",
            isPresented: $showDeleteConfirm,
            titleVisibility: .visible
        ) {
            Button("Remove from Wishlist", role: .destructive) {
                performDelete()
            }
            Button("Cancel", role: .cancel) {
                pendingDelete = nil
            }
        }
    }

    // MARK: - Removal helpers

    private func requestDelete(_ item: WishlistItem) {
        pendingDelete = item
        showDeleteConfirm = true
    }

    private func performDelete() {
        guard let item = pendingDelete else { return }
        let snapshot = WishlistItemSnapshot(item)
        WishlistStore.remove(item, context: context)
        pendingDelete = nil
        showUndo(for: snapshot)
    }

    private func showUndo(for snapshot: WishlistItemSnapshot) {
        lastDeleted = snapshot
        undoTask?.cancel()
        undoTask = Task {
            try? await Task.sleep(for: .seconds(5))
            guard !Task.isCancelled else { return }
            lastDeleted = nil
        }
    }

    private func undoRemoval() {
        undoTask?.cancel()
        guard let snapshot = lastDeleted else { return }
        WishlistStore.restore(snapshot, context: context)
        lastDeleted = nil
    }
}

private struct UndoBanner: View {
    let cardName: String
    let onUndo: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            Text("Removed \"\(cardName)\"")
                .font(.subheadline)
                .lineLimit(1)
            Spacer()
            Button("Undo", action: onUndo)
                .font(.subheadline.bold())
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 12))
        .shadow(radius: 4, y: 2)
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