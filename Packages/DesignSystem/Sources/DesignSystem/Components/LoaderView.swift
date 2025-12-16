import SwiftUI

public struct LoaderView: View {
    private let message: String

    public init(message: String? = nil) {
        self.message = message ?? Localized.string("loading")
    }

    public var body: some View {
        VStack(spacing: Spacing.md) {
            ProgressView()
            Text(message)
                .font(DesignFont.body)
                .foregroundStyle(DesignColor.textMuted)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(DesignColor.background)
        .accessibilityElement(children: .combine)
    }
}

private enum Localized {
    static func string(_ key: String) -> String {
        NSLocalizedString(key, bundle: .main, comment: "")
    }
}

