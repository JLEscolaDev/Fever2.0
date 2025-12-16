import SwiftUI

public struct FloatingButton: View {
    private let title: String?
    private let icon: String
    private let action: () -> Void
    
    public init(_ title: String?, icon: String, action: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.action = action
    }
    
    public var body: some View {
        Button(action: action) {
            HStack(spacing: Spacing.sm) {
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .semibold))
                if let title {
                    Text(title)
                        .font(DesignFont.buttonSmall)
                }
            }
            .foregroundStyle(DesignColor.textPrimary)
            .padding(.horizontal, Spacing.lg)
            .padding(.vertical, Spacing.sm)
            .background(.ultraThinMaterial)
            .clipShape(Capsule())
            .shadow(color: DesignColor.cardShadow, radius: 8, y: 4)
        }
    }
}

#Preview {
    ZStack {
        DesignColor.background.ignoresSafeArea()
        
        VStack {
            Spacer()
            FloatingButton("Mapa", icon: "map") {
                print("Open map")
            }
            .padding(.bottom, 100)
        }
    }
}

