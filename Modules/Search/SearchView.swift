import SwiftUI
import DesignSystem
import FeverAPI

struct SearchView: View {
    @State private var model: SearchViewModel
    @State private var selectedCategoryID: String?
    @FocusState private var isSearchFocused: Bool
    private let showsBackButton: Bool

    init(viewModel: SearchViewModel, showsBackButton: Bool = false) {
        _model = State(initialValue: viewModel)
        self.showsBackButton = showsBackButton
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

        VStack(spacing: 0) {
            // Header with search engine and filters
            VStack(spacing: Spacing.lg) {
                // Search bar
                HStack(spacing: Spacing.md) {
                    if showsBackButton {
                        Button {
                            viewModel.goBack()
                        } label: {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 18, weight: .medium))
                                .foregroundStyle(DesignColor.textPrimary)
                        }
                    }
                    
                    SearchBarView(
                        text: $viewModel.query,
                        placeholder: "Buscar eventos",
                        onSubmit: { Task { await viewModel.search() } },
                        focus: $isSearchFocused
                    )
                }
                .padding(.horizontal, Spacing.screenHorizontal)
                
                // filter "Chips"
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: Spacing.sm) {
                        ChipView("Hoy", style: .outlined, isSelected: true) {
                            viewModel.openFilters()
                        }
                        ChipView("Categoría", icon: "chevron.down", style: .outlined) {
                            viewModel.openFilters()
                        }
                        ChipView("Ordenar por", icon: "arrow.up.arrow.down", style: .outlined) {
                            viewModel.openSortOptions()
                        }
                    }
                    .padding(.horizontal, Spacing.screenHorizontal)
                }
                
                // Categoríes
                CategoryScrollView(
                    categories: categories,
                    selectedID: $selectedCategoryID
                )
            }
            .padding(.vertical, Spacing.md)
            .background(DesignColor.background)
            
            Divider()
                .background(DesignColor.divider)
            
            // Results
            resultsContent(viewModel: viewModel)
        }
        .background(DesignColor.background)
        // 100% SwiftUI: ahora el TextField está enlazado al mismo FocusState
        .hideKeyboardOnTap()
        .navigationBarBackButtonHidden(true)
        .onAppear {
            // We always load (if query is empty, it is equivalent to “all”)
            Task { await viewModel.search() }
        }
        .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("FiltersApplied"))) { _ in
            Task { await viewModel.search() }
        }
        .onChange(of: selectedCategoryID) { oldValue, newValue in
            // Al seleccionar categoría, buscamos por esa categoría
            if let categoryID = newValue {
                let category = categories.first { $0.id == categoryID }
                if let categoryTitle = category?.title {
                    viewModel.query = categoryTitle
                    Task { await viewModel.search() }
                }
            } else {
                // By deselecting, we return to “all"
                viewModel.query = ""
                Task { await viewModel.search() }
            }
        }
    }
    
    @ViewBuilder
    private func resultsContent(viewModel: SearchViewModel) -> some View {
        switch viewModel.state {
        case .idle:
            // Sugerencias cuando está idle
            suggestionsView(viewModel: viewModel)
            
        case .loading:
            VStack {
                Spacer()
                ProgressView()
                    .tint(DesignColor.primary)
                Spacer()
            }
            .frame(maxWidth: .infinity)
            
        case let .loaded(activities):
            if activities.isEmpty {
                EmptyStateView(
                    illustration: .search,
                    title: "Sin resultados",
                    message: "No encontramos eventos para tu búsqueda",
                    actionTitle: "Limpiar filtros"
                ) {
                    viewModel.clearFilters()
                }
            } else {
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
                                    tags: activity.tags
                                )
                            ) {
                                viewModel.toggleFavorite(activity)
                            }
                            .onTapGesture {
                                viewModel.openDetail(activity)
                            }
                        }
                    }
                    .padding(Spacing.screenHorizontal)
                    .padding(.top, Spacing.md)
                }
            }
            
        case .empty:
            if viewModel.hasActiveFilters {
                // Solo mostramos "Ver todas las actividades" cuando hay filtros y no hay resultados
                EmptyStateView(
                    illustration: .search,
                    title: "Sin resultados",
                    message: "No encontramos eventos con los filtros aplicados",
                    actionTitle: "Ver todas las actividades"
                ) {
                    viewModel.clearFilters()
                }
            } else {
                // No active filters and no results: empty without action
                EmptyStateView(
                    illustration: .search,
                    title: "Sin resultados",
                    message: "No encontramos eventos para tu búsqueda"
                )
            }
            
        case let .error(error):
            ErrorView(
                title: "Algo salió mal",
                message: error.localizedDescription
            ) {
                Task { await viewModel.search() }
            }
        }
    }
    
    private func suggestionsView(viewModel: SearchViewModel) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.xl) {
                // Búsquedas recientes (si hay)
                if !viewModel.recentSearches.isEmpty {
                    VStack(alignment: .leading, spacing: Spacing.md) {
                        HStack {
                            Text("Búsquedas recientes")
                                .font(DesignFont.subtitle)
                                .foregroundStyle(DesignColor.textPrimary)
                            Spacer()
                            Button("Borrar") {
                                viewModel.clearRecentSearches()
                            }
                            .font(DesignFont.caption)
                            .foregroundStyle(DesignColor.primary)
                        }
                        
                        ForEach(viewModel.recentSearches, id: \.self) { search in
                            Button {
                                Task { await viewModel.selectSuggestion(search) }
                            } label: {
                                HStack {
                                    Image(systemName: "clock")
                                        .foregroundStyle(DesignColor.textMuted)
                                    Text(search)
                                        .font(DesignFont.body)
                                        .foregroundStyle(DesignColor.textPrimary)
                                    Spacer()
                                }
                            }
                        }
                    }
                }
                
                // Sugerencias
                VStack(alignment: .leading, spacing: Spacing.md) {
                    Text("Sugerencias populares")
                        .font(DesignFont.subtitle)
                        .foregroundStyle(DesignColor.textPrimary)
                    
                    FlowLayout(spacing: Spacing.sm) {
                        ForEach(viewModel.suggestions, id: \.self) { suggestion in
                            ChipView(suggestion, style: .toggle, isSelected: false) {
                                Task { await viewModel.selectSuggestion(suggestion) }
                            }
                        }
                    }
                }
            }
            .padding(Spacing.screenHorizontal)
            .padding(.top, Spacing.lg)
        }
    }
}

// MARK: - Flow Layout

struct FlowLayout: Layout {
    var spacing: CGFloat = 8
    
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = arrangeSubviews(proposal: proposal, subviews: subviews)
        return result.size
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = arrangeSubviews(proposal: proposal, subviews: subviews)
        for (index, frame) in result.frames.enumerated() {
            subviews[index].place(at: CGPoint(x: bounds.minX + frame.minX, y: bounds.minY + frame.minY), proposal: .init(frame.size))
        }
    }
    
    private func arrangeSubviews(proposal: ProposedViewSize, subviews: Subviews) -> (size: CGSize, frames: [CGRect]) {
        let maxWidth = proposal.width ?? .infinity
        var frames: [CGRect] = []
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > maxWidth && x > 0 {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            frames.append(CGRect(x: x, y: y, width: size.width, height: size.height))
            rowHeight = max(rowHeight, size.height)
            x += size.width + spacing
        }
        
        return (CGSize(width: maxWidth, height: y + rowHeight), frames)
    }
}
