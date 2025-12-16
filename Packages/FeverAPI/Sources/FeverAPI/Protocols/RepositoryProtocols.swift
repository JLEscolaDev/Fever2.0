import Foundation

public protocol ActivitiesRepository {
    func fetchHighlights(city: String) async throws -> ActivitiesResponseDTO
    func fetchActivityDetail(id: String) async throws -> ActivityDTO
    func searchActivities(city: String, query: String?, filters: [String: String]) async throws -> ActivitiesResponseDTO
}

public protocol ProfileRepository {
    func fetchProfile() async throws -> ProfileDTO
    func updatePreferences(categories: [String]) async throws -> ProfileDTO
}

public protocol AuthRepository {
    func authenticate(email: String, code: String) async throws -> AuthResponseDTO
}

public protocol CityRepository {
    func fetchCities() async throws -> CitiesResponseDTO
}

public protocol OrderRepository {
    func startCheckout(activityID: String) async throws -> CheckoutResponseDTO
}

