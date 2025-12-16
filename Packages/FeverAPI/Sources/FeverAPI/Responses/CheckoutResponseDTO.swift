import Foundation

public struct CheckoutResponseDTO: Codable, Sendable {
    public let orderID: String
    public let paymentURL: URL
    public let expiresAt: Date

    public init(orderID: String, paymentURL: URL, expiresAt: Date) {
        self.orderID = orderID
        self.paymentURL = paymentURL
        self.expiresAt = expiresAt
    }
}

