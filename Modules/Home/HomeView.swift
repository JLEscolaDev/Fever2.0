import SwiftUI
import DesignSystem
import FeverAPI

private struct ScrollOffsetPreferenceKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

struct HomeView: View {
    @State private var model: HomeViewModel
    @State private var searchText = ""
    @State private var selectedCategoryID: String?
    @State private var scrollOffset: CGFloat = 0

    init(viewModel: HomeViewModel) {
        _model = State(initialValue: viewModel)
    }
    
    private let categories: [CategoryScrollView.Category] = [
        .init(id: "concerts", title: "Conciertos", icon: "music.note"),
        .init(id: "candlelight", title: "Candlelight", icon: "flame"),
        .init(id: "immersive", title: "Inmersivo", icon: "sparkles"),
        .init(id: "cinema", title: "Cine", icon: "film"),
        .init(id: "restaurants", title: "Restaurantes", icon: "fork.knife"),
    ]

    var body: some View {
        @Bindable var viewModel = model

        ZStack(alignment: .bottom) {
            ScrollView {
                VStack(spacing: Spacing.sectionGap) {
                    headerSection(viewModel: viewModel)
                    
                    // 1) Hero ancho completo
                    heroSection(viewModel: viewModel)
                    
                    // 2) Banner Black Friday ancho completo (alto ~120)
                    blackFridaySection()
                    
                    // 3) Scroll horizontal de categorías (1/3 ancho, ~100 alto)
                    categoriesRowSection()
                    
                    // 4) Top 5 (con números 1..5)
                    LoadableStateView(
                        state: viewModel.state,
                        retryAction: { Task { await viewModel.load() } },
                        empty: { EmptyView() },
                        content: { snapshot in
                            topFiveSection(snapshot: snapshot, viewModel: viewModel)
                        }
                    )
                    
                    // 5) Grid 2 columnas (celdas cuadradas ~ mitad de ancho)
                    LoadableStateView(
                        state: viewModel.state,
                        retryAction: { Task { await viewModel.load() } },
                        empty: { EmptyView() },
                        content: { snapshot in
                            gridHalfWidthSection(snapshot: snapshot, viewModel: viewModel)
                        }
                    )
                }
                .padding(.bottom, 100)
                .overlay(alignment: .top) {
                    GeometryReader { proxy in
                        Color.clear
                            .preference(
                                key: ScrollOffsetPreferenceKey.self,
                                value: proxy.frame(in: .named("scroll")).minY
                            )
                    }
                    .frame(height: 0)
                }
            }
            .coordinateSpace(name: "scroll")
            .onPreferenceChange(ScrollOffsetPreferenceKey.self) { value in
                scrollOffset = value
            }
            .background(DesignColor.background)
            .scrollIndicators(.hidden)
            .hideKeyboardOnTap()
            
            // Floating map button
            VStack {
                Spacer()
                FloatingButton(scrollOffset > -50 ? "Mapa" : nil, icon: "map") {
                    viewModel.openMap()
                }
                .animation(.easeInOut, value: scrollOffset > -50)
                .padding(.bottom, 90)
            }
        }
        .navigationBarBackButtonHidden(true)
        .task {
            await viewModel.load()
        }
        .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("FiltersApplied"))) { _ in
            Task { await viewModel.load() }
        }
    }
    
    // MARK: - Header Section
    
    private func headerSection(viewModel: HomeViewModel) -> some View {
        VStack(spacing: Spacing.lg) {
            HStack {
                CityPickerButton(cityName: viewModel.currentCity) {
                    viewModel.openCitySelector()
                }
                Spacer()
            }
            .padding(.horizontal, Spacing.screenHorizontal)
            
            SearchBarView(text: $searchText, placeholder: "Buscar planes") {
                viewModel.searchQuery = searchText
                viewModel.openSearch()
            }
            .padding(.horizontal, Spacing.screenHorizontal)
            .onTapGesture {
                viewModel.openSearch()
            }
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: Spacing.sm) {
                    ChipView("Hoy", style: .outlined, isSelected: true) {
                        viewModel.openFilters()
                    }
                    ChipView("Categoría", icon: "chevron.down", style: .outlined) {
                        viewModel.openFilters()
                    }
                    ChipView("Ordenar por", icon: "arrow.up.arrow.down", style: .outlined) {
                        viewModel.openFilters()
                    }
                }
                .padding(.horizontal, Spacing.screenHorizontal)
            }
        }
        .padding(.top, Spacing.md)
    }
    
    // MARK: - 1) Hero ancho completo
    
    private func heroSection(viewModel: HomeViewModel) -> some View {
        FullWidthHeroCard(
            imageURL: "https://offloadmedia.feverup.com/secretmedianetwork.com/wp-content/uploads/2023/05/14072631/2024_08_17_Anantara-Villa-Padierna-Palacea_MARBELLA_ES_13_nwdypo-1-1024x683.jpg",
            title: "Conciertos Candlelight",
            subtitle: "Mucho más que conciertos de música clásica",
            onTap: { viewModel.openSearch() }
        )
        .padding(.horizontal, Spacing.screenHorizontal)
    }
    
    // MARK: - 2) Banner Black Friday
    
    private func blackFridaySection() -> some View {
        FullWidthBannerCard(
            imageURL: "https://www.fundeu.es/wp-content/uploads/2024/12/foto-reco-confeti-pexels-nietjuh-796607.png",
            title: "Black Friday 2025",
            onTap: {}
        )
        .padding(.horizontal, Spacing.screenHorizontal)
    }
    
    // MARK: - 3) Categorías fila (1/3 ancho, ~100 alto)
    
    private func categoriesRowSection() -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: Spacing.md) {
                ForEach(sampleCategoryPills, id: \.title) { pill in
                    CategoryPillCard(
                        imageURL: pill.imageURL,
                        title: pill.title
                    )
                }
            }
            .padding(.horizontal, Spacing.screenHorizontal)
        }
    }
    
    private var sampleCategoryPills: [(title: String, imageURL: String)] {
        [
            ("Eventos de música", "https://images.unsplash.com/photo-1511379938547-c1f69419868d?w=800"),
            ("Experiencias y Exposiciones Inmersivas", "https://images.unsplash.com/photo-1556157382-97eda2d62296?w=800"),
            ("Gastronomía", "https://images.unsplash.com/photo-1504674900247-0877df9cc836?w=800"),
            ("Cine", "https://images.unsplash.com/photo-1517604931442-7e0c8ed2963f?w=800")
        ]
    }
    
    // MARK: - 4) Top 5
    
    private func topFiveSection(snapshot: HomeViewModel.Snapshot, viewModel: HomeViewModel) -> some View {
        VStack(alignment: .leading, spacing: Spacing.sectionHeaderGap) {
            SectionHeaderView("Top 5 en \(viewModel.currentCity)")
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: Spacing.md) {
                    ForEach(Array(snapshot.featured.prefix(5).enumerated()), id: \.element.id) { index, activity in
                        RankedFeaturedCard(
                            imageURL: activity.imageURL,
                            rank: index + 1,
                            isFavorite: viewModel.isFavorite(activity),
                            width: 240,
                            height: 200,
                            onFavorite: { viewModel.toggleFavorite(activity) }
                        )
                        .onTapGesture {
                            viewModel.openActivity(activity)
                        }
                    }
                }
                .padding(.horizontal, Spacing.screenHorizontal)
            }
        }
    }
    
    // MARK: - 5) Grid 2 columnas (celdas cuadradas mitad de ancho)
    
    private func gridHalfWidthSection(snapshot: HomeViewModel.Snapshot, viewModel: HomeViewModel) -> some View {
        let columns = [
            GridItem(.flexible(), spacing: Spacing.md),
            GridItem(.flexible(), spacing: Spacing.md)
        ]
        return VStack(alignment: .leading, spacing: Spacing.sectionHeaderGap) {
            SectionHeaderView("Cerca de ti", actionTitle: "Ver todo") {
                viewModel.openSearch()
            }
            LazyVGrid(columns: columns, spacing: Spacing.md) {
                ForEach(snapshot.trending) { activity in
                    SquareHalfWidthCard(
                        imageURL: activity.imageURL,
                        title: activity.title,
                        isFavorite: viewModel.isFavorite(activity),
                        onFavorite: { viewModel.toggleFavorite(activity) }
                    )
                    .onTapGesture {
                        viewModel.openActivity(activity)
                    }
                }
            }
            .padding(.horizontal, Spacing.screenHorizontal)
        }
    }
    
    // MARK: - Helpers
    
    private func activityCardModel(from activity: Activity, viewModel: HomeViewModel) -> ActivityCardView.Model {
        .init(
            id: activity.id,
            title: activity.title,
            venue: activity.venue,
            date: activity.date,
            time: activity.time,
            price: activity.price,
            originalPrice: activity.originalPrice,
            imageURL: activity.imageURL,
            rating: activity.rating,
            reviewCount: activity.reviewCount,
            tags: activity.tags,
            isFavorite: viewModel.isFavorite(activity)
        )
    }
}

