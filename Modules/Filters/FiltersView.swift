import SwiftUI
import DesignSystem

struct FiltersView: View {
    @State private var model: FiltersViewModel
    @State private var scrollProxy: ScrollViewProxy?

    init(viewModel: FiltersViewModel) {
        _model = State(initialValue: viewModel)
    }

    var body: some View {
        @Bindable var viewModel = model

        VStack(spacing: 0) {
            // Header
            HStack {
                Button {
                    viewModel.dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(DesignColor.textPrimary)
                }
                
                Spacer()
                
                Text("Filtros")
                    .font(DesignFont.title2)
                    .foregroundStyle(DesignColor.textPrimary)
                
                Spacer()
                
                Button("Limpiar") {
                    viewModel.reset()
                }
                .font(DesignFont.body)
                .foregroundStyle(DesignColor.primary)
            }
            .padding(.horizontal, Spacing.screenHorizontal)
            .padding(.vertical, Spacing.lg)
            
            Divider().background(DesignColor.divider)
            
            // Content
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(spacing: Spacing.xl) {
                        // Date section
                        dateSection(viewModel: viewModel)
                            .id(FiltersViewModel.Section.date)
                        
                        Divider().background(DesignColor.divider)
                        
                        // Category section
                        categorySection(viewModel: viewModel)
                            .id(FiltersViewModel.Section.category)
                        
                        Divider().background(DesignColor.divider)
                        
                        // Sort section
                        sortSection(viewModel: viewModel)
                            .id(FiltersViewModel.Section.sort)
                    }
                    .padding(.vertical, Spacing.lg)
                }
                .onAppear {
                    scrollProxy = proxy
                    if let target = viewModel.initialSection {
                        withAnimation {
                            proxy.scrollTo(target, anchor: .top)
                        }
                    }
                }
            }
            
