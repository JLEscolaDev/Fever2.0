import Foundation
import Observation
import FeverAPI

@MainActor
@Observable final class ProfileViewModel {
    private let profileRepository: ProfileRepository
    private let userState: UserState

    var state: LoadableState<Profile> = .idle
    var availableCategories = ["Immersive", "Music", "Food", "Wellness", "Workshops"]
    var selectedCategories: Set<String> = []

    init(profileRepository: ProfileRepository, userState: UserState) {
        self.profileRepository = profileRepository
        self.userState = userState
    }

    func load() async {
        state = .loading
        do {
            let profile = try await profileRepository.fetchProfile()
            selectedCategories = Set(profile.preferredCategories)
            state = .loaded(Profile(dto: profile))
        } catch {
            state = .error(error)
        }
    }

    func toggleCategory(_ category: String) {
        if selectedCategories.contains(category) {
            selectedCategories.remove(category)
        } else {
            selectedCategories.insert(category)
        }
    }

    func save() async {
        guard !selectedCategories.isEmpty else { return }
        do {
            let updated = try await profileRepository.updatePreferences(categories: Array(selectedCategories))
            userState.preferredCategories = updated.preferredCategories
            state = .loaded(Profile(dto: updated))
        } catch {
            state = .error(error)
        }
    }
}

