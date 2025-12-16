import SwiftUI
import DesignSystem
import FeverAPI

struct ActivityDetailView: View {
    @State private var model: ActivityDetailViewModel

    init(viewModel: ActivityDetailViewModel) {
        _model = State(initialValue: viewModel)
    }

    var body: some View {
        @Bindable var viewModel = model

        ZStack(alignment: .bottom) {
//            GeometryReader { geometry in
                ScrollView {
                    
                    ZStack {
                        VStack(alignment: .leading, spacing: 0) {
                            // Hero image with overlaid navigation
                            //                        ZStack(alignment: .top) {
                            heroImage(url: viewModel.heroImageURL)
                            
                            
                            //                        }
                            
                            // Content
                            LoadableStateView(
                                state: viewModel.state,
                                retryAction: { Task { await viewModel.load() } },
                                empty: {
                                    EmptyStateView(
                                        illustration: .error,
                                        title: "Evento no disponible",
                                        message: "Este evento ya no está disponible"
                                    )
                                },
                                content: { detail in
                                    VStack(alignment: .leading, spacing: Spacing.xl) {
                                        titleSection(detail: detail)
                                        quickInfoSection(detail: detail)
                                        descriptionSection(detail: detail)
                                        
                                        if !detail.tags.isEmpty {
                                            tagsSection(tags: detail.tags)
                                        }
                                        
                                        locationSection(detail: detail)
                                    }
                                    .padding(.horizontal, Spacing.screenHorizontal)
                                    .padding(.top, Spacing.lg)
                                }
                            )//.frame(width: geometry.size.width)
                        }
                        .padding(.bottom, 100)
                        // Navigation bar overlay
                        navigationBar(viewModel: viewModel)
                            .padding(.horizontal, Spacing.screenHorizontal)
                            //.frame(width: geometry.size.width)
                    } // Space for bottom CTA
                    
                }
                .scrollIndicators(.hidden)
//            }
            
            // Bottom CTA
            if case .loaded(let detail) = viewModel.state {
                bottomCTA(detail: detail, viewModel: viewModel)
            }
        }
        .background(DesignColor.background)
        .ignoresSafeArea(edges: .top)
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .tabBar)
        .task {
            await viewModel.load()
        }
    }
    
    private func navigationBar(viewModel: ActivityDetailViewModel) -> some View {
        VStack {
            HStack {
                Button {
                    viewModel.goBack()
                } label: {
                    HStack(spacing: Spacing.xs) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 16, weight: .semibold))
                        Text("Atrás")
                            .font(DesignFont.bodyMedium)
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal, Spacing.md)
                    .padding(.vertical, Spacing.sm)
                    .background(.ultraThinMaterial.opacity(0.8))
                    .clipShape(Capsule())
                }
                
                Spacer()
                
                HStack(spacing: Spacing.sm) {
                    Button {
                        viewModel.share()
                    } label: {
                        Image(systemName: "square.and.arrow.up")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundStyle(.white)
                            .padding(12)
                            .background(.ultraThinMaterial.opacity(0.8))
                            .clipShape(Circle())
                    }
                    
                    Button {
                        viewModel.toggleFavorite()
                    } label: {
                        Image(systemName: viewModel.isFavorite ? "heart.fill" : "heart")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundStyle(viewModel.isFavorite ? DesignColor.error : .white)
                            .padding(12)
                            .background(.ultraThinMaterial.opacity(0.8))
                            .clipShape(Circle())
                    }
                }
            }
//                                .frame(width: geometry.size.width)
//            .padding(.horizontal, Spacing.screenHorizontal)
            .padding(.top, 60)
            Spacer()
        }
