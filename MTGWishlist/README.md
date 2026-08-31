# MTG Wishlist — M1 scaffold

Native iOS (SwiftUI + SwiftData) app for tracking Magic: The Gathering cards on a
wishlist with US/TCGplayer pricing. **M1 = core loop**: search Scryfall, view a
card + its market price, and save it to a local wishlist.

## What's here

```
MTGWishlist/
  project.yml                            # XcodeGen spec (generates the .xcodeproj)
  MTGWishlist/
    MTGWishlistApp.swift                 # App entrypoint + SwiftData container
    Models/
      WishlistItem.swift                 # SwiftData: saved card
      PricePoint.swift                   # SwiftData: daily price snapshot (M2)
      CardDisplay.swift                  # UI model unifying Scryfall + stored cards
    Services/
      ScryfallClient.swift               # async URLSession wrapper
      ScryfallModels.swift               # Decodable subset of the Scryfall card object
      WishlistStore.swift                # add/remove/save persistence helpers
    ViewModels/
      SearchViewModel.swift              # debounced async search
    Views/
      RootTabView.swift                  # Wishlist / Search / Settings tabs
      WishlistView.swift                 # saved cards list
      SearchView.swift                   # Scryfall search with results
      CardDetailView.swift               # image, price, "Add" -> sheet
      AddToWishlistSheet.swift           # choose finish + optional buy-at price
      SettingsView.swift                 # minimal placeholder
  MTGWishlistTests/                      # unit tests (empty, wired into scheme)
```

## Prerequisites (macOS)

- macOS with **Xcode 15+** (needed for SwiftData + iOS 17 APIs).
- Optional but recommended: **[XcodeGen](https://github.com/yonaskolb/XcodeGen)** to
  generate the project from `project.yml`. Install once:
  ```bash
  brew install xcodegen
  ```

## Setup & run

1. Generate the Xcode project:
   ```bash
   cd MTGWishlist
   xcodegen generate
   ```
2. Open in Xcode:
   ```bash
   open MTGWishlist.xcodeproj
   ```
3. Pick an iOS **17+** simulator, set your Signing & Capabilities team
   (free personal team works), then **Run**.

### No XcodeGen? Alternative manual setup

1. In Xcode: **File ▸ New ▸ Project ▸ iOS ▸ App**, name `MTGWishlist`,
   Interface **SwiftUI**, and check **SwiftData**.
2. Delete the generated `ContentView.swift` / `MTGWishlistApp.swift`.
3. **Add files to project:** right-click the folder and *Add Files to
   "MTGWishlist"*, then select all the `.swift` files under `MTGWishlist/`
   (this project's folders — not Xcode's new one). Uncheck "Copy items".
4. Target the **iOS 17** deployment version, then Run.

## Notes

- **Networking:** Scryfall is https and free with no API key, so no App
  Transport Security or key configuration is needed.
- **Data:** prices come from TCGplayer via Scryfall (`prices.usd`). M2 adds
  daily price snapshots, MTGJSON history seeding, the price chart, and the
  buy-timing recommendation engine described in the root `PLAN.md`.

## Roadmap

- **M1 (this):** search → detail → add to wishlist (local persistence).
- **M2:** price history + Buy/Watch/Wait signal + chart.
- **M3:** purchased tracking + price-drop notifications.
- **M4:** iCloud sync + (stretch) camera card scan.