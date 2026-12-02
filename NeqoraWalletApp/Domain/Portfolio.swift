import Foundation

struct Asset: Identifiable, Sendable {
    let id: String
    let symbol: String
    let name: String
    let network: String
    let quantity: Decimal
    let value: Decimal
    let icon: String
}

struct Transfer: Identifiable, Sendable {
    enum Direction: String, Sendable { case sent = "Sent", received = "Received" }
    enum Status: String, Sendable { case pending = "Pending", confirmed = "Confirmed", failed = "Failed" }
    let id: String
    let direction: Direction
    let status: Status
    let asset: Asset
    let amount: Decimal
    let date: Date
}

struct Portfolio: Sendable {
    let assets: [Asset]
    let transfers: [Transfer]
    let history: [Decimal]
    var total: Decimal { assets.reduce(0) { $0 + $1.value } }
}

protocol PortfolioRepository: Sendable {
    func load() async throws -> Portfolio
}

struct LoadPortfolio: Sendable {
    let repository: any PortfolioRepository

    func callAsFunction() async throws -> Portfolio {
        try await repository.load()
    }
}
