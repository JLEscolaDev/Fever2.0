import Foundation
import Observation
import DesignSystem

struct Ticket: Identifiable, Hashable {
    let id: String
    let eventTitle: String
    let venue: String
    let date: String
    let time: String
    let imageURL: String
    let status: TicketStatus
    let qrCode: String?
    
    enum TicketStatus: Hashable {
        case upcoming
        case past
        case cancelled
        
        var title: String {
            switch self {
            case .upcoming: return "Próximo"
            case .past: return "Pasado"
            case .cancelled: return "Cancelado"
            }
        }
        
        var badgeStyle: BadgeView.Style {
            switch self {
            case .upcoming: return .success
            case .past: return .secondary
            case .cancelled: return .error
            }
        }
    }
}

@MainActor
@Observable final class TicketsViewModel {
    private let router: Routing
    private let userState: UserState

    var state: LoadableState<[Ticket]> = .idle

    init(router: Routing, userState: UserState) {
        self.router = router
        self.userState = userState
    }

    func load() async {
        // In a real app, this would fetch from an orders repository
        // For now, we'll show empty state
        state = .empty
    }

    func openTicket(_ ticket: Ticket) {
        // TODO: Navigate to ticket detail
    }
    
    func openSearch() {
        router.push(.search(initialQuery: nil))
    }
}

