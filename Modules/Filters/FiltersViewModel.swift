import Foundation
import Observation

@MainActor
@Observable final class FiltersViewModel {
    enum Section: Hashable {
        case date
        case category
        case sort
    }
    
    struct DateOption: Identifiable, Hashable {
        let id: String
        let title: String
    }
    
    struct Category: Identifiable, Hashable {
        let id: String
        let title: String
        let icon: String?
    }

    let dateOptions: [DateOption] = [
        DateOption(id: "today", title: "Hoy"),
        DateOption(id: "tomorrow", title: "Mañana"),
        DateOption(id: "weekend", title: "Este fin de semana"),
        DateOption(id: "week", title: "Esta semana")
    ]
    
    let availableCategories: [Category] = [
        Category(id: "blackfriday", title: "Black Friday 2025", icon: "tag.fill"),
        Category(id: "experimental", title: "Obra expresionista", icon: "paintpalette"),
        Category(id: "humor", title: "Cómicos de humor", icon: "face.smiling"),
        Category(id: "techno", title: "Techno Raves", icon: "speaker.wave.3"),
        Category(id: "candlelight", title: "Candlelight", icon: "flame"),
        Category(id: "immersive", title: "Experiencias e Inmersivas", icon: "sparkles"),
        Category(id: "comedy", title: "Espectáculos", icon: "theatermasks"),
    ]

    private let userState: UserState
    private let router: Routing
    let initialSection: Section?

    var selectedDateOption: DateOption?
    var selectedDate: Int?
    var selectedCategories: Set<Category> = []
    var currentMonth: Date = Date()
    var selectedSort: SortOption?
    
    struct SortOption: Identifiable, Hashable {
        let id: String
        let title: String
    }
    
    let sortOptions: [SortOption] = [
        .init(id: "popularity", title: "Popularidad"),
        .init(id: "price_low_high", title: "Precio (de más bajo a más alto)"),
        .init(id: "rating", title: "Valoración (de 5 a 0)"),
        .init(id: "distance", title: "Distancia"),
        .init(id: "next_date", title: "Próxima fecha")
    ]
    
    var currentMonthYear: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        formatter.locale = Locale(identifier: "es_ES")
        return formatter.string(from: currentMonth).capitalized
    }
    
    var calendarDays: [Int?] {
        let calendar = Calendar.current
        let range = calendar.range(of: .day, in: .month, for: currentMonth)!
        let firstWeekday = calendar.component(.weekday, from: calendar.date(from: calendar.dateComponents([.year, .month], from: currentMonth))!)
        
        // Adjust for Monday start (weekday 1 = Sunday in Calendar)
        let offset = (firstWeekday + 5) % 7
        
        var days: [Int?] = Array(repeating: nil, count: offset)
        days.append(contentsOf: range.map { Optional($0) })
        
        // Pad to complete weeks
        while days.count % 7 != 0 {
            days.append(nil)
        }
        
        return days
    }

    init(userState: UserState, router: Routing, initialSection: Section? = nil) {
        self.userState = userState
        self.router = router
        self.initialSection = initialSection
        
        // Load saved filters
        if let categoryID = userState.lastUsedFilters["category"] {
            if let category = availableCategories.first(where: { $0.id == categoryID }) {
                selectedCategories.insert(category)
            }
        }
        if let sortID = userState.lastUsedFilters["sort"] {
            selectedSort = sortOptions.first(where: { $0.id == sortID })
        }
    }

    func apply() {
        var filters: [String: String] = [:]
        
        if let dateOption = selectedDateOption {
            filters["date"] = dateOption.id
        }
        
        if let selectedDate {
            filters["day"] = "\(selectedDate)"
        }
        
        if let category = selectedCategories.first {
            filters["category"] = category.id
        }
        
        if let sort = selectedSort {
            filters["sort"] = sort.id
        }
        
        userState.lastUsedFilters = filters
        router.dismissSheet()
        
        // Post notification to reload activities
        NotificationCenter.default.post(name: NSNotification.Name("FiltersApplied"), object: nil)
    }

    func reset() {
        selectedDateOption = nil
        selectedDate = nil
        selectedCategories.removeAll()
    }
    
    func dismiss() {
        router.dismissSheet()
    }
    
    func previousMonth() {
        let calendar = Calendar.current
        currentMonth = calendar.date(byAdding: .month, value: -1, to: currentMonth) ?? currentMonth
    }
    
    func nextMonth() {
        let calendar = Calendar.current
        currentMonth = calendar.date(byAdding: .month, value: 1, to: currentMonth) ?? currentMonth
    }
    
    func selectDate(_ day: Int) {
        selectedDate = day
        selectedDateOption = nil
    }
    
    func isDateSelected(_ day: Int) -> Bool {
        selectedDate == day
    }
    
    func toggleCategory(_ category: Category) {
        if selectedCategories.contains(category) {
            selectedCategories.remove(category)
        } else {
            selectedCategories.insert(category)
        }
    }
}
