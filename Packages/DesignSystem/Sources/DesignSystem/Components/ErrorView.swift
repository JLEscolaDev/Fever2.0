import SwiftUI

public struct ErrorView: View {
    private let title: String
    private let message: String
    private let retryTitle: String
    private let retry: (() -> Void)?

    public init(
        title: String? = nil,
        message: String,
        retryTitle: String? = nil,
        retry: (() -> Void)? = nil
    ) {
        self.title = title ?? Localized.string("error.title")
        self.message = message
        self.retryTitle = retryTitle ?? Localized.string("retry")
        self.retry = retry
    }

    public var body: some View {
        VStack(spacing: Spacing.md) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.largeTitle)
                .foregroundStyle(DesignColor.error)

            Text(title)
                .font(DesignFont.title)
                .multilineTextAlignment(.center)

            Text(message)
                .font(DesignFont.body)
                .multilineTextAlignment(.center)
                .foregroundStyle(DesignColor.textMuted)

            if let retry {
                DesignButton(retryTitle, style: .primary, action: retry)
                    .padding(.top, Spacing.md)
            }
        }
        .padding(Spacing.xl)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(DesignColor.background)
    }
}

private enum Localized {
    static func string(_ key: String) -> String {
        NSLocalizedString(key, bundle: .main, comment: "")
    }
}

