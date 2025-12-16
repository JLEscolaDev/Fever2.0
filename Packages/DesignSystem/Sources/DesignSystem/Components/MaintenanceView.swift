import SwiftUI

public struct MaintenanceView: View {
    private let title: String
    private let message: String

    public init(
        title: String? = nil,
        message: String? = nil
    ) {
        self.title = title ?? Localized.string("maintenance.title")
        self.message = message ?? Localized.string("maintenance.message")
    }

    public var body: some View {
        VStack(spacing: Spacing.lg) {
            Image(systemName: "wrench.and.screwdriver.fill")
                .font(.system(size: 64))
                .foregroundStyle(DesignColor.primary)
            Text(title)
                .font(DesignFont.title)
                .multilineTextAlignment(.center)
            Text(message)
                .font(DesignFont.body)
                .multilineTextAlignment(.center)
                .foregroundStyle(DesignColor.textMuted)
                .padding(.horizontal)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(DesignColor.background)
    }
}

private enum Localized {
    static func string(_ key: String) -> String {
        NSLocalizedString(key, bundle: .main, comment: "")
    }
}

