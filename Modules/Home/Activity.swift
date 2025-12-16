import Foundation
import FeverAPI

struct Activity: Identifiable, Hashable {
    let id: String
    let title: String
    let venue: String
    let city: String
    let date: String?
    let time: String?
    let price: String
    let originalPrice: String?
    let tags: [String]
    let imageURL: String
    let rating: Double
    let reviewCount: Int
    let shortDescription: String
    var isFavorite: Bool
    
    var location: String {
        "\(venue), \(city)"
    }

    init(dto: ActivityDTO) {
        self.id = dto.id
        self.title = dto.title
        self.venue = dto.venue
        self.city = dto.city
        self.date = Self.formatDate(dto.nextAvailableDate)
        self.time = Self.formatTime(dto.nextAvailableDate)
        self.price = "\(String(format: "%.0f", dto.price)) \(dto.currency)"
        self.originalPrice = nil
        self.tags = dto.tags
        self.imageURL = dto.imageURL
        self.rating = dto.rating
        self.reviewCount = dto.reviewCount
        self.shortDescription = dto.shortDescription
        self.isFavorite = false
    }
    
    private static func formatDate(_ date: Date?) -> String? {
        guard let date else { return nil }
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE, d MMM"
        formatter.locale = Locale(identifier: "es_ES")
        return formatter.string(from: date).capitalized
    }
    
    private static func formatTime(_ date: Date?) -> String? {
        guard let date else { return nil }
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: date)
    }
}
