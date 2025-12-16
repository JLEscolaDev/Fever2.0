import Foundation

enum AppRoute: Hashable {
    case home
    case search
    case activityDetail(id: String)
    case filters
    case profile
    case settings
    case checkout(activityId: String)
}

