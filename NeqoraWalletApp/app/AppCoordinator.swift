import SwiftUI

struct AppCoordinator: View {
    @AppStorage("hasOpenedWalletDemo") private var hasOpenedDemo = false
    @AppStorage("walletTheme") private var theme = WalletTheme.system
    @State private var selectedTab = 0
    @State private var model: PortfolioViewModel

    init(dependencies: DependencyContainer) {
        _model = State(initialValue: PortfolioViewModel(loadPortfolio: dependencies.loadPortfolio))
    }

    var body: some View {
        Group {
            if hasOpenedDemo {
                tabs.task { await model.load() }
            } else {
                NavigationStack {
                    WelcomeView { hasOpenedDemo = true }
                }
            }
        }
        .preferredColorScheme(theme.colorScheme)
        .tint(WalletStyle.accent)
    }

    private var tabs: some View {
        TabView(selection: $selectedTab) {
            portfolioTab("Wallet") { DashboardView(portfolio: $0, showPortfolio: { selectedTab = 1 }, showActivity: { selectedTab = 2 }, showSettings: { selectedTab = 3 }) }
                .tabItem { Label("Home", systemImage: "house.fill") }.tag(0)
            portfolioTab("Portfolio") { PortfolioView(portfolio: $0) }
                .tabItem { Label("Portfolio", systemImage: "chart.pie") }.tag(1)
            portfolioTab("Activity") { ActivityView(transfers: $0.transfers) }
                .tabItem { Label("Activity", systemImage: "clock.arrow.circlepath") }.tag(2)
            NavigationStack {
                SettingsView(theme: $theme) { hasOpenedDemo = false }
                    .navigationTitle("Settings")
            }
            .tabItem { Label("Settings", systemImage: "gearshape") }.tag(3)
        }
    }

    private func portfolioTab<Screen: View>(_ title: String,
                                            @ViewBuilder screen: @escaping (Portfolio) -> Screen) -> some View {
        NavigationStack {
            Group {
                switch model.state {
                case .loading:
                    ProgressView("Loading demo")
                case .loaded(let portfolio):
                    screen(portfolio)
                case .failed:
                    ContentUnavailableView {
                        Label("Could not load portfolio", systemImage: "exclamationmark.circle")
                    } actions: {
                        Button("Try again") { Task { await model.load() } }
                    }
                }
            }
            .navigationTitle(title)
        }
    }
}

