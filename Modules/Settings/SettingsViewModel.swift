import Foundation
import Observation
import SwiftUI
import FeverAPI

@MainActor
@Observable final class SettingsViewModel {
    private let profileRepository: ProfileRepository
    private let router: Routing
    private let userState: UserState
    private let configuration: AppConfiguration

    var profileState: LoadableState<Profile> = .idle
    var isMaintenanceEnabled: Bool
    var notificationsEnabled: Bool = true

    init(
        profileRepository: ProfileRepository,
        router: Routing,
        userState: UserState,
        configuration: AppConfiguration
    ) {
        self.profileRepository = profileRepository
        self.router = router
        self.userState = userState
        self.configuration = configuration
        self.isMaintenanceEnabled = configuration.isMaintenanceModeEnabled
    }

    func loadProfile() async {
        guard userState.sessionToken != nil else {
            profileState = .empty
            return
        }
        
        profileState = .loading
        do {
            let dto = try await profileRepository.fetchProfile()
            profileState = .loaded(Profile(dto: dto))
        } catch {
            profileState = .error(error)
        }
    }

    // MARK: - Navigation
    
    func openEditProfile() {
        router.push(.profile)
    }
    
    func openFriends() {
        // TODO: Add friends route
    }
    
    func openCoupons() {
        // TODO: Add coupons route
    }
    
    func openPayments() {
        // TODO: Add payments route
    }
    
    func openFeverClub() {
        // TODO: Add Fever Club route
    }
    
    func openTerms() {
        // TODO: Open terms URL
    }
    
    func openPrivacy() {
        // TODO: Open privacy URL
    }
    
    func openLogin() {
        router.push(.auth)
    }
    
    func logout() {
        userState.sessionToken = nil
        profileState = .empty
    }
    
    func deleteAccount() {
        // TODO: Show confirmation and delete account
    }

    func toggleMaintenance(_ isEnabled: Bool) {
        isMaintenanceEnabled = isEnabled
    }
}
