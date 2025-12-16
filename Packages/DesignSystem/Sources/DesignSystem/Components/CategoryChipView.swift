import SwiftUI

public struct CategoryChipView: View {
    private let title: String
    private let icon: String?
    private let isSelected: Bool
    private let action: () -> Void
    
    public init(
        _ title: String,
        icon: String? = nil,
        isSelected: Bool = false,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.icon = icon
        self.isSelected = isSelected
        self.action = action
    }
    
    public var body: some View {
        Button(action: action) {
            HStack(spacing: Spacing.xs) {
                if let icon {
                    Image(systemName: icon)
                        .font(.system(size: 14))
                }
                Text(title)
                    .font(DesignFont.captionMedium)
            }
            .padding(.horizontal, Spacing.md)
            .padding(.vertical, Spacing.sm)
            .background(isSelected ? DesignColor.primary : DesignColor.surface)
            .foregroundStyle(isSelected ? DesignColor.textInverse : DesignColor.textPrimary)
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Horizontal scrolling category bar
public struct CategoryScrollView: View {
    public struct Category: Identifiable, Hashable {
        public let id: String
        public let title: String
        public let icon: String?
        
        public init(id: String = UUID().uuidString, title: String, icon: String? = nil) {
            self.id = id
            self.title = title
            self.icon = icon
        }
    }
    
    private let categories: [Category]
    @Binding private var selectedID: String?
    
    public init(categories: [Category], selectedID: Binding<String?>) {
        self.categories = categories
        self._selectedID = selectedID
    }
    
    public var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: Spacing.sm) {
                ForEach(categories) { category in
                    CategoryChipView(
                        category.title,
                        icon: category.icon,
                        isSelected: selectedID == category.id
                    ) {
                        selectedID = selectedID == category.id ? nil : category.id
                    }
                }
            }
            .padding(.horizontal, Spacing.screenHorizontal)
        }
    }
}

#Preview {
    VStack(alignment: .leading, spacing: Spacing.lg) {
        Text("Categories")
            .font(DesignFont.subtitle)
            .foregroundStyle(DesignColor.textPrimary)
        
        CategoryScrollView(
            categories: [
                .init(title: "Conciertos", icon: "music.note"),
                .init(title: "Candlelight", icon: "flame"),
                .init(title: "Inmersivo", icon: "sparkles"),
                .init(title: "Cine", icon: "film"),
                .init(title: "Restaurantes", icon: "fork.knife"),
            ],
            selectedID: .constant("Conciertos")
        )
    }
    .padding(.vertical)
    .background(DesignColor.background)
}

