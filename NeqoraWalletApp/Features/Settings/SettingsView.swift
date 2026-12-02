import SwiftUI

struct SettingsView: View {
    @Binding var theme: WalletTheme
    let returnToWelcome: () -> Void

    var body: some View {
        Form {
            Section("Appearance") {
                Picker("Theme", selection: $theme) {
                    ForEach(WalletTheme.allCases) { theme in
                        Text(theme.rawValue).tag(theme)
                    }
                }
            }
            Section("Wallet") {
                LabeledContent("Mode", value: "Demo")
                LabeledContent("Display currency", value: "USD")
                NavigationLink("Local wallet & device authentication") { LocalWalletView() }
                LabeledContent("NEQORA Account", value: "Unavailable")
            }
            Section("About") {
                Text("NEQORA / Quiet Technology")
                Button("Show welcome screen", action: returnToWelcome)
            }
        }
        .scrollContentBackground(.hidden)
        .background(WalletStyle.background)
    }
}
