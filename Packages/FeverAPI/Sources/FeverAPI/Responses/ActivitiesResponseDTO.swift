import Foundation

public struct ActivitiesResponseDTO: Codable, Sendable {
    public let city: String
    public let featured: [ActivityDTO]
    public let trending: [ActivityDTO]
    public let recommended: [ActivityDTO]

    public init(
        city: String,
        featured: [ActivityDTO],
        trending: [ActivityDTO],
        recommended: [ActivityDTO]
    ) {
        self.city = city
        self.featured = featured
        self.trending = trending
        self.recommended = recommended
    }
}

