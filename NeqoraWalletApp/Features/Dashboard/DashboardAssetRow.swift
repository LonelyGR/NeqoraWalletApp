import SwiftUI

struct DashboardAssetRow: View {
    let asset: Asset
    let hidden: Bool

    private var color: Color {
        switch asset.symbol {
        case "BNB": .orange
        case "ETH": .indigo
        case "USDC", "USDT": .teal
        default: WalletStyle.accent
        }
    }

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: asset.icon)
                .font(.title2)
                .foregroundStyle(.white)
                .frame(width: 46, height: 46)
                .background(color.gradient, in: Circle())
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 6) {
                Text(asset.symbol).font(.body.weight(.semibold))
                Text(asset.network).font(.caption2)
                    .foregroundStyle(WalletStyle.muted)
                    .padding(.horizontal, 7).padding(.vertical, 3)
                    .background(WalletStyle.muted.opacity(0.1), in: Capsule())
            }
            Spacer(minLength: 6)
            VStack(alignment: .trailing, spacing: 6) {
                Text(hidden ? "••••" : asset.quantity.formatted())
                    .font(.body.weight(.medium))
                Text(hidden ? "••••" : asset.value.formatted(.currency(code: "USD")))
                    .font(.subheadline).foregroundStyle(WalletStyle.muted)
            }
            .monospacedDigit()
        }
        .padding(.vertical, 12)
        .accessibilityElement(children: .combine)
    }
}
