import SwiftUI
import DesignSystem
import FeverAPI
import Design

struct AppNavigator: View {
    @Bindable var router: AppRouter
    @Bindable var userState: UserState

    let container: DependencyContainer
    let configuration: AppConfiguration

    var body: some View {
        Group {
            if configuration.isMaintenanceModeEnabled {
                MaintenanceView()
            } else if !userState.hasCompletedOnboarding {
                OnboardingView(
                    viewModel: OnboardingViewModel(router: router, userState: userState),
                    router: router,
                    userState: userState
                )
                .environment(userState)
            } else {
                // BouncyTabBar sustituye a la TabView + customTabBar
                bouncyTabBarView
                    .environment(userState)
                    .sheet(item: $router.sheetPresentation) { presentation in
                        sheetDestination(for: presentation.route)
                            .presentationDetents(Set(presentation.detents))
                            .presentationDragIndicator(.visible)
                            .environment(userState)
                            .background(DesignColor.background)
                    }
            }
        }
    }
    
    // MARK: - BouncyTabBar
    
    private var bouncyTabBarView: some View {
        BouncyTabBar(
            // 0 - Home
            BouncyTabBarItem(
                tabButton: .init(title: "Para ti", image: UIImage(systemName: "house"), tag: 0)
            ) {
                NavigationStack(path: $router.path) {
                    tabRootView(for: .home)
                        .navigationDestination(for: AppRoute.self) { route in
                            destination(for: route)
                        }
                }
                .onAppear { router.setActiveTab(.home) }
            },
            // 1 - Buscar
            BouncyTabBarItem(
                tabButton: .init(title: "Buscar", image: UIImage(systemName: "magnifyingglass"), tag: 1)
            ) {
                NavigationStack(path: $router.path) {
                    tabRootView(for: .search)
                        .navigationDestination(for: AppRoute.self) { route in
                            destination(for: route)
                        }
                }
                .onAppear { router.setActiveTab(.search) }
            },
            // 2 - Favoritos
            BouncyTabBarItem(
                tabButton: .init(title: "Favoritos", image: UIImage(systemName: "heart"), tag: 2)
            ) {
                NavigationStack(path: $router.path) {
                    tabRootView(for: .favorites)
                        .navigationDestination(for: AppRoute.self) { route in
                            destination(for: route)
                        }
                }
                .onAppear { router.setActiveTab(.favorites) }
            },
            // 3 - Tickets
            BouncyTabBarItem(
                tabButton: .init(title: "Tickets", image: UIImage(systemName: "ticket"), tag: 3)
            ) {
                NavigationStack(path: $router.path) {
                    tabRootView(for: .tickets)
                        .navigationDestination(for: AppRoute.self) { route in
                            destination(for: route)
                        }
                }
                .onAppear { router.setActiveTab(.tickets) }
            },
            // 4 - Perfil
            BouncyTabBarItem(
                tabButton: .init(title: "Perfil", image: UIImage(systemName: "person"), tag: 4)
            ) {
                NavigationStack(path: $router.path) {
                    tabRootView(for: .profile)
                        .navigationDestination(for: AppRoute.self) { route in
                            destination(for: route)
                        }
                }
                .onAppear { router.setActiveTab(.profile) }
            }
        )
    }
    
    // MARK: - Tab Content roots (reutilizamos tu lógica existente)
    
    @ViewBuilder
    private func tabRootView(for tab: Tab) -> some View {
        switch tab {
        case .home:
            HomeView(
                viewModel: HomeViewModel(
                    activitiesRepository: container.activitiesRepository,
                    router: router,
                    userState: userState
                )
            )
        case .search:
            SearchView(
                viewModel: SearchViewModel(
                    initialQuery: nil,
                    activitiesRepository: container.activitiesRepository,
                    userState: userState,
                    router: router
                )
            )
        case .favorites:
            FavoritesView(
                viewModel: FavoritesViewModel(
                    activitiesRepository: container.activitiesRepository,
                    router: router,
                    userState: userState
                )
            )
        case .tickets:
            TicketsView(
                viewModel: TicketsViewModel(
                    router: router,
                    userState: userState
                )
            )
        case .profile:
            SettingsView(
                viewModel: SettingsViewModel(
                    profileRepository: container.profileRepository,
                    router: router,
                    userState: userState,
                    configuration: configuration
                )
            )
        }
    }

    // MARK: - Push Destinations
    
    @ViewBuilder
    private func destination(for route: AppRoute) -> some View {
        switch route {
        case .onboarding:
            OnboardingView(
                viewModel: OnboardingViewModel(router: router, userState: userState),
                router: router,
                userState: userState
            )
        case .home:
            HomeView(
                viewModel: HomeViewModel(
                    activitiesRepository: container.activitiesRepository,
                    router: router,
                    userState: userState
                )
            )
        case let .activityDetail(activityID):
            ActivityDetailView(
                viewModel: ActivityDetailViewModel(
                    activityID: activityID,
                    activitiesRepository: container.activitiesRepository,
                    router: router,
                    userState: userState
                )
            )
        case let .search(initialQuery):
            SearchView(
                viewModel: SearchViewModel(
                    initialQuery: initialQuery,
                    activitiesRepository: container.activitiesRepository,
                    userState: userState,
                    router: router
                ),
                showsBackButton: true
            )
        case .favorites:
            FavoritesView(
                viewModel: FavoritesViewModel(
                    activitiesRepository: container.activitiesRepository,
                    router: router,
                    userState: userState
                )
            )
        case .tickets:
            TicketsView(
                viewModel: TicketsViewModel(
                    router: router,
                    userState: userState
                )
            )
        case .settings:
            SettingsView(
                viewModel: SettingsViewModel(
                    profileRepository: container.profileRepository,
                    router: router,
                    userState: userState,
                    configuration: configuration
                )
            )
        case .profile:
            ProfileView(
                viewModel: ProfileViewModel(
                    profileRepository: container.profileRepository,
                    userState: userState
                )
            )
        case .checkout(let activityID):
            CheckoutView(
                viewModel: CheckoutViewModel(
                    activityID: activityID,
                    orderRepository: container.orderRepository,
                    router: router
                )
            )
        case .auth:
            AuthView(
                viewModel: AuthViewModel(
                    authRepository: container.authRepository,
                    router: router,
                    userState: userState
                )
            )
        case .map:
            MapView(
                viewModel: MapViewModel(
                    activitiesRepository: container.activitiesRepository,
                    router: router,
                    userState: userState
                )
            )
        case .filters, .citySelection, .maintenance:
            EmptyView() // Handled as sheets
        }
    }
    
    // MARK: - Sheet Destinations
    
    @ViewBuilder
    private func sheetDestination(for route: AppRoute) -> some View {
        switch route {
        case .filters:
            FiltersView(
                viewModel: FiltersViewModel(userState: userState, router: router)
            )
        case .citySelection:
            CitySelectionView(
                viewModel: CitySelectionViewModel(
                    cityRepository: container.cityRepository,
                    userState: userState,
                    router: router
                )
            )
        default:
            destination(for: route)
        }
    }
}
