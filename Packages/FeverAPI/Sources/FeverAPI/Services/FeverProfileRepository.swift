import Foundation

public final class FeverProfileRepository: ProfileRepository {
    private let network: MockNetworkLayer

    public init(configuration: FeverAPIConfiguration = .default) {
        self.network = MockNetworkLayer(configuration: configuration)
    }

    public func fetchProfile() async throws -> ProfileDTO {
        try await network.perform {
            MockDataProvider.profile
        }
    }

    public func updatePreferences(categories: [String]) async throws -> ProfileDTO {
        try await network.perform {
            ProfileDTO(
                id: MockDataProvider.profile.id,
                name: MockDataProvider.profile.name,
                email: MockDataProvider.profile.email,
                avatarURL: MockDataProvider.profile.avatarURL,
                preferredCategories: categories,
                preferredLanguage: MockDataProvider.profile.preferredLanguage
            )
        }
    }
}

