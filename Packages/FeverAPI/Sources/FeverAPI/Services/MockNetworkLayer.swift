import Foundation

enum MockNetworkError: Error {
    case simulatedFailure
}

struct MockNetworkLayer {
    let configuration: FeverAPIConfiguration

    init(configuration: FeverAPIConfiguration) {
        self.configuration = configuration
    }

    func perform<T>(_ block: () async throws -> T) async throws -> T {
        try await Task.sleep(for: configuration.latency)
        switch configuration.errorMode {
        case .alwaysSuccess:
            return try await block()
        case let .random(probability):
            if Double.random(in: 0...1) < probability {
                throw MockNetworkError.simulatedFailure
            }
            return try await block()
        case .alwaysFail:
            throw MockNetworkError.simulatedFailure
        }
    }
}

