import Foundation
import Observation
import FeverAPI
import MapKit

@MainActor
@Observable final class MapViewModel {
    private let activitiesRepository: ActivitiesRepository
    let router: Routing
    let userState: UserState

    var activities: [Activity] = []
    var state: LoadableState<[Activity]> = .idle
    var hasPresentedActivitySheet: Bool = false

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
            let response = try await activitiesRepository.fetchHighlights(city: userState.selectedCity)
            let featured = response.featured.map(Activity.init(dto:))
            let trending = response.trending.map(Activity.init(dto:))
            let recommended = response.recommended.map(Activity.init(dto:))
            let allActivities = featured + trending + recommended
            // Remove duplicates by ID
            var uniqueActivities: [Activity] = []
            var seenIDs: Set<String> = []
            for activity in allActivities {
                if !seenIDs.contains(activity.id) {
                    uniqueActivities.append(activity)
                    seenIDs.insert(activity.id)
                }
            }
            activities = uniqueActivities
            state = .loaded(activities)
        } catch {
            state = .error(error)
        }
    }

    func openActivity(_ activity: Activity) {
        router.push(.activityDetail(activityID: activity.id))
    }
    
    func toggleFavorite(_ activity: Activity) {
        userState.toggleFavorite(activityID: activity.id)
    }
    
    func goBack() {
        router.pop()
    }
    
    func openSearch() {
        router.push(.search(initialQuery: nil))
    }
    
    func openSortOptions() {
        // TODO: Add sort options
    }
}

