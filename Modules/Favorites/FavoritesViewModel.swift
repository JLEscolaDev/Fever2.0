import Foundation
import Observation
import FeverAPI

@MainActor
@Observable final class FavoritesViewModel {
    private let activitiesRepository: ActivitiesRepository
    private let router: Routing
    private let userState: UserState

    var state: LoadableState<[Activity]> = .idle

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
        let ids = Array(userState.favoriteActivityIDs)
        guard !ids.isEmpty else {
            state = .empty
            return
        }
        state = .loading
        do {
            var activities: [Activity] = []
            for id in ids {
                let dto = try await activitiesRepository.fetchActivityDetail(id: id)
                activities.append(Activity(dto: dto))
            }
            state = .loaded(activities)
        } catch {
            state = .error(error)
        }
    }

    func open(_ activity: Activity) {
        router.push(.activityDetail(activityID: activity.id))
    }

    func remove(_ activity: Activity) {
        userState.toggleFavorite(activityID: activity.id)
        Task { await load() }
    }
    
    func openSearch() {
        router.push(.search(initialQuery: nil))
    }
}

