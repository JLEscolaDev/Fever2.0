import Foundation
import Observation
import FeverAPI

struct CheckoutSummary {
    let orderID: String
    let paymentURL: URL
    let expiresAt: Date

    init(dto: CheckoutResponseDTO) {
        orderID = dto.orderID
        paymentURL = dto.paymentURL
        expiresAt = dto.expiresAt
    }
}

@MainActor
@Observable final class CheckoutViewModel {
    private let activityID: String
    private let orderRepository: OrderRepository
    private let router: Routing

    var state: LoadableState<CheckoutSummary> = .idle

    init(activityID: String, orderRepository: OrderRepository, router: Routing) {
        self.activityID = activityID
        self.orderRepository = orderRepository
        self.router = router
    }

    func start() async {
        state = .loading
        do {
            let dto = try await orderRepository.startCheckout(activityID: activityID)
            state = .loaded(CheckoutSummary(dto: dto))
        } catch {
            state = .error(error)
        }
    }

    func closeFlow() {
        router.pop()
    }
}

