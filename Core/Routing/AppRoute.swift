import Foundation

enum AppRoute: Hashable {
    case onboarding
    case home
    case search(initialQuery: String? = nil)
    case favorites
    case tickets
    case activityDetail(activityID: String)
    case checkout(activityID: String)
    case filters
    case map
    case settings
    case profile
    case auth
    case citySelection
    case maintenance
}

enum Tab: Int, CaseIterable, Hashable {
    case home
    case search
    case favorites
    case tickets
    case profile
    
    var title: String {
        switch self {
        case .home: return "Inicio"
        case .search: return "Buscar"
        case .favorites: return "Favoritos"
        case .tickets: return "Tickets"
        case .profile: return "Perfil"
        }
    }
    
    var icon: String {
        switch self {
        case .home: return "house"
        case .search: return "magnifyingglass"
        case .favorites: return "heart"
        case .tickets: return "ticket"
        case .profile: return "person"
        }
    }
    
    var selectedIcon: String {
        switch self {
        case .home: return "house.fill"
        case .search: return "magnifyingglass"
        case .favorites: return "heart.fill"
        case .tickets: return "ticket.fill"
        case .profile: return "person.fill"
        }
    }
}
