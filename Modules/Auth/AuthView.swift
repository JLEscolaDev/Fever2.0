import SwiftUI
import DesignSystem
import FeverAPI

struct AuthView: View {
    @State private var model: AuthViewModel

    init(viewModel: AuthViewModel) {
        _model = State(initialValue: viewModel)
    }

    var body: some View {
        @Bindable var viewModel = model

        Form {
            Section(L10n.localized("auth.email")) {
                TextField("you@email.com", text: $viewModel.email)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
            }
            Section(L10n.localized("auth.code")) {
                TextField("123456", text: $viewModel.code)
                    .keyboardType(.numberPad)
            }
            Section {
                DesignButton(L10n.localized("auth.cta")) {
                    Task { await viewModel.authenticate() }
                }
            }

            switch viewModel.state {
            case .loading:
                LoaderView()
            case let .error(error):
                Text(error.localizedDescription)
                    .foregroundStyle(.red)
            default:
                EmptyView()
            }
        }
        .navigationTitle(L10n.localized("auth.cta"))
    }
}

#if DEBUG
private final class PreviewMockRouter: Routing {
    func push(_ route: AppRoute) {}
    func pop() {}
    func setRoot(_ route: AppRoute) {}
    func reset() {}
    func presentSheet(_ route: AppRoute, detents: [PresentationDetent]) {}
    func dismissSheet() {}
    // MARK: - Derived navigation state
    var isCurrentTabAtRoot: Bool { true }
    var topRoute: AppRoute? { .auth }
}

private struct PreviewMockAuthRepository: AuthRepository {
    func authenticate(email: String, code: String) async throws -> AuthResponseDTO {
        AuthResponseDTO(
            token: "mock_token",
            expiresAt: Date().addingTimeInterval(3600)
        )
    }
}

private extension UserState {
    static var previewState: UserState {
        let config = AppConfiguration.default
        let state = UserState(configuration: config)
        state.selectedCity = "Madrid"
        return state
    }
}

#Preview {
    NavigationStack {
        AuthView(
            viewModel: AuthViewModel(
                authRepository: PreviewMockAuthRepository(),
                router: PreviewMockRouter(),
                userState: .previewState
            )
        )
    }
}
#endif
