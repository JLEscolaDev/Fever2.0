import Foundation
import Observation
import FeverAPI

@MainActor
@Observable final class AuthViewModel {
    private let authRepository: AuthRepository
    private let router: Routing
    private let userState: UserState

    var email: String = ""
    var code: String = ""
    var state: LoadableState<Void> = .idle

    init(authRepository: AuthRepository, router: Routing, userState: UserState) {
        self.authRepository = authRepository
        self.router = router
        self.userState = userState
    }

    func authenticate() async {
        guard !email.isEmpty, !code.isEmpty else { return }
        state = .loading
        do {
            let response = try await authRepository.authenticate(email: email, code: code)
            userState.sessionToken = response.token
            state = .loaded(())
            router.setRoot(.home)
        } catch {
            state = .error(error)
        }
    }
}

