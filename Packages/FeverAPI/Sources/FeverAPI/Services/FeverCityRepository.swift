import Foundation

public final class FeverCityRepository: CityRepository {
    private let network: MockNetworkLayer

    public init(configuration: FeverAPIConfiguration = .default) {
        self.network = MockNetworkLayer(configuration: configuration)
    }

    public func fetchCities() async throws -> CitiesResponseDTO {
        try await network.perform {
            CitiesResponseDTO(cities: MockDataProvider.cities)
        }
    }
}

