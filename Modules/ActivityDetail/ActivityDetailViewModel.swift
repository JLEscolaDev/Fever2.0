import Foundation
import Observation
import FeverAPI

@MainActor
@Observable final class ActivityDetailViewModel {
    private let activityID: String
    private let activitiesRepository: ActivitiesRepository
    private let router: Routing
    private let userState: UserState

    var state: LoadableState<ActivityDetail> = .idle

    init(
        activityID: String,
        activitiesRepository: ActivitiesRepository,
        router: Routing,
        userState: UserState
    ) {
        self.activityID = activityID
        self.activitiesRepository = activitiesRepository
        self.router = router
        self.userState = userState
    }

    func load() async {
        state = .loading
        do {
            let dto = try await activitiesRepository.fetchActivityDetail(id: activityID)
            state = .loaded(ActivityDetail(dto: dto))
        } catch {
            state = .error(error)
        }
    }

    func startCheckout() {
        router.push(.checkout(activityID: activityID))
    }

    func toggleFavorite() {
        userState.toggleFavorite(activityID: activityID)
    }

    var isFavorite: Bool {
        userState.favoriteActivityIDs.contains(activityID)
    }
    
    var heroImageURL: String? {
        if case .loaded(let detail) = state {
            return detail.heroImage
        }
        return nil
    }
    
    func goBack() {
        router.pop()
    }
    
    func share() {
        // TODO: Implement share functionality
    }
}
