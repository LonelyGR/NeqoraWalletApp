import SwiftUI

struct DependencyContainer {
    let loadPortfolio: LoadPortfolio

    static let demo = DependencyContainer(
        loadPortfolio: LoadPortfolio(repository: DemoPortfolioRepository())
    )
}
