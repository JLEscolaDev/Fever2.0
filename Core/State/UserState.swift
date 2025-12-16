import Foundation
import Observation

@Observable final class UserState {
    private enum StorageKeys {
        static let selectedCity = "userState.selectedCity"
        static let favorites = "userState.favorites"
        static let onboarding = "userState.onboarding"
        static let categories = "userState.categories"
        static let filters = "userState.filters"
        static let language = "userState.language"
        static let sessionToken = "session.token"
    }

    @ObservationIgnored private let storage: KeyValueStoring
    @ObservationIgnored private let secureStorage: SecureStoring

    @ObservationIgnored private var storedSelectedCity: String
    @ObservationIgnored private var storedFavoriteIDs: Set<String>
    private var storedHasCompletedOnboarding: Bool // Remove @ObservationIgnored so changes are observable
    @ObservationIgnored private var storedPreferredCategories: [String]
    @ObservationIgnored private var storedFilters: [String: String]
    @ObservationIgnored private var storedPreferredLanguage: String
    @ObservationIgnored private var storedSessionToken: String?

    var selectedCity: String {
        get { storedSelectedCity }
        set {
            guard storedSelectedCity != newValue else { return }
            storedSelectedCity = newValue
            storage.set(newValue, forKey: StorageKeys.selectedCity)
        }
    }

    var favoriteActivityIDs: Set<String> {
        get { storedFavoriteIDs }
        set {
            storedFavoriteIDs = newValue
            storage.set(Array(newValue), forKey: StorageKeys.favorites)
        }
    }

    var hasCompletedOnboarding: Bool {
        get { storedHasCompletedOnboarding }
        set {
            guard storedHasCompletedOnboarding != newValue else { return }
            storedHasCompletedOnboarding = newValue
            storage.set(newValue, forKey: StorageKeys.onboarding)
        }
    }

    var preferredCategories: [String] {
        get { storedPreferredCategories }
        set {
            storedPreferredCategories = newValue
            storage.set(newValue, forKey: StorageKeys.categories)
        }
    }

    var lastUsedFilters: [String: String] {
        get { storedFilters }
        set {
            storedFilters = newValue
            storage.set(newValue, forKey: StorageKeys.filters)
        }
    }

    var preferredLanguage: String {
        get { storedPreferredLanguage }
        set {
            storedPreferredLanguage = newValue
            storage.set(newValue, forKey: StorageKeys.language)
        }
    }

    var sessionToken: String? {
        get { storedSessionToken }
        set {
            storedSessionToken = newValue
            secureStorage.writeValue(newValue, for: StorageKeys.sessionToken)
        }
    }

    init(
        configuration: AppConfiguration,
        storage: KeyValueStoring = UserDefaultsStorage(),
        secureStorage: SecureStoring = MockSecureStorage()
    ) {
        self.storage = storage
        self.secureStorage = secureStorage
        self.storedSelectedCity = storage.value(forKey: StorageKeys.selectedCity) ?? configuration.defaultCity
        if let rawFavorites: [String] = storage.value(forKey: StorageKeys.favorites) {
            self.storedFavoriteIDs = Set(rawFavorites)
        } else {
            self.storedFavoriteIDs = []
        }
        self.storedHasCompletedOnboarding = storage.value(forKey: StorageKeys.onboarding) ?? false
        self.storedPreferredCategories = storage.value(forKey: StorageKeys.categories) ?? []
        self.storedFilters = storage.value(forKey: StorageKeys.filters) ?? [:]
        self.storedPreferredLanguage = storage.value(forKey: StorageKeys.language) ?? Locale.current.language.languageCode?.identifier ?? "en"
        self.storedSessionToken = secureStorage.readValue(for: StorageKeys.sessionToken)
    }

    func toggleFavorite(activityID: String) {
        if favoriteActivityIDs.contains(activityID) {
            favoriteActivityIDs.remove(activityID)
        } else {
            favoriteActivityIDs.insert(activityID)
        }
    }

    func resetSession() {
        sessionToken = nil
        favoriteActivityIDs = []
        preferredCategories = []
        hasCompletedOnboarding = false
    }
}

