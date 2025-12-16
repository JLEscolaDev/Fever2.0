import Foundation
import Observation
import FeverAPI

@MainActor
@Observable final class SearchViewModel {
    private let activitiesRepository: ActivitiesRepository
    private let userState: UserState
    private let router: Routing

    var query: String
    var state: LoadableState<[Activity]> = .idle
    var recentSearches: [String] = []

    let suggestions = ["Candlelight", "Conciertos", "Inmersivo", "Brunch", "Wellness", "Comedy", "Teatro"]

    init(
        initialQuery: String?,
        activitiesRepository: ActivitiesRepository,
        userState: UserState,
        router: Routing
    ) {
        self.query = initialQuery ?? ""
        self.activitiesRepository = activitiesRepository
        self.userState = userState
        self.router = router
    }
    
    var hasActiveFilters: Bool {
        !userState.lastUsedFilters.isEmpty
    }

    func search() async {
        state = .loading
        do {
            let response = try await activitiesRepository.searchActivities(
                city: userState.selectedCity,
                query: query.isEmpty ? nil : query,
                filters: userState.lastUsedFilters
            )
            
            // We merge all sections and remove duplicates by id
            let all = response.recommended + response.trending + response.featured
            var seen = Set<String>()
            let uniqueDTOs = all.filter { dto in
                if seen.contains(dto.id) { return false }
                seen.insert(dto.id)
                return true
            }
            
            let activities = uniqueDTOs.map(Activity.init(dto:))
            state = activities.isEmpty ? .empty : .loaded(activities)
        } catch {
            state = .error(error)
        }
    }
    
    func loadAllActivities() async {
        // Todas: sin query y sin filtros
        userState.lastUsedFilters = [:]
        query = ""
        await search()
    }

    func selectSuggestion(_ suggestion: String) async {
        query = suggestion
        await search()
    }

    func openDetail(_ activity: Activity) {
        router.push(.activityDetail(activityID: activity.id))
    }
    
    func toggleFavorite(_ activity: Activity) {
        userState.toggleFavorite(activityID: activity.id)
    }
    
    func openFilters() {
        router.presentSheet(.filters, detents: [.medium])
    }
    
    func openSortOptions() {
        // TODO: Add sort options sheet
    }
    
    func clearFilters() {
        // Limpiar filtros y recargar todas
        userState.lastUsedFilters = [:]
        query = ""
        Task { await search() }
    }
    
    func clearRecentSearches() {
        recentSearches.removeAll()
    }
    
    func goBack() {
        router.pop()
    }
}
