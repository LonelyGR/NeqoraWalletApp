import SwiftUI

struct ActivityView: View {
    let transfers: [Transfer]

    var body: some View {
        WalletPage {
            if transfers.isEmpty {
                ContentUnavailableView("No activity", systemImage: "clock")
            } else {
                VStack(spacing: 16) {
                    ForEach(transfers) { transfer in
                        TransferRow(transfer: transfer)
                    }
                }
                .modifier(WalletPanel())
            }
        }
    }
}

struct TransferRow: View {
    let transfer: Transfer

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: transfer.direction == .received ? "arrow.down.left" : "arrow.up.right")
                .foregroundStyle(WalletStyle.accent)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text(transfer.direction.rawValue)
                Text(transfer.date, format: .dateTime.month().day())
                    .font(.caption).foregroundStyle(WalletStyle.muted)
                Text(transfer.asset.network)
                    .font(.caption).foregroundStyle(WalletStyle.muted)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 4) {
                Text("\(transfer.amount.formatted()) \(transfer.asset.symbol)")
                    .monospacedDigit()
                Text(transfer.status.rawValue)
                    .font(.caption)
                    .foregroundStyle(transfer.status == .confirmed ? WalletStyle.success : WalletStyle.muted)
            }
        }
        .accessibilityElement(children: .combine)
    }
}
