import Foundation

struct DemoPortfolioRepository: PortfolioRepository {
    func load() async throws -> Portfolio {
        let bnb = Asset(id: "bnb-test:bnb", symbol: "BNB", name: "BNB", network: "BNB Testnet",
                        quantity: Decimal(string: "2.45")!, value: 1470, icon: "diamond.fill")
        let eth = Asset(id: "eth-sepolia:eth", symbol: "ETH", name: "Ethereum", network: "Sepolia",
                        quantity: Decimal(string: "0.72")!, value: 2160, icon: "diamond")
        let usd = Asset(id: "bnb-test:usdc", symbol: "USDC", name: "USD Coin", network: "BNB Testnet",
                        quantity: Decimal(string: "94717.62")!, value: Decimal(string: "94717.62")!, icon: "dollarsign.circle")
        let total = bnb.value + eth.value + usd.value
        let openingBalance = total / Decimal(string: "1.025")!
        return Portfolio(assets: [bnb, eth, usd], transfers: [
            Transfer(id: "demo-receive", direction: .received, status: .confirmed,
                     asset: bnb, amount: Decimal(string: "0.25")!, date: Date(timeIntervalSince1970: 1793703600)),
            Transfer(id: "demo-send", direction: .sent, status: .pending,
                     asset: usd, amount: 40, date: Date(timeIntervalSince1970: 1793617200))
        ], history: [openingBalance, 96200, 96050, 97000, 96600, 97700, total])
    }
}
