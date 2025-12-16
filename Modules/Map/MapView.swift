import SwiftUI
import MapKit
import DesignSystem
import CoreLocation
import FeverAPI

struct MapView: View {
    @State private var model: MapViewModel
    @State private var mapPosition: MapCameraPosition
    @State private var currentSpan: MKCoordinateSpan
    private let recenterDuration: TimeInterval = 0.2
    @State private var selectedActivityID: Activity.ID?
    @State private var activityDetent: PresentationDetent = .height(176)
    @State private var showActivitySheet = false
    @State private var showFilters = false
    @State private var filtersDetent: PresentationDetent = .height(220)
    @State private var initialFilterSection: FiltersViewModel.Section?

    init(viewModel: MapViewModel) {
        let initialCenter = CLLocationCoordinate2D(latitude: 41.6488, longitude: -0.8891)
        let initialSpan = MKCoordinateSpan(latitudeDelta: 0.08, longitudeDelta: 0.08)
        let initialRegion = MKCoordinateRegion(center: initialCenter, span: initialSpan)

        _model = State(initialValue: viewModel)
        _mapPosition = State(initialValue: .region(initialRegion))
        _currentSpan = State(initialValue: initialSpan)
    }

    var body: some View {
        @Bindable var viewModel = model

        ZStack(alignment: .bottom) {
            // Map
            mapView(viewModel: viewModel)
                .ignoresSafeArea()
            
            // Header
            VStack {
                HStack {
                    Button {
                        viewModel.goBack()
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundStyle(DesignColor.textPrimary)
                            .padding(12)
                            .background(DesignColor.backgroundSecondary)
                            .clipShape(Circle())
                    }
                    
                    Spacer()
                    
                    // Filter chips (toggle style for better contrast)
                    HStack(spacing: Spacing.sm) {
                        ChipView("Fecha", style: .toggle) {
                            initialFilterSection = .date
                            filtersDetent = .medium
                            showActivitySheet = false
                            showFilters = true
                        }
                        ChipView("Categoría", icon: "chevron.down", style: .toggle) {
                            initialFilterSection = .category
                            filtersDetent = .height(220)
                            showActivitySheet = false
                            showFilters = true
                        }
                        ChipView("Ordenar por", icon: "arrow.up.arrow.down", style: .toggle) {
                            initialFilterSection = .sort
                            filtersDetent = .medium
                            showActivitySheet = false
                            showFilters = true
                        }
                    }
                }
                .padding(.horizontal, Spacing.screenHorizontal)
//                .padding(.top, 8)
                
                Spacer()
            }
        }
        .sheet(isPresented: $showActivitySheet) {
            activitySheet(viewModel: viewModel)
                .presentationDetents(
                    [
                        .height(176),
                        .medium
                    ],
                    selection: $activityDetent
                )
                .presentationDragIndicator(.visible)
                .presentationContentInteraction(.scrolls)
                .presentationBackgroundInteraction(
                    .enabled(upThrough: .height(176))
                )
                .presentationCornerRadius(60)
                .presentationBackground(.ultraThinMaterial)
                .interactiveDismissDisabled(true)
        }
        .background(DesignColor.background)
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .tabBar)
        .sheet(isPresented: $showFilters) {
            FiltersView(
                viewModel: FiltersViewModel(
                    userState: viewModel.userState,
                    router: viewModel.router,
                    initialSection: initialFilterSection
                )
            )
            .presentationDetents(
                [
                    .height(750),
                    .medium,
                    .fraction(0.75),
                    .large
                ],
                selection: $filtersDetent
            )
            .presentationDragIndicator(.visible)
            .presentationContentInteraction(.scrolls)
            .presentationBackgroundInteraction(
                .enabled(upThrough: .height(220))
            )
            .presentationCornerRadius(24)
            .presentationBackground(.ultraThinMaterial)
        }
        .task {
            await viewModel.load()
            guard viewModel.router.isCurrentTabAtRoot else { return }

            if !viewModel.activities.isEmpty {
                showFilters = false
                showActivitySheet = true

                if selectedActivityID == nil,
                   let first = sortedByDistance(viewModel.activities).first {
                    selectedActivityID = first.id
                }
            }
        }
        .onChange(of: viewModel.activities) { _, newValue in
            showFilters = false
            guard viewModel.router.isCurrentTabAtRoot else { return }

            if !newValue.isEmpty {
                showActivitySheet = true
            }
            if selectedActivity(in: sortedByDistance(newValue)) == nil, let first = sortedByDistance(newValue).first {
                selectedActivityID = first.id
            }
        }.navigationBarHidden(true)
        .onAppear {
            print("ON APPEAR")
            showFilters = false
            guard viewModel.router.isCurrentTabAtRoot else { return }

            if !viewModel.activities.isEmpty {
                showActivitySheet = true
            }
        }
        .onDisappear {
            showActivitySheet = false
            showFilters = false
        }
        .onReceive(NotificationCenter.default.publisher(for: AppRouter.tabDidChangeNotification)) { _ in
            // Al cambiar de tab, ocultar sheet; conservar bandera para no auto-reabrir.
            showActivitySheet = false
        }
    }
    
    
    private func mapView(viewModel: MapViewModel) -> some View {
        let items = sortedByDistance(viewModel.activities)

        return Map(position: $mapPosition, interactionModes: .all) {
            ForEach(items) { activity in
                Annotation("", coordinate: activity.coordinate) {
                    Button {
                        select(activity)
                    } label: {
                        let isSelected = selectedActivityID == activity.id
                        ZStack {
                            Circle()
                                .fill(DesignColor.background)
                                .frame(
                                    width: isSelected ? 40 : 32,
                                    height: isSelected ? 40 : 32
                                )
                            Image(systemName: "mappin.circle.fill")
                                .font(.system(size: isSelected ? 38 : 30))
                                .foregroundStyle(
                                    isSelected
                                        ? DesignColor.primary
                                        : DesignColor.textSecondary
                                )
                        }
                        .shadow(radius: isSelected ? 6 : 2)
                    }
                }
            }
        }
        .onMapCameraChange(frequency: .continuous) { (context: MapCameraUpdateContext) in
            // Persist the user zoom so programmatic recenters keep the current zoom level.
            currentSpan = context.region.span
        }
    }
    
    private func select(_ activity: Activity) {
        selectedActivityID = activity.id
        showFilters = false
        showActivitySheet = true
        activityDetent = .height(176)

        withAnimation(.easeInOut(duration: recenterDuration)) {
            mapPosition = .region(
                MKCoordinateRegion(
                    center: activity.coordinate,
                    span: currentSpan
                )
            )
        }
    }
    
    private func selectedActivity(in activities: [Activity]) -> Activity? {
        guard let id = selectedActivityID else { return activities.first }
        return activities.first(where: { $0.id == id }) ?? activities.first
    }
    
    private func sortedByDistance(_ activities: [Activity]) -> [Activity] {
        let reference = CLLocation(latitude: 41.6488, longitude: -0.8891)
        return activities.sorted {
            let d0 = CLLocation(latitude: $0.coordinate.latitude, longitude: $0.coordinate.longitude).distance(from: reference)
            let d1 = CLLocation(latitude: $1.coordinate.latitude, longitude: $1.coordinate.longitude).distance(from: reference)
            return d0 < d1
        }
    }
    
    private func activitySheet(viewModel: MapViewModel) -> some View {
        let activities = sortedByDistance(viewModel.activities)
        let selected = selectedActivity(in: activities)

        return ScrollViewReader { proxy in
            VStack(spacing: 0) {
                if activityDetent == .medium {
                    // List mode
                    List {
                        ForEach(activities) { activity in
                            let isSelected = selectedActivityID == activity.id
                            VStack(alignment: .leading, spacing: Spacing.xs) {
                                Text(activity.title)
                                    .font(DesignFont.bodyMedium)
                                    .foregroundStyle(DesignColor.textPrimary)
                                    .lineLimit(1)
                                Text(activity.venue)
                                    .font(DesignFont.caption)
                                    .foregroundStyle(DesignColor.textMuted)
                                    .lineLimit(1)
                            }
                            .padding(.vertical, Spacing.sm)
                            .listRowBackground(isSelected ? DesignColor.surface : DesignColor.background)
                            .id(activity.id)
                            .onTapGesture {
                                select(activity)
                            }
                        }
                    }
                    .listStyle(.plain)
                    .onAppear {
                        guard let id = selected?.id else { return }
        // Make the selected cell the first visible one
        DispatchQueue.main.async {
            proxy.scrollTo(id, anchor: .top)
        }
                    }
                    .onChange(of: selectedActivityID) { _, newValue in
                        guard let id = newValue else { return }
                        DispatchQueue.main.async {
                            proxy.scrollTo(id, anchor: .top)
                        }
                    }

                } else {
                    // Collapsed preview mode
                    if let activity = selected {
                        activityPreviewCard(activity: activity, viewModel: viewModel)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                activityDetent = .medium
                            }
                    } else {
                        // Empty state (should be rare)
                        VStack(spacing: Spacing.sm) {
                            Text("No hay actividades disponibles")
                                .font(DesignFont.bodyMedium)
                                .foregroundStyle(DesignColor.textMuted)
                        }
                        .padding(.vertical, Spacing.lg)
                    }
                }
            }
            .background(DesignColor.background)
            .padding(.top, Spacing.xxl)
        }
    }

    private func activityPreviewCard(activity: Activity, viewModel: MapViewModel) -> some View {
        VStack(spacing: 0) {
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
                    tags: activity.tags
                )
            ) {
                viewModel.toggleFavorite(activity)
            }
            .onTapGesture {
                showActivitySheet = false
                showFilters = false
                viewModel.openActivity(activity)
            }

            DesignButton("Ver \(viewModel.activities.count) experiencias", style: .primary) {
                viewModel.openSearch()
            }
            .padding(.horizontal, Spacing.screenHorizontal)
            .padding(.bottom, Spacing.lg)
            .padding(.top, Spacing.sm)
        }
        .padding(.bottom, 12) // Extra breathing room above tab bar / home indicator
        .background(DesignColor.background)
    }
}

