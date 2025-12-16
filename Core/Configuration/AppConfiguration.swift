import Foundation

struct AppConfiguration: Sendable {
    enum DebugOptions: Sendable {
        case enableNetworkLogging
        case showLayoutBounds
    }

    let useMockAPI: Bool
    let isMaintenanceModeEnabled: Bool
    let defaultCity: String
    let debugOptions: [DebugOptions]

    static let `default` = AppConfiguration(
        useMockAPI: true,
        isMaintenanceModeEnabled: false,
        defaultCity: "Zaragoza",
        debugOptions: []
    )
}

