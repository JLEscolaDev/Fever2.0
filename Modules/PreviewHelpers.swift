import Foundation
import SwiftUI
import FeverAPI

// MARK: - Mock Router

final class MockRouter: Routing {
    var root: AppRoute = .home
    var path: [AppRoute] = []
    
    func push(_ route: AppRoute) {}
    func pop() {}
    func setRoot(_ route: AppRoute) {}
    func reset() {}
    func presentSheet(_ route: AppRoute, detents: [PresentationDetent]) {}
    func dismissSheet() {}
}

// MARK: - Mock Repositories

struct MockActivitiesRepository: ActivitiesRepository {
    func fetchHighlights(city: String) async throws -> ActivitiesResponseDTO {
        let activities = MockDataProvider.activities(for: city)
        return ActivitiesResponseDTO(
            featured: Array(activities.prefix(5)),
            trending: Array(activities.prefix(4)),
            recommended: Array(activities.shuffled())
        )
    }
    
    func searchActivities(city: String, query: String?, filters: [String: String]) async throws -> ActivitiesResponseDTO {
        let activities = MockDataProvider.activities(for: city)
        return ActivitiesResponseDTO(
            featured: [],
            trending: [],
            recommended: activities
        )
    }
    
    func fetchActivityDetail(id: String) async throws -> ActivityDTO {
        let activities = MockDataProvider.activities(for: "Madrid")
        return activities.first ?? activities[0]
    }
}

struct MockProfileRepository: ProfileRepository {
    func fetchProfile() async throws -> ProfileDTO {
        ProfileDTO(
            id: "user123",
            name: "Juan Pérez",
            email: "juan@example.com",
            avatarURL: nil,
            preferredLanguage: "es"
        )
    }
    
    func updatePreferences(categories: [String]) async throws -> ProfileDTO {
        ProfileDTO(
            id: "user123",
            name: "Juan Pérez",
            email: "juan@example.com",
            avatarURL: nil,
            preferredLanguage: "es"
        )
    }
}

struct MockAuthRepository: AuthRepository {
    func authenticate(email: String, code: String) async throws -> AuthResponseDTO {
        AuthResponseDTO(token: "mock_token", userID: "user123")
    }
}

struct MockCityRepository: CityRepository {
    func fetchCities() async throws -> CitiesResponseDTO {
        CitiesResponseDTO(cities: [
            CityDTO(id: "madrid", name: "Madrid", country: "España"),
            CityDTO(id: "barcelona", name: "Barcelona", country: "España"),
            CityDTO(id: "valencia", name: "Valencia", country: "España")
        ])
    }
}

struct MockOrderRepository: OrderRepository {
    func startCheckout(activityID: String) async throws -> CheckoutResponseDTO {
        CheckoutResponseDTO(
            orderID: "order123",
            paymentURL: URL(string: "https://feverup.com/checkout/\(activityID)")!,
            expiresAt: Date().addingTimeInterval(900)
        )
    }
}

// MARK: - Preview Helpers

extension UserState {
    static var preview: UserState {
        let config = AppConfiguration.default
        let state = UserState(configuration: config)
        state.selectedCity = "Madrid"
        state.favoriteActivityIDs = ["genesis_tribute", "jazz_room"]
        return state
    }
}

extension AppConfiguration {
    static var preview: AppConfiguration {
        AppConfiguration.default
    }
}

