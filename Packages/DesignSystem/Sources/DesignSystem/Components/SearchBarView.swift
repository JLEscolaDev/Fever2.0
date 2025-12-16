import SwiftUI

public struct SearchBarView: View {
    @Binding private var text: String
    private let placeholder: String
    private let onSubmit: (() -> Void)?
    // Focus opcional para enlazar el TextField cuando el padre lo necesite
    private let focus: FocusState<Bool>.Binding?

    public init(
        text: Binding<String>,
        placeholder: String = "Buscar planes",
        onSubmit: (() -> Void)? = nil,
        focus: FocusState<Bool>.Binding? = nil
    ) {
        self._text = text
        self.placeholder = placeholder
        self.onSubmit = onSubmit
        self.focus = focus
    }
    
    public var body: some View {
        HStack(spacing: Spacing.sm) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(DesignColor.textMuted)
                .font(.system(size: 16, weight: .medium))
            
            Group {
                if let focus {
                    TextField(placeholder, text: $text)
                        .focused(focus)
                } else {
                    TextField(placeholder, text: $text)
                }
            }
            .font(DesignFont.body)
            .foregroundStyle(DesignColor.textPrimary)
            .onSubmit { onSubmit?() }
            
            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(DesignColor.textMuted)
                        .font(.system(size: 16))
                }
            }
        }
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.sm)
        .background(DesignColor.surface)
        .clipShape(RoundedRectangle(cornerRadius: CornerRadius.searchBar))
    }
}
