import Testing
@testable import Fever2
import FeverAPI

final class StubActivitiesRepository: ActivitiesRepository {
    var response: ActivitiesResponseDTO = ActivitiesResponseDTO(
        city: "Madrid",
        featured: [],
        trending: [],
        recommended: []
    )

    func fetchHighlights(city: String) async throws -> ActivitiesResponseDTO {
        response
    }

    func fetchActivityDetail(id: String) async throws -> ActivityDTO {
        response.featured.first ?? SampleData.activity
    }

    func searchActivities(city: String, query: String?, filters: [String : String]) async throws -> ActivitiesResponseDTO {
        response
    }
}

enum SampleData {
    static let activity = ActivityDTO(
        id: "sample",
        title: "Sample Show",
        city: "Madrid",
        venue: "Fever Venue",
        price: 25,
        currency: "EUR",
        imageURL: "https://example.com/image.jpg",
        tags: ["Immersive"],
        shortDescription: "Short description",
        longDescription: "Long description",
        rating: 4.9,
        reviewCount: 100,
        durationMinutes: 90,
        isInstantConfirmation: true,
        nextAvailableDate: .now
    )
}

@MainActor
struct HomeViewModelTests {
    @Test func setsLoadedState() async throws {
        let repo = StubActivitiesRepository()
        repo.response = ActivitiesResponseDTO(
            city: "Madrid",
            featured: [SampleData.activity],
            trending: [],
            recommended: []
        )
        let router = AppRouter(initialRoute: .home)
        let userState = UserState(configuration: .default)
        let viewModel = HomeViewModel(activitiesRepository: repo, router: router, userState: userState)

        await viewModel.load()

        if case .loaded = viewModel.state {
            #expect(true)
        } else {
            Issue.record("Expected loaded state")
        }
    }
}

