import Foundation

protocol SecureStoring {
    func readValue(for key: String) -> String?
    func writeValue(_ value: String?, for key: String)
}

struct MockSecureStorage: SecureStoring {
    private let defaults: UserDefaults
    private let prefix = "secure."

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func readValue(for key: String) -> String? {
        defaults.string(forKey: prefix + key)
    }

    func writeValue(_ value: String?, for key: String) {
        defaults.set(value, forKey: prefix + key)
    }
}

