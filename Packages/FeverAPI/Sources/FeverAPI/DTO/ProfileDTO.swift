import Foundation

public struct ProfileDTO: Codable, Sendable {
    public let id: String
    public let name: String
    public let email: String
    public let avatarURL: String
    public let preferredCategories: [String]
    public let preferredLanguage: String

    public init(
        id: String,
        name: String,
        email: String,
        avatarURL: String,
        preferredCategories: [String],
        preferredLanguage: String
    ) {
        self.id = id
        self.name = name
        self.email = email
        self.avatarURL = avatarURL
        self.preferredCategories = preferredCategories
        self.preferredLanguage = preferredLanguage
    }
}

