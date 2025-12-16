import SwiftUI
import DesignSystem

struct LoadableStateView<Value, Content: View, EmptyContent: View>: View {
    private let state: LoadableState<Value>
    private let retryAction: (() -> Void)?
    private let emptyContent: EmptyContent
    private let contentBuilder: (Value) -> Content

    init(
        state: LoadableState<Value>,
        retryAction: (() -> Void)? = nil,
        @ViewBuilder empty: () -> EmptyContent,
        @ViewBuilder content: @escaping (Value) -> Content
    ) {
        self.state = state
        self.retryAction = retryAction
        self.emptyContent = empty()
        self.contentBuilder = content
    }

    var body: some View {
        switch state {
        case .idle, .loading:
            LoaderView()
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
        case let .loaded(value):
            contentBuilder(value)
        case .empty:
            emptyContent
        case let .error(error):
            ErrorView(message: error.localizedDescription, retry: retryAction)
        }
    }
}

extension LoadableStateView where EmptyContent == EmptyView {
    init(
        state: LoadableState<Value>,
        retryAction: (() -> Void)? = nil,
        @ViewBuilder content: @escaping (Value) -> Content
    ) {
        self.init(state: state, retryAction: retryAction, empty: { EmptyView() }, content: content)
    }
}

