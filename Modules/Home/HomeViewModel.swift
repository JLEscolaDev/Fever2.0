import Foundation
import Observation
import FeverAPI
import SwiftUI

@MainActor
@Observable final class HomeViewModel {
    struct Snapshot {
        let featured: [Activity]
        let trending: [Activity]
        let recommended: [Activity]
    }

    private let activitiesRepository: ActivitiesRepository
    private let router: Routing
    let userState: UserState

    var state: LoadableState<Snapshot> = .idle
    var searchQuery: String = ""

    init(
        activitiesRepository: ActivitiesRepository,
        router: Routing,
        userState: UserState
    ) {
        self.activitiesRepository = activitiesRepository
        self.router = router
        self.userState = userState
    }

    func load() async {
        state = .loading
        do {
            // Use search with filters if any are applied
            let response: ActivitiesResponseDTO
            if !userState.lastUsedFilters.isEmpty {
                response = try await activitiesRepository.searchActivities(
                    city: userState.selectedCity,
                    query: nil,
                    filters: userState.lastUsedFilters
                )
            } else {
                response = try await activitiesRepository.fetchHighlights(city: userState.selectedCity)
            }
            
            let featured = response.featured.map(Activity.init(dto:))
            let trending = response.trending.map(Activity.init(dto:))
            let recommended = response.recommended.map(Activity.init(dto:))
            if featured.isEmpty && trending.isEmpty && recommended.isEmpty {
                state = .empty
            } else {
                state = .loaded(Snapshot(featured: featured, trending: trending, recommended: recommended))
            }
        } catch {
            state = .error(error)
        }
    }

    func openFilters() {
        router.presentSheet(.filters, detents: [.medium])
    }

    func openSearch() {
        router.push(.search(initialQuery: searchQuery))
    }

    func openActivity(_ activity: Activity) {
        router.push(.activityDetail(activityID: activity.id))
    }

    func toggleFavorite(_ activity: Activity) {
        userState.toggleFavorite(activityID: activity.id)
    }

    func isFavorite(_ activity: Activity) -> Bool {
        userState.favoriteActivityIDs.contains(activity.id)
    }

    var currentCity: String {
        userState.selectedCity
    }

    func openCitySelector() {
        router.presentSheet(
            .citySelection,
            detents: [.fraction(0.35), .medium, .large]
        )
    }
    
    func openMap() {
        router.push(.map)
    }
}
