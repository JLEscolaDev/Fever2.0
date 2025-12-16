import SwiftUI
import DesignSystem
import FeverAPI

struct ProfileView: View {
    @State private var model: ProfileViewModel

    init(viewModel: ProfileViewModel) {
        _model = State(initialValue: viewModel)
    }

    var body: some View {
        @Bindable var viewModel = model

        LoadableStateView(
            state: viewModel.state,
            retryAction: { Task { await viewModel.load() } },
            empty: {
                ContentUnavailableView("No profile loaded", systemImage: "person.crop.circle.badge.questionmark")
            },
            content: { profile in
                VStack {
                    Form {
                        Section(header: Text(L10n.localized("profile.title"))) {
                            Text(profile.name)
                            Text(profile.email)
                                .foregroundStyle(.secondary)
                        }

                        Section(L10n.localized("profile.section.categories")) {
                            ForEach(viewModel.availableCategories, id: \.self) { category in
                                HStack {
                                    Text(category)
                                    Spacer()
                                    if viewModel.selectedCategories.contains(category) {
                                        Image(systemName: "checkmark")
                                    }
                                }
                                .contentShape(Rectangle())
                                .onTapGesture {
                                    viewModel.toggleCategory(category)
                                }
                            }
                        }
                    }
                    DesignButton(L10n.localized("profile.save")) {
                        Task { await viewModel.save() }
                    }
                    .padding()
                }
            }
        )
        .navigationTitle(L10n.localized("profile.title"))
        .task {
            await viewModel.load()
        }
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
    var topRoute: AppRoute? { .profile }
}

private struct PreviewMockProfileRepository: ProfileRepository {
    func fetchProfile() async throws -> ProfileDTO {
        ProfileDTO(
            id: "user123",
            name: "Juan Pérez",
            email: "juan@example.com",
            avatarURL: "",
            preferredCategories: ["Inmersivo", "Gastronomía"],
            preferredLanguage: "es"
        )
    }
    
    func updatePreferences(categories: [String]) async throws -> ProfileDTO {
        ProfileDTO(
            id: "user123",
            name: "Juan Pérez",
            email: "juan@example.com",
            avatarURL: "",
            preferredCategories: categories,
            preferredLanguage: "es"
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
        ProfileView(
            viewModel: ProfileViewModel(
                profileRepository: PreviewMockProfileRepository(),
                userState: .previewState
            )
        )
    }
}
#endif