//                            .frame(height: 320)
    }
    
    // MARK: - Hero Image
    
    private func heroImage(url: String?) -> some View {
        AsyncImage(url: URL(string: url ?? "")) { phase in
            switch phase {
            case .success(let image):
                image
                    .resizable()
                    .scaleEffect(1, anchor: .top)
                    .overlay(
                        LinearGradient(
                            colors: [.black.opacity(0.4), .clear],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
            case .failure:
                Rectangle()
                    .fill(DesignColor.surface)
                    .overlay(
                        Image(systemName: "photo")
                            .font(.system(size: 48))
                            .foregroundStyle(DesignColor.textMuted)
                    )
            case .empty:
                Rectangle()
                    .fill(DesignColor.surface)
                    .overlay(ProgressView().tint(DesignColor.primary))
            @unknown default:
                Rectangle().fill(DesignColor.surface)
            }
        }
        .frame(height: 320)
        .frame(maxWidth: .infinity)
        .clipped()
    }
    
    // MARK: - Title Section
    
    private func titleSection(detail: ActivityDetail) -> some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text(detail.title)
                .font(DesignFont.title)
                .foregroundStyle(DesignColor.textPrimary)
            
            HStack(spacing: Spacing.sm) {
                HStack(spacing: Spacing.xxs) {
                    Image(systemName: "star.fill")
                        .font(.system(size: 12))
                        .foregroundStyle(DesignColor.warning)
                    Text(detail.rating)
                        .font(DesignFont.bodyMedium)
                        .foregroundStyle(DesignColor.textPrimary)
                }
                
                Text("·")
                    .foregroundStyle(DesignColor.textMuted)
                
                Text(detail.venue)
                    .font(DesignFont.body)
                    .foregroundStyle(DesignColor.textSecondary)
            }
        }
        .padding(.top, Spacing.md)
    }
    
    // MARK: - Quick Info Section
    
    private func quickInfoSection(detail: ActivityDetail) -> some View {
        HStack(spacing: 0) {
            quickInfoItem(icon: "clock", title: "Duración", value: detail.duration)
            
            Spacer()
            
            Rectangle()
                .fill(DesignColor.divider)
                .frame(width: 1, height: 50)
            
            Spacer()
            
            quickInfoItem(icon: "calendar", title: "Fecha", value: detail.nextDate ?? "Varias fechas")
            
            if detail.isInstantConfirmation {
                Spacer()
                
                Rectangle()
                    .fill(DesignColor.divider)
                    .frame(width: 1, height: 50)
                
                Spacer()
                
                quickInfoItem(icon: "bolt.fill", title: "Confirmación", value: "Instantánea", iconColor: DesignColor.primary)
            }
        }
        .padding(Spacing.lg)
        .background(DesignColor.surface)
        .clipShape(RoundedRectangle(cornerRadius: CornerRadius.card))
    }
    
    private func quickInfoItem(icon: String, title: String, value: String, iconColor: Color = DesignColor.primary) -> some View {
        VStack(spacing: Spacing.xs) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundStyle(iconColor)
            Text(title)
                .font(DesignFont.caption)
                .foregroundStyle(DesignColor.textMuted)
            Text(value)
                .font(DesignFont.captionMedium)
                .foregroundStyle(DesignColor.textPrimary)
        }
        .frame(maxWidth: .infinity)
    }
    
    // MARK: - Description Section
    
    private func descriptionSection(detail: ActivityDetail) -> some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            Text("Descripción")
                .font(DesignFont.subtitle)
                .foregroundStyle(DesignColor.textPrimary)
            
            Text(detail.description)
                .font(DesignFont.body)
                .foregroundStyle(DesignColor.textSecondary)
                .lineSpacing(4)
        }
    }
    
    // MARK: - Tags Section
    
    private func tagsSection(tags: [String]) -> some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            Text("Categorías")
                .font(DesignFont.subtitle)
                .foregroundStyle(DesignColor.textPrimary)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: Spacing.sm) {
                    ForEach(tags, id: \.self) { tag in
                        BadgeView(tag, style: .primary)
                    }
                }
            }
        }
    }
    
    // MARK: - Location Section
    
    private func locationSection(detail: ActivityDetail) -> some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            Text("Ubicación")
                .font(DesignFont.subtitle)
                .foregroundStyle(DesignColor.textPrimary)
            
            HStack(spacing: Spacing.md) {
                Image(systemName: "mappin.circle.fill")
                    .font(.system(size: 24))
                    .foregroundStyle(DesignColor.primary)
                
                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    Text(detail.venue)
                        .font(DesignFont.bodyMedium)
                        .foregroundStyle(DesignColor.textPrimary)
                    Text(detail.address)
                        .font(DesignFont.caption)
                        .foregroundStyle(DesignColor.textSecondary)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(DesignColor.textMuted)
            }
            .padding(Spacing.lg)
            .background(DesignColor.surface)
            .clipShape(RoundedRectangle(cornerRadius: CornerRadius.card))
        }
    }
    
    // MARK: - Bottom CTA
    
    private func bottomCTA(detail: ActivityDetail, viewModel: ActivityDetailViewModel) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text("Desde")
                    .font(DesignFont.caption)
                    .foregroundStyle(DesignColor.textMuted)
                Text(detail.price)
                    .font(DesignFont.title)
                    .foregroundStyle(DesignColor.textPrimary)
            }
            
            Spacer()
            
            Button {
                viewModel.startCheckout()
            } label: {
                Text("Comprar")
                    .font(DesignFont.button)
                    .foregroundStyle(DesignColor.textInverse)
                    .padding(.horizontal, Spacing.xxl)
                    .padding(.vertical, Spacing.md)
                    .background(DesignColor.primary)
                    .clipShape(RoundedRectangle(cornerRadius: CornerRadius.button))
            }
        }
        .padding(.horizontal, Spacing.screenHorizontal)
        .padding(.vertical, Spacing.lg)
        .background(
            DesignColor.background
                .shadow(color: DesignColor.cardShadow, radius: 8, y: -4)
        )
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
    var topRoute: AppRoute? { .activityDetail(activityID: "") }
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
    ActivityDetailView(
        viewModel: ActivityDetailViewModel(
            activityID: "genesis_tribute",
            activitiesRepository: PreviewMockActivitiesRepository(),
            router: PreviewMockRouter(),
            userState: .previewState
        )
    )
}
#endif
