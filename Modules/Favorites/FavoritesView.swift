import SwiftUI
import DesignSystem
import FeverAPI

struct FavoritesView: View {
    @State private var model: FavoritesViewModel

    init(viewModel: FavoritesViewModel) {
        _model = State(initialValue: viewModel)
    }

    var body: some View {
        @Bindable var viewModel = model

        VStack(spacing: 0) {
            // Header
            HStack {
                Text("Favoritos")
                    .font(DesignFont.title)
                    .foregroundStyle(DesignColor.textPrimary)
                Spacer()
            }
            .padding(.horizontal, Spacing.screenHorizontal)
            .padding(.vertical, Spacing.lg)
            
            // Content
            LoadableStateView(
                state: viewModel.state,
                retryAction: { Task { await viewModel.load() } },
                empty: {
                    EmptyStateView(
                        illustration: .favorites,
                        title: "¡Aún no tienes favoritos!",
                        message: "Empieza a explorar y guarda los que más te gusten",
                        actionTitle: "Buscar planes"
                    ) {
                        viewModel.openSearch()
                    }
                },
                content: { activities in
                    favoritesListView(activities: activities, viewModel: viewModel)
                }
            )
        }
        .background(DesignColor.background)
        .navigationBarHidden(true)
        .task {
            await viewModel.load()
        }
    }
    
    private func favoritesListView(activities: [Activity], viewModel: FavoritesViewModel) -> some View {
        ScrollView {
            LazyVStack(spacing: Spacing.cardGap) {
                ForEach(activities) { activity in
                    ActivityCardView(
                        model: .init(
                            id: activity.id,
                            title: activity.title,
                            venue: activity.venue,
                            date: activity.date,
                            time: activity.time,
                            price: activity.price,
                            imageURL: activity.imageURL,
                            rating: activity.rating,
                            reviewCount: activity.reviewCount,
                            tags: activity.tags,
                            isFavorite: true
                        )
                    ) {
                        viewModel.remove(activity)
                    }
                    .onTapGesture {
                        viewModel.open(activity)
                    }
                }
            }
            .padding(.horizontal, Spacing.screenHorizontal)
            .padding(.top, Spacing.md)
        }
    }
}

// MARK: - Preview Helpers (temporary until PreviewHelpers is in Xcode project)
#if DEBUG
private final class PreviewMockRouter: Routing {
    func push(_ route: AppRoute) {}
    func pop() {}
    func setRoot(_ route: AppRoute) {}
    func reset() {}
    func presentSheet(_ route: AppRoute, detents: [PresentationDetent]) {}
    func dismissSheet() {}
    // MARK: - Derived navigation state
    var isCurrentTabAtRoot: Bool { true }
    var topRoute: AppRoute? { .favorites }
}

private struct PreviewMockActivitiesRepository: ActivitiesRepository {
    func fetchHighlights(city: String) async throws -> ActivitiesResponseDTO {
        let calendar = Calendar.current
        let activities = [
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
                nextAvailableDate: calendar.date(byAdding: .day, value: 3, to: Date()) ?? Date()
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
                nextAvailableDate: calendar.date(byAdding: .day, value: 1, to: Date()) ?? Date()
            )
        ]
        return ActivitiesResponseDTO(
            city: city,
            featured: Array(activities.prefix(5)),
            trending: Array(activities.prefix(4)),
            recommended: activities.shuffled()
        )
    }
    
    func searchActivities(city: String, query: String?, filters: [String: String]) async throws -> ActivitiesResponseDTO {
        let calendar = Calendar.current
        let activities = [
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
                nextAvailableDate: calendar.date(byAdding: .day, value: 3, to: Date()) ?? Date()
            )
        ]
        return ActivitiesResponseDTO(
            city: city,
            featured: [],
            trending: [],
            recommended: activities
        )
    }
    
    func fetchActivityDetail(id: String) async throws -> ActivityDTO {
        let calendar = Calendar.current
        return ActivityDTO(
            id: id,
            title: "Génesis Tribute: Symphonic Experience",
            city: "Madrid",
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
            nextAvailableDate: calendar.date(byAdding: .day, value: 3, to: Date()) ?? Date()
        )
    }
}

private extension UserState {
    static var previewState: UserState {
        let config = AppConfiguration.default
        let state = UserState(configuration: config)
        state.selectedCity = "Madrid"
        state.favoriteActivityIDs = ["genesis_tribute", "jazz_room"]
        return state
    }
}

#Preview {
    FavoritesView(
        viewModel: FavoritesViewModel(
            activitiesRepository: PreviewMockActivitiesRepository(),
            router: PreviewMockRouter(),
            userState: .previewState
        )
    )
}
#endif
