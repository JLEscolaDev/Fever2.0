import Foundation

protocol KeyValueStoring {
    func value<T>(forKey key: String) -> T?
    func set<T>(_ value: T?, forKey key: String)
}

struct UserDefaultsStorage: KeyValueStoring {
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func value<T>(forKey key: String) -> T? {
        return defaults.object(forKey: key) as? T
    }

    func set<T>(_ value: T?, forKey key: String) {
        defaults.set(value, forKey: key)
    }
}

