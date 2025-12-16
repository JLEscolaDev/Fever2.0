import SwiftUI

public struct EmptyStateView: View {
    public enum Illustration {
        case favorites
        case tickets
        case search
        case error
        case custom(systemName: String)
        
        var systemName: String {
            switch self {
            case .favorites: return "heart.slash"
            case .tickets: return "ticket"
            case .search: return "magnifyingglass"
            case .error: return "exclamationmark.triangle"
            case .custom(let name): return name
            }
        }
    }
    
    private let illustration: Illustration
    private let title: String
    private let message: String?
    private let actionTitle: String?
    private let action: (() -> Void)?
    
    public init(
        illustration: Illustration,
        title: String,
        message: String? = nil,
        actionTitle: String? = nil,
        action: (() -> Void)? = nil
    ) {
        self.illustration = illustration
        self.title = title
        self.message = message
        self.actionTitle = actionTitle
        self.action = action
    }
    
    public var body: some View {
        VStack(spacing: Spacing.xl) {
            // Mascot / Illustration
            ZStack {
                Circle()
                    .fill(DesignColor.primaryMuted)
                    .frame(width: 120, height: 120)
                
                Image(systemName: illustration.systemName)
                    .font(.system(size: 48, weight: .light))
                    .foregroundStyle(DesignColor.primary)
            }
            
            // Text content
            VStack(spacing: Spacing.sm) {
                Text(title)
                    .font(DesignFont.title2)
                    .foregroundStyle(DesignColor.textPrimary)
                    .multilineTextAlignment(.center)
                
                if let message {
                    Text(message)
                        .font(DesignFont.body)
                        .foregroundStyle(DesignColor.textSecondary)
                        .multilineTextAlignment(.center)
                }
            }
            
            // Action button
            if let actionTitle, let action {
                DesignButton(actionTitle, style: .primary, action: action)
                    .frame(maxWidth: 200)
            }
        }
        .padding(Spacing.xxxl)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    VStack {
        EmptyStateView(
            illustration: .favorites,
            title: "¡Aún no tienes favoritos!",
            message: "Empieza a explorar y guarda los que más te gusten",
            actionTitle: "Buscar planes"
        ) {
            print("Search")
        }
    }
    .background(DesignColor.background)
}

