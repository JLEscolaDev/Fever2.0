import Foundation
import FeverAPI

struct ActivityDetail {
    let id: String
    let title: String
    let description: String
    let price: String
    let tags: [String]
    let venue: String
    let address: String
    let rating: String
    let heroImage: String
    let duration: String
    let nextDate: String?
    let isInstantConfirmation: Bool

    init(dto: ActivityDTO) {
        id = dto.id
        title = dto.title
        description = dto.longDescription
        price = "\(String(format: "%.0f", dto.price)) \(dto.currency)"
        tags = dto.tags
        venue = dto.venue
        address = "\(dto.venue), \(dto.city)"
        rating = String(format: "%.1f", dto.rating)
        heroImage = dto.imageURL
        duration = "\(dto.durationMinutes) min"
        nextDate = Self.formatDate(dto.nextAvailableDate)
        isInstantConfirmation = dto.isInstantConfirmation
    }
    
    private static func formatDate(_ date: Date?) -> String? {
        guard let date else { return nil }
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE, d MMM"
        formatter.locale = Locale(identifier: "es_ES")
        return formatter.string(from: date).capitalized
    }
}
