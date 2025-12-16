import Foundation

public final class FeverOrderRepository: OrderRepository {
    private let network: MockNetworkLayer

    public init(configuration: FeverAPIConfiguration = .default) {
        self.network = MockNetworkLayer(configuration: configuration)
    }

    public func startCheckout(activityID: String) async throws -> CheckoutResponseDTO {
        try await network.perform {
            CheckoutResponseDTO(
                orderID: UUID().uuidString,
                paymentURL: URL(string: "https://feverup.com/checkout/\(activityID)")!,
                expiresAt: .now.addingTimeInterval(900)
            )
        }
    }
}

