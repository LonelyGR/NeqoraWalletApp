import SwiftUI

struct NeqoraMark: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let points: [CGPoint] = [
            .init(x: 0.08, y: 0.9), .init(x: 0.08, y: 0.1),
            .init(x: 0.25, y: 0.1), .init(x: 0.75, y: 0.69),
            .init(x: 0.75, y: 0.1), .init(x: 0.92, y: 0.1),
            .init(x: 0.92, y: 0.9), .init(x: 0.75, y: 0.9),
            .init(x: 0.25, y: 0.31), .init(x: 0.25, y: 0.9)
        ]
        path.addLines(points.map { CGPoint(x: rect.minX + $0.x * rect.width,
                                          y: rect.minY + $0.y * rect.height) })
        path.closeSubpath()
        return path
    }
}

struct WelcomeArtwork: View {
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Ellipse()
                    .stroke(LinearGradient(colors: [.clear, WalletStyle.accent, .white.opacity(0.8), .clear],
                                           startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1)
                    .frame(width: geometry.size.width * 1.05, height: 110)
                    .rotationEffect(.degrees(-25))
                    .shadow(color: WalletStyle.accent.opacity(0.6), radius: 12)
                NeqoraMark()
                    .fill(LinearGradient(colors: [.white.opacity(0.7), WalletStyle.accent.opacity(0.3),
                                                 WalletStyle.accent, .white.opacity(0.8)],
                                         startPoint: .topLeading, endPoint: .bottomTrailing))
                    .overlay {
                        NeqoraMark().stroke(.white.opacity(0.5), lineWidth: 1)
                    }
                    .frame(width: 180, height: 155)
                    .shadow(color: WalletStyle.accent.opacity(0.3), radius: 22)
                Circle()
                    .fill(RadialGradient(colors: [.white, WalletStyle.accent, .black],
                                         center: .topLeading, startRadius: 0, endRadius: 24))
                    .frame(width: 22, height: 22)
                    .offset(x: geometry.size.width * 0.3, y: -65)
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
        .accessibilityHidden(true)
    }
}
