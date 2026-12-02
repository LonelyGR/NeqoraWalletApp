import Charts
import SwiftUI

struct PortfolioView: View {
    let portfolio: Portfolio

    var body: some View {
        WalletPage {
            VStack(alignment: .leading, spacing: 16) {
                Text("Portfolio value").font(.headline)
                Text(portfolio.total, format: .currency(code: "USD"))
                    .font(.largeTitle.weight(.semibold).monospacedDigit())
                Chart(Array(portfolio.history.enumerated()), id: \.offset) { point in
                    LineMark(x: .value("Day", point.offset + 1),
                             y: .value("USD", NSDecimalNumber(decimal: point.element).doubleValue))
                        .foregroundStyle(WalletStyle.accent)
                }
                .chartYScale(domain: .automatic(includesZero: false))
                .chartXAxisLabel("Demo days")
                .frame(height: 175)
                .accessibilityLabel("Simulated portfolio value over seven days")
            }
            .modifier(WalletPanel())

            VStack(alignment: .leading, spacing: 8) {
                Text("Allocation").font(.title3.weight(.semibold))
                ForEach(portfolio.assets) { AssetRow(asset: $0) }
            }
            .modifier(WalletPanel())
        }
    }
}
