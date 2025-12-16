import Foundation

public struct ActivityDTO: Codable, Identifiable, Sendable {
    public let id: String
    public let title: String
    public let city: String
    public let venue: String
    public let price: Double
    public let currency: String
    public let imageURL: String
    public let tags: [String]
    public let shortDescription: String
    public let longDescription: String
    public let rating: Double
    public let reviewCount: Int
    public let durationMinutes: Int
    public let isInstantConfirmation: Bool
    public let nextAvailableDate: Date

    public init(
        id: String,
        title: String,
        city: String,
        venue: String,
        price: Double,
        currency: String,
        imageURL: String,
        tags: [String],
        shortDescription: String,
        longDescription: String,
        rating: Double,
        reviewCount: Int,
        durationMinutes: Int,
        isInstantConfirmation: Bool,
        nextAvailableDate: Date
    ) {
        self.id = id
        self.title = title
        self.city = city
        self.venue = venue
        self.price = price
        self.currency = currency
        self.imageURL = imageURL
        self.tags = tags
        self.shortDescription = shortDescription
        self.longDescription = longDescription
        self.rating = rating
        self.reviewCount = reviewCount
        self.durationMinutes = durationMinutes
        self.isInstantConfirmation = isInstantConfirmation
        self.nextAvailableDate = nextAvailableDate
    }
}