// MARK: - Local reusable cells (mover a DesignSystem cuando quieras)

// 1) Hero ancho completo
private struct FullWidthHeroCard: View {
    let imageURL: String
    let title: String
    let subtitle: String
    var onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            ZStack(alignment: .bottomLeading) {
                AsyncImage(url: URL(string: imageURL)) { phase in
                    switch phase {
                    case .success(let image): image.resizable().scaledToFill()
                    case .failure: Rectangle().fill(DesignColor.surface)
                    case .empty:
                        Rectangle().fill(DesignColor.surface)
                            .overlay(ProgressView().tint(DesignColor.primary))
                    @unknown default: Rectangle().fill(DesignColor.surface)
                    }
                }
                .frame(height: 240)
                .clipped()
                .clipShape(RoundedRectangle(cornerRadius: CornerRadius.xl))
                
                LinearGradient(
                    colors: [Color.black.opacity(0.0), Color.black.opacity(0.55)],
                    startPoint: .center, endPoint: .bottom
                )
                .frame(height: 140)
                .frame(maxWidth: .infinity, alignment: .bottom)
                .clipShape(RoundedRectangle(cornerRadius: CornerRadius.xl))
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(DesignFont.title2)
                        .foregroundStyle(.white)
                    Text(subtitle)
                        .font(DesignFont.body)
                        .foregroundStyle(DesignColor.textSecondary)
                }
                .padding(Spacing.lg)
            }
        }
        .buttonStyle(.plain)
    }
}

