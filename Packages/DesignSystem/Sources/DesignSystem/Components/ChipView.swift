import SwiftUI

public struct ChipView: View {
    public enum Style {
        case filled
        case outlined
        case toggle
    }
    
    private let title: String
    private let icon: String?
    private let style: Style
    private let isSelected: Bool
    private let action: (() -> Void)?
    
    public init(
        _ title: String,
        icon: String? = nil,
        style: Style = .outlined,
        isSelected: Bool = false,
        action: (() -> Void)? = nil
    ) {
        self.title = title
        self.icon = icon
        self.style = style
        self.isSelected = isSelected
        self.action = action
    }
    
    public var body: some View {
        Button {
            action?()
        } label: {
            HStack(spacing: Spacing.xs) {
                if let icon {
                    Image(systemName: icon)
                        .font(.system(size: 12, weight: .medium))
                }
                Text(title)
                    .font(DesignFont.captionMedium)
            }
            .padding(.horizontal, Spacing.md)
            .padding(.vertical, Spacing.sm)
            .background(backgroundColor)
            .foregroundStyle(foregroundColor)
            .clipShape(Capsule())
            .overlay(
                Capsule()
                    .stroke(borderColor, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
    
    private var backgroundColor: Color {
        switch style {
        case .filled:
            return DesignColor.primary
        case .outlined:
            return isSelected ? DesignColor.primaryMuted : .clear
        case .toggle:
            return isSelected ? DesignColor.primary : DesignColor.surface
        }
    }
    
    private var foregroundColor: Color {
        switch style {
        case .filled:
            return DesignColor.textInverse
        case .outlined:
            return isSelected ? DesignColor.primary : DesignColor.textSecondary
        case .toggle:
            return isSelected ? DesignColor.textInverse : DesignColor.textSecondary
        }
    }
    
    private var borderColor: Color {
        switch style {
        case .filled:
            return .clear
        case .outlined:
            return isSelected ? DesignColor.primary : DesignColor.divider
        case .toggle:
            return .clear
        }
    }
}

#Preview {
    HStack {
        ChipView("Hoy", style: .outlined, isSelected: true)
        ChipView("Categoría", icon: "chevron.down", style: .outlined)
        ChipView("Ordenar por", style: .outlined)
    }
    .padding()
    .background(DesignColor.background)
}

