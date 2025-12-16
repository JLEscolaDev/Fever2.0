import Foundation

public final class FeverAuthRepository: AuthRepository {
    private let network: MockNetworkLayer

    public init(configuration: FeverAPIConfiguration = .default) {
        self.network = MockNetworkLayer(configuration: configuration)
    }

    public func authenticate(email: String, code: String) async throws -> AuthResponseDTO {
        try await network.perform {
            guard code == "000000" || code == "123456" else {
                throw MockNetworkError.simulatedFailure
            }
            return AuthResponseDTO(token: UUID().uuidString, expiresAt: .now.addingTimeInterval(3600))
        }
    }
}

