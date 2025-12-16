import SwiftUI
import Observation
import DesignSystem
import FeverAPI

@main
struct FeverApp: App {
    @State private var userState: UserState
    @State private var router: AppRouter

    private let configuration: AppConfiguration
    private let container: DependencyContainer

    init() {
        let configuration = AppConfiguration.default
        let container = DependencyContainer(apiConfiguration: .default)
        let userState = UserState(configuration: configuration)
        let initialRoute: AppRoute = configuration.isMaintenanceModeEnabled
            ? .maintenance
            : (userState.hasCompletedOnboarding ? .home : .onboarding)

        _userState = State(initialValue: userState)
        _router = State(initialValue: AppRouter(initialRoute: initialRoute))
        self.configuration = configuration
        self.container = container
    }

    var body: some Scene {
        WindowGroup {
            AppNavigator(
                router: router,
                userState: userState,
                container: container,
                configuration: configuration
            )
        }
    }
}

