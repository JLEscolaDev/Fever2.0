import Foundation

public struct CityDTO: Codable, Identifiable, Sendable {
    public let id: String
    public let name: String
    public let country: String

    public init(id: String, name: String, country: String) {
        self.id = id
        self.name = name
        self.country = country
    }
}

public struct CitiesResponseDTO: Codable, Sendable {
    public let cities: [CityDTO]

    public init(cities: [CityDTO]) {
        self.cities = cities
    }
}