            // Apply button
            VStack {
                DesignButton("Aplicar", style: .primary) {
                    viewModel.apply()
                }
            }
            .padding(Spacing.screenHorizontal)
            .background(DesignColor.background)
        }
        .background(DesignColor.background)
    }
    
    // MARK: - Date Section
    
    private func dateSection(viewModel: FiltersViewModel) -> some View {
        VStack(alignment: .leading, spacing: Spacing.lg) {
            Text("Fecha")
                .font(DesignFont.subtitle)
                .foregroundStyle(DesignColor.textPrimary)
                .padding(.horizontal, Spacing.screenHorizontal)
            
            // Quick date options
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: Spacing.sm) {
                    ForEach(viewModel.dateOptions) { option in
                        ChipView(
                            option.title,
                            style: .toggle,
                            isSelected: viewModel.selectedDateOption == option
                        ) {
                            viewModel.selectedDateOption = option
                        }
                    }
                }
                .padding(.horizontal, Spacing.screenHorizontal)
            }
            
            // Calendar grid
            calendarView(viewModel: viewModel)
        }
    }
    
    private func calendarView(viewModel: FiltersViewModel) -> some View {
        VStack(spacing: Spacing.md) {
            // Month header
            HStack {
                Button {
                    viewModel.previousMonth()
                } label: {
                    Image(systemName: "chevron.left")
                        .foregroundStyle(DesignColor.textSecondary)
                }
                
                Spacer()
                
                Text(viewModel.currentMonthYear)
                    .font(DesignFont.bodyMedium)
                    .foregroundStyle(DesignColor.textPrimary)
                
                Spacer()
                
                Button {
                    viewModel.nextMonth()
                } label: {
                    Image(systemName: "chevron.right")
                        .foregroundStyle(DesignColor.textSecondary)
                }
            }
            .padding(.horizontal, Spacing.screenHorizontal)
            
            // Weekday headers
            HStack(spacing: 0) {
                ForEach(["L", "M", "X", "J", "V", "S", "D"], id: \.self) { day in
                    Text(day)
                        .font(DesignFont.caption)
                        .foregroundStyle(DesignColor.textMuted)
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(.horizontal, Spacing.screenHorizontal)
            
            // Days grid
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: Spacing.sm) {
                ForEach(viewModel.calendarDays, id: \.self) { day in
                    if let day {
                        Button {
                            viewModel.selectDate(day)
                        } label: {
                            Text("\(day)")
                                .font(DesignFont.body)
                                .foregroundStyle(
                                    viewModel.isDateSelected(day) ? DesignColor.textInverse : DesignColor.textPrimary
                                )
                                .frame(width: 36, height: 36)
                                .background(
                                    viewModel.isDateSelected(day) ? DesignColor.primary : Color.clear
                                )
                                .clipShape(Circle())
                        }
                    } else {
                        Color.clear
                            .frame(width: 36, height: 36)
                    }
                }
            }
            .padding(.horizontal, Spacing.screenHorizontal)
        }
    }
    
    // MARK: - Category Section
    
    private func categorySection(viewModel: FiltersViewModel) -> some View {
        VStack(alignment: .leading, spacing: Spacing.lg) {
            HStack {
                Text("Categoría")
                    .font(DesignFont.subtitle)
                    .foregroundStyle(DesignColor.textPrimary)
                
                Spacer()
                
                Image(systemName: "chevron.down")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(DesignColor.textMuted)
            }
            .padding(.horizontal, Spacing.screenHorizontal)
            
            // Category list
            VStack(spacing: 0) {
                ForEach(viewModel.availableCategories) { category in
                    Button {
                        viewModel.toggleCategory(category)
                    } label: {
                        HStack {
                            if let icon = category.icon {
                                Image(systemName: icon)
                                    .font(.system(size: 16))
                                    .foregroundStyle(DesignColor.primary)
                                    .frame(width: 24)
                            }
                            
                            Text(category.title)
                                .font(DesignFont.body)
                                .foregroundStyle(DesignColor.textPrimary)
                            
                            Spacer()
                            
                            if viewModel.selectedCategories.contains(category) {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundStyle(DesignColor.primary)
                            }
                        }
                        .padding(.vertical, Spacing.md)
                        .padding(.horizontal, Spacing.screenHorizontal)
                    }
                    
                    if category != viewModel.availableCategories.last {
                        Divider()
                            .background(DesignColor.divider)
                            .padding(.leading, Spacing.screenHorizontal + 40)
                    }
                }
            }
            .background(DesignColor.surface)
            .clipShape(RoundedRectangle(cornerRadius: CornerRadius.md))
            .padding(.horizontal, Spacing.screenHorizontal)
        }
    }
    
    // MARK: - Sort Section
    private func sortSection(viewModel: FiltersViewModel) -> some View {
        VStack(alignment: .leading, spacing: Spacing.lg) {
            Text("Ordenar por")
                .font(DesignFont.subtitle)
                .foregroundStyle(DesignColor.textPrimary)
                .padding(.horizontal, Spacing.screenHorizontal)
            
            VStack(spacing: 0) {
                ForEach(viewModel.sortOptions) { option in
                    Button {
                        viewModel.selectedSort = option
                    } label: {
                        HStack {
                            Text(option.title)
                                .font(DesignFont.body)
                                .foregroundStyle(DesignColor.textPrimary)
                            Spacer()
                            if viewModel.selectedSort == option {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(DesignColor.primary)
                            }
                        }
                        .padding(.vertical, Spacing.md)
                        .padding(.horizontal, Spacing.screenHorizontal)
                    }
                    
                    if option != viewModel.sortOptions.last {
                        Divider()
                            .background(DesignColor.divider)
                            .padding(.leading, Spacing.screenHorizontal)
                    }
                }
            }
            .background(DesignColor.surface)
            .clipShape(RoundedRectangle(cornerRadius: CornerRadius.md))
            .padding(.horizontal, Spacing.screenHorizontal)
        }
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
    var topRoute: AppRoute? { .filters }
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
    FiltersView(
        viewModel: FiltersViewModel(
            userState: .previewState,
            router: PreviewMockRouter()
        )
    )
}
#endif
