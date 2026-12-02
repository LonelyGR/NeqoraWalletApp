import SwiftUI

struct DashboardView: View {
    let portfolio: Portfolio
    let showPortfolio: () -> Void
    let showActivity: () -> Void
    let showSettings: () -> Void
    @AppStorage("walletDisplayName") private var walletName = "Main Wallet"
    @State private var showWallet = false
    @State private var showNotifications = false
    @State private var unavailableAction: String?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                header
                DashboardBalanceCard(portfolio: portfolio)
                actions
                sectionHeading("Your Assets", action: showPortfolio)
                VStack(spacing: 0) {
                    ForEach(portfolio.assets) { asset in
                        DashboardAssetRow(asset: asset, hidden: false)
                        if asset.id != portfolio.assets.last?.id {
                            Divider().overlay(WalletStyle.muted.opacity(0.12))
                        }
                    }
                }
                .padding(.horizontal, 18)
                .background(WalletStyle.surface, in: RoundedRectangle(cornerRadius: 20))
                .overlay {
                    RoundedRectangle(cornerRadius: 20).strokeBorder(WalletStyle.muted.opacity(0.12))
                }

                sectionHeading("Recent Transactions", action: showActivity)
                VStack(spacing: 18) {
                    ForEach(portfolio.transfers.prefix(2)) { TransferRow(transfer: $0) }
                }
                .modifier(WalletPanel())
                Text("Demo · Simulated balances and transactions")
                    .font(.caption).foregroundStyle(WalletStyle.muted)
            }
            .frame(maxWidth: 640)
            .padding(.horizontal, 16)
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity)
        }
        .background(WalletStyle.background)
        .foregroundStyle(WalletStyle.primary)
        .toolbar(.hidden, for: .navigationBar)
        .sheet(isPresented: $showWallet) {
            NavigationStack {
                LocalWalletView()
                    .toolbar {
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Done") { showWallet = false }
                        }
                    }
            }
        }
        .alert("Unavailable in offline demo", isPresented: Binding(
            get: { unavailableAction != nil },
            set: { if !$0 { unavailableAction = nil } }
        )) {
            Button("OK") { unavailableAction = nil }
        } message: {
            Text("\(unavailableAction ?? "This action") will be available after transaction signing and network integration are implemented.")
        }
    }

    private var header: some View {
        ViewThatFits(in: .horizontal) {
            HStack {
                brand
                Spacer(minLength: 10)
                walletButton
                notificationsButton
                profileButton
            }
            VStack(alignment: .leading, spacing: 12) {
                brand
                HStack { walletButton; Spacer(); notificationsButton; profileButton }
            }
        }
    }

    private var brand: some View {
        HStack(spacing: 10) {
            Text("N").font(.system(size: 30, weight: .black, design: .rounded))
                .italic().foregroundStyle(WalletStyle.accent.gradient)
                .accessibilityHidden(true)
            Text("NEQORA").font(.system(size: 12, weight: .semibold)).tracking(3)
        }
    }

    private var walletButton: some View {
        Button { showWallet = true } label: {
            HStack(spacing: 7) {
                Image(systemName: "wallet.bifold")
                Text(walletName)
                    .lineLimit(1)
                    .truncationMode(.middle)
                Image(systemName: "chevron.down").font(.caption2)
            }
            .font(.caption.weight(.medium))
            .padding(.horizontal, 12)
            .frame(minHeight: 44)
            .background(WalletStyle.surface, in: Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Open local wallet")
    }

    private var notificationsButton: some View {
        Button { showNotifications = true } label: {
            Image(systemName: "bell")
                .font(.title3)
                .frame(width: 44, height: 44)
                .background(WalletStyle.surface, in: Circle())
                .overlay(alignment: .topTrailing) {
                    Text("347")
                        .font(.system(size: 10, weight: .bold))
                        .monospacedDigit()
                        .foregroundStyle(.white)
                        .padding(.horizontal, 5)
                        .frame(minHeight: 18)
                        .background(Color(red: 0.73, green: 0.18, blue: 0.28), in: Capsule())
                        .offset(x: 5, y: -3)
                        .accessibilityHidden(true)
                }
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Notifications, 347 unread")
        .alert("Notifications", isPresented: $showNotifications) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("347 unread notifications · Demo preview")
        }
    }

    private var profileButton: some View {
        Button(action: showSettings) {
            Image(systemName: "person.crop.circle")
                .font(.title2)
                .frame(width: 44, height: 44)
                .background(WalletStyle.surface, in: Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Settings")
    }

    private var actions: some View {
        HStack(spacing: 12) {
            action("Send", icon: "paperplane") { unavailableAction = "Send" }
            action("Receive", icon: "arrow.down.to.line") { showWallet = true }
            action("Swap", icon: "arrow.left.arrow.right") { unavailableAction = "Swap" }
        }
    }

    private func action(_ title: String, icon: String, perform: @escaping () -> Void) -> some View {
        Button(action: perform) {
            VStack(spacing: 10) {
                Image(systemName: icon).font(.title2).foregroundStyle(WalletStyle.accent)
                Text(title).font(.subheadline.weight(.medium))
            }
            .frame(maxWidth: .infinity, minHeight: 76)
            .padding(.vertical, 8)
            .background(WalletStyle.surface, in: RoundedRectangle(cornerRadius: 20))
            .overlay {
                RoundedRectangle(cornerRadius: 20).strokeBorder(WalletStyle.muted.opacity(0.12))
            }
        }
        .buttonStyle(.plain)
    }

    private func sectionHeading(_ title: String, action: @escaping () -> Void) -> some View {
        HStack {
            Text(title).font(.title3.weight(.semibold))
            Spacer()
            Button(action: action) {
                HStack(spacing: 6) {
                    Text("See All")
                    Image(systemName: "chevron.right")
                }
                .font(.caption.weight(.medium))
                .frame(minHeight: 44)
            }
        }
    }
}
