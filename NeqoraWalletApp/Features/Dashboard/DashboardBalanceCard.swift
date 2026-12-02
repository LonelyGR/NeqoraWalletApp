import Charts
import SwiftUI

struct DashboardBalanceCard: View {
    let portfolio: Portfolio
    @ScaledMetric(relativeTo: .largeTitle) private var balanceSize = 40.0
    private let chartColor = Color(red: 0.69, green: 0.55, blue: 1)

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(portfolio.total.formatted(.currency(code: "USD")))
                .font(.system(size: balanceSize, weight: .medium))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .accessibilityLabel("Balance \(portfolio.total.formatted(.currency(code: "USD")))")

            if let initial = portfolio.history.first, initial > 0 {
                let delta = portfolio.total - initial
                Label("\(delta >= 0 ? "+" : "")\(((delta / initial) * 100).formatted(.number.precision(.fractionLength(1))))%  (\(delta.formatted(.currency(code: "USD"))))",
                      systemImage: delta >= 0 ? "arrow.up" : "arrow.down")
                    .font(.subheadline.weight(.medium).monospacedDigit())
                    .foregroundStyle(delta >= 0 ? Color(red: 0.35, green: 0.84, blue: 0.67) : Color(red: 1, green: 0.45, blue: 0.51))
            }

            Chart(Array(portfolio.history.enumerated()), id: \.offset) { point in
                AreaMark(x: .value("Demo day", point.offset + 1),
                         yStart: .value("Baseline", portfolio.history.min().map { NSDecimalNumber(decimal: $0).doubleValue } ?? 0),
                         yEnd: .value("USD", NSDecimalNumber(decimal: point.element).doubleValue))
                    .foregroundStyle(LinearGradient(colors: [chartColor.opacity(0.3), .clear],
                                                    startPoint: .top, endPoint: .bottom))
                LineMark(x: .value("Demo day", point.offset + 1),
                         y: .value("USD", NSDecimalNumber(decimal: point.element).doubleValue))
                    .foregroundStyle(chartColor)
                    .lineStyle(StrokeStyle(lineWidth: 2))
            }
            .chartXAxis(.hidden)
            .chartYAxis(.hidden)
            .chartYScale(domain: .automatic(includesZero: false))
            .frame(height: 88)
            .accessibilityLabel("Simulated portfolio, seven demo days")

            HStack {
                ForEach(["1D", "1W", "1M", "3M", "1Y", "ALL"], id: \.self) { period in
                    Text(period)
                        .font(.caption.weight(period == "1W" ? .semibold : .regular))
                        .frame(maxWidth: .infinity, minHeight: 32)
                        .foregroundStyle(period == "1W" ? Color.white : Color.white.opacity(0.6))
                        .background {
                            if period == "1W" {
                                Capsule().fill(Color(red: 0.48, green: 0.30, blue: 0.89).gradient)
                            }
                        }
                        .accessibilityLabel(period == "1W" ? "One week demo" : "\(period), unavailable")
                }
            }
            Text("Demo balance · 1W sample")
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.6))
        }
        .foregroundStyle(.white)
        .padding(24)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background { CosmicBalanceBackground() }
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .overlay {
            RoundedRectangle(cornerRadius: 24)
                .strokeBorder(LinearGradient(colors: [.white.opacity(0.15), chartColor.opacity(0.08), .white.opacity(0.04)], startPoint: .topTrailing, endPoint: .bottomLeading))
        }
    }
}

private struct CosmicBalanceBackground: View {
    var body: some View {
        GeometryReader { geometry in
            let size = geometry.size
            ZStack {
                LinearGradient(colors: [Color(red: 0.035, green: 0.04, blue: 0.095),
                                        Color(red: 0.075, green: 0.055, blue: 0.16),
                                        Color(red: 0.025, green: 0.035, blue: 0.08)],
                               startPoint: .topLeading, endPoint: .bottomTrailing)
                RadialGradient(colors: [Color(red: 0.46, green: 0.22, blue: 0.84).opacity(0.65), .clear],
                               center: UnitPoint(x: 1, y: 0.12), startRadius: 0, endRadius: size.width * 0.86)
                Ellipse()
                    .fill(Color(red: 0.29, green: 0.24, blue: 0.81).opacity(0.35))
                    .frame(width: size.width * 0.9, height: size.height * 0.28)
                    .blur(radius: 28)
                    .rotationEffect(.degrees(-26))
                    .position(x: size.width * 0.84, y: size.height * 0.7)
                Canvas { context, canvasSize in
                    // Fixed positions avoid visual jumps when SwiftUI redraws the balance.
                    for index in 0..<64 {
                        let x = CGFloat((index * 73 + 19) % 997) / 997 * canvasSize.width
                        let y = CGFloat((index * 137 + 47) % 991) / 991 * canvasSize.height
                        let radius: CGFloat = index.isMultiple(of: 13) ? 1.2 : 0.55
                        let opacity = 0.2 + Double(index % 5) * 0.09
                        context.fill(Path(ellipseIn: CGRect(x: x, y: y, width: radius * 2, height: radius * 2)),
                                     with: .color(Color.white.opacity(opacity)))
                    }
                    var orbit = Path()
                    orbit.move(to: CGPoint(x: canvasSize.width * 0.43, y: canvasSize.height * 1.16))
                    orbit.addCurve(to: CGPoint(x: canvasSize.width * 1.15, y: canvasSize.height * 0.18),
                                   control1: CGPoint(x: canvasSize.width * 0.42, y: canvasSize.height * 0.48),
                                   control2: CGPoint(x: canvasSize.width * 0.83, y: canvasSize.height * 0.03))
                    context.drawLayer { glow in
                        glow.addFilter(.blur(radius: 10))
                        glow.stroke(orbit, with: .color(Color.purple.opacity(0.75)), lineWidth: 10)
                    }
                    context.stroke(orbit, with: .linearGradient(Gradient(colors: [.purple.opacity(0.05), Color(red: 0.77, green: 0.65, blue: 1), .white.opacity(0.7)]),
                                                              startPoint: CGPoint(x: canvasSize.width * 0.4, y: canvasSize.height),
                                                              endPoint: CGPoint(x: canvasSize.width, y: 0)), lineWidth: 1)
                }
                LinearGradient(colors: [Color.black.opacity(0.25), .clear], startPoint: .leading, endPoint: .trailing)
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
