import SwiftUI
import UIKit

enum WalletStyle {
    static let background = adaptive(light: 0xF5F6F8, dark: 0x0C0D10)
    static let surface = adaptive(light: 0xFFFFFF, dark: 0x17191E)
    static let primary = adaptive(light: 0x17191F, dark: 0xF0F1F4)
    static let accent = adaptive(light: 0x6962D9, dark: 0x8A83FF)
    static let muted = adaptive(light: 0x606472, dark: 0xA1A5B0)
    static let success = adaptive(light: 0x087951, dark: 0x59D6AB)

    private static func adaptive(light: UInt32, dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            let hex = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat(hex >> 16) / 255,
                           green: CGFloat((hex >> 8) & 255) / 255,
                           blue: CGFloat(hex & 255) / 255, alpha: 1)
        })
    }
}

struct WalletPage<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                Label("Demo • Simulated data", systemImage: "flask")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(WalletStyle.accent)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
                    .background(WalletStyle.surface, in: Capsule())
                content
            }
            .frame(maxWidth: 640)
            .padding(20)
            .frame(maxWidth: .infinity)
        }
        .background(WalletStyle.background)
        .foregroundStyle(WalletStyle.primary)
    }
}

struct WalletPanel: ViewModifier {
    func body(content: Content) -> some View {
        content.padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(WalletStyle.surface, in: RoundedRectangle(cornerRadius: 18))
    }
}

struct AssetRow: View {
    let asset: Asset

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: asset.icon)
                .foregroundStyle(WalletStyle.accent)
                .frame(width: 40, height: 40)
                .background(WalletStyle.background, in: Circle())
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 3) {
                Text(asset.name).font(.body.weight(.medium))
                Text(asset.network).font(.caption).foregroundStyle(WalletStyle.muted)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 3) {
                Text(asset.value, format: .currency(code: "USD"))
                Text("\(asset.quantity.formatted()) \(asset.symbol)")
                    .font(.caption).foregroundStyle(WalletStyle.muted)
            }
            .monospacedDigit()
        }
        .padding(.vertical, 8)
        .accessibilityElement(children: .combine)
    }
}
