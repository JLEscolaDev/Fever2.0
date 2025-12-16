import Foundation

public final class FeverActivitiesRepository: ActivitiesRepository {
    private let network: MockNetworkLayer

    public init(configuration: FeverAPIConfiguration = .default) {
        self.network = MockNetworkLayer(configuration: configuration)
    }

    public func fetchHighlights(city: String) async throws -> ActivitiesResponseDTO {
        try await network.perform {
            let activities = MockDataProvider.activities(for: city)
            return ActivitiesResponseDTO(
                city: city,
                featured: Array(activities.prefix(5)),
                trending: Array(activities.dropFirst(2).prefix(4)),
                recommended: activities.shuffled()
            )
        }
    }

    public func fetchActivityDetail(id: String) async throws -> ActivityDTO {
        try await network.perform {
            let city = MockDataProvider.cities.first?.name ?? "Zaragoza"
            let activities = MockDataProvider.activities(for: city)
            return activities.first { $0.id == id } ?? activities.first!
        }
    }

    public func searchActivities(city: String, query: String?, filters: [String: String]) async throws -> ActivitiesResponseDTO {
        try await network.perform {
            var activities = MockDataProvider.activities(for: city)
            if let query, !query.isEmpty {
                activities = activities.filter { 
                    $0.title.localizedCaseInsensitiveContains(query) ||
                    $0.tags.contains(where: { $0.localizedCaseInsensitiveContains(query) })
                }
            }
            if let tag = filters["tag"] {
                activities = activities.filter { $0.tags.contains(where: { $0.caseInsensitiveCompare(tag) == .orderedSame }) }
            }
            if let category = filters["category"] {
                activities = activities.filter { $0.tags.contains(where: { $0.localizedCaseInsensitiveContains(category) }) }
            }
            if activities.isEmpty {
                return ActivitiesResponseDTO(city: city, featured: [], trending: [], recommended: [])
            }
            return ActivitiesResponseDTO(
                city: city,
                featured: Array(activities.prefix(2)),
                trending: activities,
                recommended: activities.reversed()
            )
        }
    }
}
