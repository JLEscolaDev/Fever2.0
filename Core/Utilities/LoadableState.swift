import Foundation

enum LoadableState<Value> {
    case idle
    case loading
    case loaded(Value)
    case empty
    case error(Error)
}

extension LoadableState {
    var value: Value? {
        if case let .loaded(value) = self {
            return value
        }
        return nil
    }

    var error: Error? {
        if case let .error(error) = self {
            return error
        }
        return nil
    }

    var isLoading: Bool {
        if case .loading = self {
            return true
        }
        return false
    }
}

