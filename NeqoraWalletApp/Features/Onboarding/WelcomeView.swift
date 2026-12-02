import SwiftUI

struct WelcomeView: View {
    let openDemo: () -> Void
    @State private var showsSecurity = false
    @State private var destination: LocalWalletView.EntryIntent?
    @ScaledMetric(relativeTo: .largeTitle) private var titleSize = 34.0

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                HStack {
                    Spacer()
                    Button("Skip", action: openDemo)
                        .font(.subheadline.weight(.medium))
                        .padding(.horizontal, 18)
                        .frame(minHeight: 44)
                        .background(WalletStyle.surface, in: Capsule())
                        .accessibilityLabel("Skip to simulated wallet demo")
                }
                HStack(spacing: 16) {
                    NeqoraMark().fill(WalletStyle.accent.gradient).frame(width: 34, height: 28)
                        .accessibilityHidden(true)
                    Text("NEQORA").font(.headline.weight(.medium)).tracking(5)
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 6)

                WelcomeArtwork().frame(height: 220)

                VStack(alignment: .leading, spacing: 10) {
                    (
                        Text("Welcome to\nNEQORA ").foregroundStyle(WalletStyle.primary)
                        + Text("Wallet").foregroundStyle(WalletStyle.accent)
                    )
                    .font(.system(size: titleSize, weight: .semibold))
                    .fixedSize(horizontal: false, vertical: true)
                    Text("Your assets. Your control.")
                        .font(.title3)
                        .foregroundStyle(WalletStyle.muted)
                }

                features

                VStack(spacing: 14) {
                    Button {
                        destination = .create
                    } label: {
                        HStack {
                            Spacer()
                            Text("Create New Wallet")
                            Image(systemName: "chevron.right")
                            Spacer()
                        }
                        .font(.body.weight(.medium))
                        .foregroundStyle(.white)
                        .padding(.vertical, 17)
                        .background(WalletStyle.accent.gradient, in: Capsule())
                    }
                    .buttonStyle(.plain)

                    Button {
                        destination = .importWallet
                    } label: {
                        Label("Import Wallet", systemImage: "square.and.arrow.down")
                            .font(.body.weight(.medium))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 17)
                            .overlay(Capsule().stroke(WalletStyle.muted, lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                }
                .padding(.top, 8)

                HStack {
                    Rectangle().frame(height: 1)
                    Text("or").font(.caption).padding(.horizontal, 6)
                    Rectangle().frame(height: 1)
                }
                .foregroundStyle(WalletStyle.muted.opacity(0.4))

                Button("Learn more about NEQORA Wallet") { showsSecurity = true }
                    .font(.subheadline)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .foregroundStyle(WalletStyle.accent)

                Text("Offline test build · Use throwaway wallets only")
                    .font(.caption2)
                    .foregroundStyle(WalletStyle.muted)
                    .frame(maxWidth: .infinity)
            }
            .padding(.horizontal, 22)
            .padding(.bottom, 24)
            .frame(maxWidth: 560)
            .frame(maxWidth: .infinity)
        }
        .background {
            ZStack(alignment: .topLeading) {
                WalletStyle.background
                Circle()
                    .stroke(WalletStyle.accent.opacity(0.35), lineWidth: 1)
                    .background(Circle().fill(WalletStyle.accent.opacity(0.08)))
                    .frame(width: 650, height: 650)
                    .offset(x: -330, y: -440)
            }
            .ignoresSafeArea()
        }
        .foregroundStyle(WalletStyle.primary)
        .toolbar(.hidden, for: .navigationBar)
        .navigationDestination(item: $destination) { intent in
            LocalWalletView(initialIntent: intent)
        }
        .sheet(isPresented: $showsSecurity) {
            NavigationStack {
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        Text("Your keys stay on your device. Unlock local wallet access with Face ID, Touch ID or your device passcode.")
                        Text("This offline build supports one EVM wallet. Multi-chain support is planned. Balances and activity in Explore Demo are simulated.")
                        Text("There is no backup export or recovery flow. Use throwaway test phrases and do not send funds to this build.")
                    }
                    .padding(24)
                }
                .navigationTitle("About NEQORA Wallet")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done") { showsSecurity = false }
                    }
                }
            }
        }
    }

    private var features: some View {
        HStack(alignment: .top, spacing: 8) {
            feature("Non-custodial", subtitle: "You own it", icon: "checkmark.shield")
            Divider()
            feature("Multi-chain", subtitle: "Planned", icon: "point.3.connected.trianglepath.dotted")
            Divider()
            feature("On-device", subtitle: "Local & private", icon: "bolt")
        }
        .padding(.vertical, 20)
        .padding(.horizontal, 12)
        .background(WalletStyle.surface, in: RoundedRectangle(cornerRadius: 20))
        .overlay {
            RoundedRectangle(cornerRadius: 20).strokeBorder(WalletStyle.muted.opacity(0.15))
        }
    }

    private func feature(_ title: String, subtitle: String, icon: String) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon).font(.title2).foregroundStyle(WalletStyle.accent)
                .accessibilityHidden(true)
            Text(title).font(.caption.weight(.medium))
            Text(subtitle).font(.caption2).foregroundStyle(WalletStyle.muted)
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
    }
}