// Extension to add coordinate to Activity
extension Activity {
    var coordinate: CLLocationCoordinate2D {
        // Mock coordinates - in real app, these would come from the API
        let coordinates: [String: CLLocationCoordinate2D] = [
            "genesis_tribute": CLLocationCoordinate2D(latitude: 41.6561, longitude: -0.8773),
            "jazz_room": CLLocationCoordinate2D(latitude: 41.6512, longitude: -0.8887),
            "candlelight_coldplay": CLLocationCoordinate2D(latitude: 41.6564, longitude: -0.8756),
            "candlelight_vivaldi": CLLocationCoordinate2D(latitude: 41.6534, longitude: -0.8812),
            "el_kanka": CLLocationCoordinate2D(latitude: 41.6501, longitude: -0.8845),
            "immersive_van_gogh": CLLocationCoordinate2D(latitude: 41.6523, longitude: -0.8867),
            "comedy_night": CLLocationCoordinate2D(latitude: 41.6545, longitude: -0.8823),
            "wine_tasting": CLLocationCoordinate2D(latitude: 41.6556, longitude: -0.8798),
        ]
        return coordinates[id] ?? CLLocationCoordinate2D(latitude: 41.6488, longitude: -0.8891)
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
    MapView(
        viewModel: MapViewModel(
            activitiesRepository: PreviewMockActivitiesRepository(),
            router: PreviewMockRouter(),
            userState: .previewState
        )
    )
}
#endif
