import SwiftUI

@MainActor
@Observable
final class PortfolioViewModel {
    enum State {
        case loading, loaded(Portfolio), failed
    }

    private(set) var state: State = .loading
    private let loadPortfolio: LoadPortfolio

    init(loadPortfolio: LoadPortfolio) {
        self.loadPortfolio = loadPortfolio
    }

    func load() async {
        state = .loading
        do {
            state = .loaded(try await loadPortfolio())
        } catch {
            state = .failed
        }
    }
}
