import SwiftUI

public struct DesignButton: View {
    public enum Style {
        case primary
        case secondary
        case outline
        case ghost
        case destructive
    }
    
    public enum Size {
        case small
        case medium
        case large
        
        var verticalPadding: CGFloat {
            switch self {
            case .small: return Spacing.sm
            case .medium: return Spacing.md
            case .large: return Spacing.lg
            }
        }
        
        var font: Font {
            switch self {
            case .small: return DesignFont.buttonSmall
            case .medium, .large: return DesignFont.button
            }
        }
    }
    
    private let title: String
    private let icon: String?
    private let style: Style
    private let size: Size
    private let isFullWidth: Bool
    private let isLoading: Bool
    private let action: () -> Void
    
    public init(
        _ title: String,
        icon: String? = nil,
        style: Style = .primary,
        size: Size = .medium,
        isFullWidth: Bool = true,
        isLoading: Bool = false,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.icon = icon
        self.style = style
        self.size = size
        self.isFullWidth = isFullWidth
        self.isLoading = isLoading
        self.action = action
    }
    
    public var body: some View {
        Button(action: action) {
            HStack(spacing: Spacing.sm) {
                if isLoading {
                    ProgressView()
                        .tint(foregroundColor)
                } else {
                    if let icon {
                        Image(systemName: icon)
                            .font(.system(size: 14, weight: .semibold))
                    }
                    Text(title)
                        .font(size.font)
                }
            }
            .padding(.vertical, size.verticalPadding)
            .padding(.horizontal, Spacing.xl)
            .frame(maxWidth: isFullWidth ? .infinity : nil)
            .background(backgroundColor)
            .foregroundStyle(foregroundColor)
            .clipShape(RoundedRectangle(cornerRadius: CornerRadius.button))
            .overlay(
                RoundedRectangle(cornerRadius: CornerRadius.button)
                    .stroke(borderColor, lineWidth: style == .outline ? 1.5 : 0)
            )
        }
        .buttonStyle(.plain)
        .disabled(isLoading)
        .accessibilityLabel(title)
    }
    
    private var backgroundColor: Color {
        switch style {
        case .primary:
            return DesignColor.primary
        case .secondary:
            return DesignColor.surface
        case .outline, .ghost:
            return .clear
        case .destructive:
            return DesignColor.error
        }
    }
    
    private var foregroundColor: Color {
        switch style {
        case .primary:
            return DesignColor.textInverse
        case .secondary:
            return DesignColor.textPrimary
        case .outline:
            return DesignColor.primary
        case .ghost:
            return DesignColor.textSecondary
        case .destructive:
            return .white
        }
    }
    
    private var borderColor: Color {
        switch style {
        case .outline:
            return DesignColor.primary
        default:
            return .clear
        }
    }
}

#Preview {
    VStack(spacing: Spacing.lg) {
        DesignButton("Buscar planes", icon: "magnifyingglass", style: .primary) {}
        DesignButton("Aplicar", style: .primary) {}
        DesignButton("Cancelar", style: .secondary) {}
        DesignButton("Ver más", style: .outline) {}
        DesignButton("Cerrar sesión", style: .destructive) {}
        DesignButton("Loading...", isLoading: true) {}
    }
    .padding()
    .background(DesignColor.background)
}