// 2) Banner ancho completo (alto ~120)
private struct FullWidthBannerCard: View {
    let imageURL: String
    let title: String
    var onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            ZStack(alignment: .leading) {
                AsyncImage(url: URL(string: imageURL)) { phase in
                    switch phase {
                    case .success(let image): image.resizable().scaledToFill()
                    case .failure: Rectangle().fill(DesignColor.surface)
                    case .empty:
                        Rectangle().fill(DesignColor.surface)
                            .overlay(ProgressView().tint(DesignColor.primary))
                    @unknown default: Rectangle().fill(DesignColor.surface)
                    }
                }
                .frame(height: 120)
                .clipped()
                .clipShape(RoundedRectangle(cornerRadius: CornerRadius.lg))
                
                Text(title)
                    .font(DesignFont.title) // reemplazo de DesignFont.title3
                    .foregroundStyle(.white)
                    .fontWeight(.heavy)
                    .shadow(radius: 8)
                    .padding(Spacing.lg)
            }
        }
        .buttonStyle(.plain)
    }
}

// 3) Categoría pill 1/3 ancho, alto ~100
private struct CategoryPillCard: View {
    let imageURL: String
    let title: String
    
    var body: some View {
        GeometryReader { geo in
            let width = geo.size.width
            ZStack(alignment: .bottomLeading) {
                AsyncImage(url: URL(string: imageURL)) { phase in
                    switch phase {
                    case .success(let image): image.resizable().scaledToFill()
                    case .failure: Rectangle().fill(DesignColor.surface)
                    case .empty:
                        Rectangle().fill(DesignColor.surface)
                            .overlay(ProgressView().tint(DesignColor.primary))
                    @unknown default: Rectangle().fill(DesignColor.surface)
                    }
                }
                .frame(width: width, height: 100)
                .clipped()
                .clipShape(RoundedRectangle(cornerRadius: CornerRadius.lg))
                .overlay(
                    RoundedRectangle(cornerRadius: CornerRadius.lg)
                        .stroke(DesignColor.divider, lineWidth: 1)
                )
                
                Text(title)
                    .font(DesignFont.body)
                    .foregroundStyle(.white)
                    .padding(.horizontal, Spacing.md)
                    .padding(.vertical, Spacing.sm)
            }
        }
        .frame(width: UIScreen.main.bounds.width / 3 - Spacing.screenHorizontal / 2, height: 100)
    }
}

// 4) Top 5 – tarjeta con número abajo-izquierda
private struct RankedFeaturedCard: View {
    let imageURL: String
    let rank: Int
    var isFavorite: Bool
    var width: CGFloat
    var height: CGFloat
    var onFavorite: (() -> Void)?
    
