import Foundation

public struct FeverAPIConfiguration: Sendable {
    public enum ErrorMode: Sendable {
        case alwaysSuccess
        case random(probability: Double)
        case alwaysFail
    }

    public let latency: Duration
    public let errorMode: ErrorMode

    public init(latency: Duration = .milliseconds(400), errorMode: ErrorMode = .alwaysSuccess) {
        self.latency = latency
        self.errorMode = errorMode
    }

    public static var `default`: FeverAPIConfiguration {
        FeverAPIConfiguration()
    }
}

