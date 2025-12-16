import Foundation

struct MockDataProvider {
    static func activities(for city: String) -> [ActivityDTO] {
        let calendar = Calendar.current
        
        return [
            ActivityDTO(
                id: "genesis_tribute",
                title: "Génesis Tribute: Symphonic Experience",
                city: city,
                venue: "Auditorio Municipal",
                price: 25.0,
                currency: "€",
                imageURL: "https://images.unsplash.com/photo-1493225457124-a3eb161ffa5f?w=800",
                tags: ["Conciertos", "Rock"],
                shortDescription: "Un tributo sinfónico a Genesis.",
                longDescription: "Vive la música de Genesis como nunca antes con una orquesta sinfónica completa interpretando sus mayores éxitos.",
                rating: 4.7,
                reviewCount: 342,
                durationMinutes: 120,
                isInstantConfirmation: true,
                nextAvailableDate: calendar.date(byAdding: .day, value: 3, to: .now) ?? .now
            ),
            ActivityDTO(
                id: "jazz_room",
                title: "The Jazz Room: Live Sessions",
                city: city,
                venue: "Club de Jazz",
                price: 18.0,
                currency: "€",
                imageURL: "https://images.unsplash.com/photo-1511192336575-5a79af67a629?w=800",
                tags: ["Jazz", "Música en vivo"],
                shortDescription: "Jazz en vivo en un ambiente íntimo.",
                longDescription: "Disfruta de una velada de jazz con músicos locales e internacionales en un club exclusivo.",
                rating: 4.8,
                reviewCount: 567,
                durationMinutes: 90,
                isInstantConfirmation: true,
                nextAvailableDate: calendar.date(byAdding: .day, value: 1, to: .now) ?? .now
            ),
            ActivityDTO(
                id: "candlelight_coldplay",
                title: "Candlelight: Tributo a Coldplay",
                city: city,
                venue: "Palacio de la Aljafería",
                price: 15.0,
                currency: "€",
                imageURL: "https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=800",
                tags: ["Candlelight", "Música"],
                shortDescription: "Los éxitos de Coldplay a la luz de las velas.",
                longDescription: "Un cuarteto de cuerdas interpreta las canciones más icónicas de Coldplay en un ambiente mágico iluminado por miles de velas.",
                rating: 4.9,
                reviewCount: 1234,
                durationMinutes: 70,
                isInstantConfirmation: true,
                nextAvailableDate: calendar.date(byAdding: .day, value: 2, to: .now) ?? .now
            ),
            ActivityDTO(
                id: "candlelight_vivaldi",
                title: "Candlelight: Las Cuatro Estaciones de Vivaldi",
                city: city,
                venue: "Royal Conservatory",
                price: 35.0,
                currency: "€",
                imageURL: "https://images.unsplash.com/photo-1514320291840-2e0a9bf2a9ae?w=800",
                tags: ["Clásica", "Candlelight"],
                shortDescription: "Un concierto multisensorial a la luz de las velas.",
                longDescription: "Una velada de cuerdas iluminada por velas con las secciones más queridas de la obra de Vivaldi.",
                rating: 4.9,
                reviewCount: 5821,
                durationMinutes: 70,
                isInstantConfirmation: true,
                nextAvailableDate: calendar.date(byAdding: .day, value: 4, to: .now) ?? .now
            ),
            ActivityDTO(
                id: "el_kanka",
                title: "El Kanka en Concierto",
                city: city,
                venue: "Teatro Principal",
                price: 28.0,
                currency: "€",
                imageURL: "https://images.unsplash.com/photo-1501386761578-eac5c94b800a?w=800",
                tags: ["Conciertos", "Pop"],
                shortDescription: "El Kanka presenta su nuevo disco.",
                longDescription: "El cantautor malagueño presenta en directo su último trabajo discográfico con banda completa.",
                rating: 4.6,
                reviewCount: 892,
                durationMinutes: 120,
                isInstantConfirmation: false,
                nextAvailableDate: calendar.date(byAdding: .day, value: 7, to: .now) ?? .now
            ),
            ActivityDTO(
                id: "immersive_van_gogh",
                title: "Van Gogh: Experiencia Inmersiva",
                city: city,
                venue: "Centro de Arte Digital",
                price: 16.0,
                currency: "€",
                imageURL: "https://images.unsplash.com/photo-1579783902614-a3fb3927b6a5?w=800",
                tags: ["Inmersivo", "Arte"],
                shortDescription: "Sumérgete en las obras de Van Gogh.",
                longDescription: "Una experiencia inmersiva 360° donde las obras de Van Gogh cobran vida a través de proyecciones gigantes.",
                rating: 4.5,
                reviewCount: 2341,
                durationMinutes: 60,
                isInstantConfirmation: true,
                nextAvailableDate: calendar.date(byAdding: .day, value: 1, to: .now) ?? .now
            ),
            ActivityDTO(
                id: "comedy_night",
                title: "Noche de Comedia Stand-Up",
                city: city,
                venue: "Comedy Club",
                price: 12.0,
                currency: "€",
                imageURL: "https://images.unsplash.com/photo-1527224857830-43a7acc85260?w=800",
                tags: ["Comedia", "Espectáculos"],
                shortDescription: "Los mejores cómicos del momento.",
                longDescription: "Una noche de risas con los mejores monologuistas del panorama nacional.",
                rating: 4.4,
                reviewCount: 456,
                durationMinutes: 90,
                isInstantConfirmation: true,
                nextAvailableDate: calendar.date(byAdding: .day, value: 5, to: .now) ?? .now
            ),
            ActivityDTO(
                id: "wine_tasting",
                title: "Cata de Vinos Premium",
                city: city,
                venue: "Bodega Histórica",
                price: 45.0,
                currency: "€",
                imageURL: "https://images.unsplash.com/photo-1510812431401-41d2bd2722f3?w=800",
                tags: ["Gastronomía", "Experiencias"],
                shortDescription: "Descubre los mejores vinos de la región.",
                longDescription: "Una cata guiada por un sommelier experto con maridaje de quesos artesanales.",
                rating: 4.7,
                reviewCount: 234,
                durationMinutes: 120,
                isInstantConfirmation: false,
                nextAvailableDate: calendar.date(byAdding: .day, value: 6, to: .now) ?? .now
            )
        ]
    }

    static let profile = ProfileDTO(
        id: "user_001",
        name: "Alex Rivera",
        email: "alex.rivera@example.com",
        avatarURL: "https://images.unsplash.com/photo-1504593811423-6dd665756598?w=200",
        preferredCategories: ["Inmersivo", "Gastronomía"],
        preferredLanguage: "es"
    )

    static let cities = [
        CityDTO(id: "zaragoza", name: "Zaragoza", country: "España"),
        CityDTO(id: "madrid", name: "Madrid", country: "España"),
        CityDTO(id: "barcelona", name: "Barcelona", country: "España"),
        CityDTO(id: "valencia", name: "Valencia", country: "España"),
        CityDTO(id: "sevilla", name: "Sevilla", country: "España")
    ]
}