    var body: some View {
        ZStack(alignment: .topTrailing) {
            AsyncImage(url: URL(string: imageURL)) { phase in
                switch phase {
                case .success(let image): image.resizable().scaledToFill()
                case .failure: Rectangle().fill(DesignColor.surface)
                case .empty:
                    Rectangle().fill(DesignColor.surface)
                        .overlay(ProgressView().tint(DesignColor.primary))
                @unknown default: Rectangle().fill(DesignColor.surface)
                }
            }
            .frame(width: width, height: height)
            .clipped()
            .clipShape(RoundedRectangle(cornerRadius: CornerRadius.lg))
            .overlay(alignment: .bottomLeading) {
                ZStack {
                    Text("\(rank)")
                        .font(.system(size: height * 0.45, weight: .black, design: .rounded))
                        .foregroundStyle(.black.opacity(0.9))
                        .offset(x: 2, y: 2)
                    Text("\(rank)")
                        .font(.system(size: height * 0.45, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                }
                .padding(Spacing.md)
            }
            
            Button {
                onFavorite?()
            } label: {
                Image(systemName: isFavorite ? "heart.fill" : "heart")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(isFavorite ? DesignColor.error : Color.white)
                    .padding(Spacing.sm)
                    .background(.ultraThinMaterial)
                    .clipShape(Circle())
            }
            .padding(Spacing.sm)
        }
        .frame(width: width, height: height)
    }
}

// 5) Cuadrada media pantalla (2 por fila)
private struct SquareHalfWidthCard: View {
    let imageURL: String
    let title: String
    var isFavorite: Bool
    var onFavorite: (() -> Void)?
    
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            VStack(alignment: .leading, spacing: Spacing.sm) {
                ZStack(alignment: .topTrailing) {
                    AsyncImage(url: URL(string: imageURL)) { phase in
                        switch phase {
                        case .success(let image): image.resizable().scaledToFill()
                        case .failure: Rectangle().fill(DesignColor.surface)
                        case .empty:
                            Rectangle().fill(DesignColor.surface)
                                .overlay(ProgressView().tint(DesignColor.primary))
                        @unknown default: Rectangle().fill(DesignColor.surface)
                        }
                    }
                    .frame(width: w, height: w)
                    .clipped()
                    .clipShape(RoundedRectangle(cornerRadius: CornerRadius.md))
                    
                    if let onFavorite {
                        Button(action: onFavorite) {
                            Image(systemName: isFavorite ? "heart.fill" : "heart")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundStyle(isFavorite ? DesignColor.error : Color.white)
                                .padding(Spacing.xs)
                                .background(.ultraThinMaterial)
                                .clipShape(Circle())
                        }
                        .padding(Spacing.xs)
                    }
                }
                
                Text(title)
                    .font(DesignFont.captionMedium)
                    .foregroundStyle(DesignColor.textPrimary)
                    .lineLimit(2)
            }
        }
        .frame(height: (UIScreen.main.bounds.width - Spacing.screenHorizontal * 2 - Spacing.md) / 2 + 40)
    }
}

#if DEBUG
private final class PreviewMockRouter: Routing {
    func push(_ route: AppRoute) {}
    func pop() {}
    func setRoot(_ route: AppRoute) {}
    func reset() {}
    func presentSheet(_ route: AppRoute, detents: [PresentationDetent]) {}
    func dismissSheet() {}
    // MARK: - Derived navigation state
    var isCurrentTabAtRoot: Bool { false }
    var topRoute: AppRoute? { .none }
}

private struct PreviewMockActivitiesRepository: ActivitiesRepository {
    private func mockActivity(id: String, title: String, city: String) -> ActivityDTO {
        let calendar = Calendar.current
        return ActivityDTO(
            id: id,
            title: title,
            city: city,
            venue: "Auditorio Municipal",
            price: 25.0,
            currency: "€",
            imageURL: "https://images.unsplash.com/photo-1493225457124-a3eb161ffa5f?w=800",
            tags: ["Conciertos", "Rock"],
            shortDescription: "Un evento increíble",
            longDescription: "Descripción detallada del evento",
            rating: 4.7,
            reviewCount: 342,
            durationMinutes: 120,
            isInstantConfirmation: true,
            nextAvailableDate: calendar.date(byAdding: .day, value: 3, to: Date()) ?? Date()
        )
    }
    
    func fetchHighlights(city: String) async throws -> ActivitiesResponseDTO {
        let activities = [
            mockActivity(id: "genesis_tribute", title: "Génesis Tribute", city: city),
            mockActivity(id: "jazz_room", title: "The Jazz Room", city: city)
        ]
        return ActivitiesResponseDTO(
            city: city,
            featured: Array(activities.prefix(5)),
            trending: Array(activities.prefix(4)),
            recommended: activities.shuffled()
        )
    }
    
    func searchActivities(city: String, query: String?, filters: [String: String]) async throws -> ActivitiesResponseDTO {
        let activities = [
            mockActivity(id: "genesis_tribute", title: "Génesis Tribute", city: city)
        ]
        return ActivitiesResponseDTO(
            city: city,
            featured: [],
            trending: [],
            recommended: activities
        )
    }
    
    func fetchActivityDetail(id: String) async throws -> ActivityDTO {
        return mockActivity(id: id, title: "Génesis Tribute: Symphonic Experience", city: "Madrid")
    }
}

private extension UserState {
    static var previewState: UserState {
        let config = AppConfiguration.default
        let state = UserState(configuration: config)
        state.selectedCity = "Madrid"
        return state
    }
}

#Preview {
    HomeView(
        viewModel: HomeViewModel(
            activitiesRepository: PreviewMockActivitiesRepository(),
            router: PreviewMockRouter(),
            userState: .previewState
        )
    )
}
#endif
