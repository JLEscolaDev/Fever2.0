import FeverAPI

struct DependencyContainer {
    let activitiesRepository: ActivitiesRepository
    let profileRepository: ProfileRepository
    let authRepository: AuthRepository
    let cityRepository: CityRepository
    let orderRepository: OrderRepository

    init(apiConfiguration: FeverAPIConfiguration = .default) {
        activitiesRepository = FeverActivitiesRepository(configuration: apiConfiguration)
        profileRepository = FeverProfileRepository(configuration: apiConfiguration)
        authRepository = FeverAuthRepository(configuration: apiConfiguration)
        cityRepository = FeverCityRepository(configuration: apiConfiguration)
        orderRepository = FeverOrderRepository(configuration: apiConfiguration)
    }
}

