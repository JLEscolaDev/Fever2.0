import Foundation
import Observation

@MainActor
@Observable final class OnboardingViewModel {
    private let router: Routing
    private let userState: UserState

    init(router: Routing, userState: UserState) {
        self.router = router
        self.userState = userState
    }

    func completeOnboarding() {
        userState.hasCompletedOnboarding = true
        router.setRoot(.home)
    }
}

