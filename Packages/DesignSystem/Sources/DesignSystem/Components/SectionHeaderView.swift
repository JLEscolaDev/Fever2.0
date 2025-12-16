import SwiftUI

public struct SectionHeaderView: View {
    private let title: String
    private let actionTitle: String?
    private let action: (() -> Void)?
    
    public init(
        _ title: String,
        actionTitle: String? = nil,
        action: (() -> Void)? = nil
    ) {
        self.title = title
        self.actionTitle = actionTitle
        self.action = action
    }
    
    public var body: some View {
        HStack {
            Text(title)
                .font(DesignFont.title2)
                .foregroundStyle(DesignColor.textPrimary)
            
            Spacer()
            
            if let actionTitle, let action {
                Button(action: action) {
                    HStack(spacing: Spacing.xxs) {
                        Text(actionTitle)
                        Image(systemName: "chevron.right")
                            .font(.system(size: 12, weight: .semibold))
                    }
                    .font(DesignFont.captionMedium)
                    .foregroundStyle(DesignColor.primary)
                }
            }
        }
        .padding(.horizontal, Spacing.screenHorizontal)
    }
}

#Preview {
    VStack(spacing: Spacing.xl) {
        SectionHeaderView("Top 5 en Zaragoza")
        SectionHeaderView("Cerca de ti", actionTitle: "Ver todo") {
            print("See all")
        }
    }
    .padding(.vertical)
    .background(DesignColor.background)
}

