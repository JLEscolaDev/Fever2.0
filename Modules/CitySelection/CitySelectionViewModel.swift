import Foundation
import Observation
import FeverAPI

@MainActor
@Observable final class CitySelectionViewModel {
    private let cityRepository: CityRepository
    private let userState: UserState
    private let router: Routing

    var state: LoadableState<[CityDTO]> = .idle

    init(cityRepository: CityRepository, userState: UserState, router: Routing) {
        self.cityRepository = cityRepository
        self.userState = userState
        self.router = router
    }

    func load() async {
        state = .loading
        do {
            let response = try await cityRepository.fetchCities()
            state = .loaded(response.cities)
        } catch {
            state = .error(error)
        }
    }

    func select(city: CityDTO) {
        userState.selectedCity = city.name
        router.dismissSheet()
        router.pop()
    }

    var currentCity: String {
        userState.selectedCity
    }
}

