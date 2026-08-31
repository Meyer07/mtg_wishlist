import SwiftUI

struct SettingsView: View {
    var body: some View {
        NavigationStack {
            Form {
                Section("Data") {
                    LabeledContent("Pricing source", value: "TCGplayer via Scryfall")
                    LabeledContent("Region", value: "US")
                }
                Section("About") {
                    LabeledContent("Version", value: "0.1.0 (M1)")
                }
            }
            .navigationTitle("Settings")
        }
    }
}