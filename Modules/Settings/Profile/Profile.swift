import Foundation
import FeverAPI

struct Profile {
    let id: String
    let name: String
    let email: String
    let avatarURL: String
    let preferredCategories: [String]
    let preferredLanguage: String

    init(dto: ProfileDTO) {
        self.id = dto.id
        self.name = dto.name
        self.email = dto.email
        self.avatarURL = dto.avatarURL
        self.preferredCategories = dto.preferredCategories
        self.preferredLanguage = dto.preferredLanguage
    }
    
    var initials: String {
        let components = name.split(separator: " ")
        let first = components.first?.first.map(String.init) ?? ""
        let last = components.dropFirst().first?.first.map(String.init) ?? ""
        return first + last
    }
}
