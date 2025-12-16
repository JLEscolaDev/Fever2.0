import SwiftUI

public struct BadgeView: View {
    public enum Style {
        case primary
        case secondary
        case success
        case warning
        case error
    }
    
    private let text: String
    private let icon: String?
    private let style: Style
    
    public init(_ text: String, icon: String? = nil, style: Style = .primary) {
        self.text = text
        self.icon = icon
        self.style = style
    }
    
    // Legacy initializer
    public init(text: String) {
        self.text = text
        self.icon = nil
        self.style = .primary
    }
    
    public var body: some View {
        HStack(spacing: Spacing.xxs) {
            if let icon {
                Image(systemName: icon)
                    .font(.system(size: 10, weight: .medium))
            }
            Text(text)
                .font(DesignFont.caption)
        }
        .padding(.horizontal, Spacing.sm)
        .padding(.vertical, Spacing.xs)
        .background(backgroundColor)
        .foregroundStyle(foregroundColor)
        .clipShape(Capsule())
    }
    
    private var backgroundColor: Color {
        switch style {
        case .primary:
            return DesignColor.primaryMuted
        case .secondary:
            return DesignColor.surface
        case .success:
            return DesignColor.success.opacity(0.15)
        case .warning:
            return DesignColor.warning.opacity(0.15)
        case .error:
            return DesignColor.error.opacity(0.15)
        }
    }
    
    private var foregroundColor: Color {
        switch style {
        case .primary:
            return DesignColor.primary
        case .secondary:
            return DesignColor.textSecondary
        case .success:
            return DesignColor.success
        case .warning:
            return DesignColor.warning
        case .error:
            return DesignColor.error
        }
    }
}

#Preview {
    HStack(spacing: Spacing.sm) {
        BadgeView("Trending", icon: "flame.fill", style: .primary)
        BadgeView("New", style: .success)
        BadgeView("Sold out", style: .error)
    }
    .padding()
    .background(DesignColor.background)
}
