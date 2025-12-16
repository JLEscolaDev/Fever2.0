import SwiftUI
import DesignSystem
import FeverAPI

struct CitySelectionView: View {
    @State private var model: CitySelectionViewModel

    init(viewModel: CitySelectionViewModel) {
        _model = State(initialValue: viewModel)
    }

    var body: some View {
        @Bindable var viewModel = model

        LoadableStateView(
            state: viewModel.state,
            retryAction: { Task { await viewModel.load() } },
            empty: {
                ContentUnavailableView("No cities", systemImage: "globe")
            },
            content: { cities in
                List(cities) { city in
                    Button {
                        viewModel.select(city: city)
                    } label: {
                        HStack {
                            VStack(alignment: .leading) {
                                Text(city.name)
                                Text(city.country)
                                    .font(DesignFont.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            if city.name == viewModel.currentCity {
                                Image(systemName: "checkmark")
                            }
                        }
                    }
                }
            }
        )
        .navigationTitle(L10n.localized("citySelection.title"))
        .task {
            await viewModel.load()
        }
    }
}

#if DEBUG
private final class PreviewMockRouter: Routing {
    func push(_ route: AppRoute) {}
    func pop() {}
    func setRoot(_ route: AppRoute) {}
    func reset() {}
    func presentSheet(_ route: AppRoute, detents: [PresentationDetent]) {}
    func dismissSheet() {}
    // MARK: - Derived navigation state
    var isCurrentTabAtRoot: Bool { true }
    var topRoute: AppRoute? { .citySelection }
}

private struct PreviewMockCityRepository: CityRepository {
    func fetchCities() async throws -> CitiesResponseDTO {
        CitiesResponseDTO(cities: [
            CityDTO(id: "madrid", name: "Madrid", country: "España"),
            CityDTO(id: "barcelona", name: "Barcelona", country: "España"),
            CityDTO(id: "valencia", name: "Valencia", country: "España")
        ])
    }
}

private extension UserState {
    static var previewState: UserState {
        let config = AppConfiguration.default
        let state = UserState(configuration: config)
        state.selectedCity = "Madrid"
        return state
    }
}

#Preview {
    NavigationStack {
        CitySelectionView(
            viewModel: CitySelectionViewModel(
                cityRepository: PreviewMockCityRepository(),
                userState: .previewState,
                router: PreviewMockRouter()
            )
        )
    }
}
#endif

