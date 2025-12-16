import SwiftUI
import DesignSystem
import FeverAPI

struct SettingsView: View {
    @State private var model: SettingsViewModel

    init(viewModel: SettingsViewModel) {
        _model = State(initialValue: viewModel)
    }

    var body: some View {
        @Bindable var viewModel = model

        ScrollView {
            VStack(spacing: Spacing.xl) {
                // Profile header
                profileHeaderView(viewModel: viewModel)
                
                // Main settings sections
                VStack(spacing: Spacing.lg) {
                    // Account section
                    SettingsSectionView(title: "Cuenta") {
                        SettingsRowView(
                            icon: "person.circle",
                            title: "Editar perfil",
                            action: { viewModel.openEditProfile() }
                        )
                        Divider().padding(.leading, 56)
                        SettingsRowView(
                            icon: "bell",
                            title: "Notificaciones",
                            accessory: .toggle(isOn: $viewModel.notificationsEnabled)
                        )
                    }
                    
                    // Social section
                    SettingsSectionView(title: "Social") {
                        SettingsRowView(
                            icon: "person.2",
                            title: "Mis amigos",
                            subtitle: "Invita y comparte planes",
                            action: { viewModel.openFriends() }
                        )
                        Divider().padding(.leading, 56)
                        SettingsRowView(
                            icon: "ticket",
                            title: "Cupones",
                            action: { viewModel.openCoupons() }
                        )
                        Divider().padding(.leading, 56)
                        SettingsRowView(
                            icon: "creditcard",
                            title: "Pagos",
                            action: { viewModel.openPayments() }
                        )
                    }
                    
                    // Fever Club
                    SettingsSectionView {
                        SettingsRowView(
                            icon: "crown",
                            iconColor: DesignColor.warning,
                            title: "Fever Club",
                            subtitle: "Beneficios exclusivos",
                            action: { viewModel.openFeverClub() }
                        )
                    }
                    
                    // Legal section
                    SettingsSectionView(title: "Legal") {
                        SettingsRowView(
                            icon: "doc.text",
                            title: "Términos de Uso y Servicio",
                            action: { viewModel.openTerms() }
                        )
                        Divider().padding(.leading, 56)
                        SettingsRowView(
                            icon: "lock.shield",
                            title: "Política de privacidad",
                            action: { viewModel.openPrivacy() }
                        )
                    }
                    
                    // Account actions
                    SettingsSectionView(title: "Cuenta") {
                        SettingsRowView(
                            icon: "rectangle.portrait.and.arrow.right",
                            iconColor: DesignColor.error,
                            title: "Cerrar sesión",
                            accessory: .none,
                            action: { viewModel.logout() }
                        )
                        Divider().padding(.leading, 56)
                        SettingsRowView(
                            icon: "trash",
                            iconColor: DesignColor.error,
                            title: "Dar de baja mi cuenta",
                            accessory: .none,
                            action: { viewModel.deleteAccount() }
                        )
                    }
                    
                    // Debug section (only in debug builds)
                    #if DEBUG
                    SettingsSectionView(title: "Debug") {
                        SettingsRowView(
                            icon: "wrench",
                            title: "Modo mantenimiento",
                            accessory: .toggle(isOn: Binding(
                                get: { viewModel.isMaintenanceEnabled },
                                set: { viewModel.toggleMaintenance($0) }
                            ))
                        )
                    }
                    #endif
                }
                
                // Version info
                Text("Versión 2.0.0")
                    .font(DesignFont.caption)
                    .foregroundStyle(DesignColor.textMuted)
                    .padding(.top, Spacing.lg)
            }
            .padding(.vertical, Spacing.lg)
        }
        .background(DesignColor.background)
        .navigationBarHidden(true)
        .task {
            await viewModel.loadProfile()
        }
    }
    
    private func profileHeaderView(viewModel: SettingsViewModel) -> some View {
        VStack(spacing: Spacing.lg) {
            LoadableStateView(
                state: viewModel.profileState,
                retryAction: { Task { await viewModel.loadProfile() } },
                empty: {
                    // Not logged in state
                    VStack(spacing: Spacing.md) {
                        AvatarView(size: .xlarge)
                        
                        Text("Inicia sesión")
                            .font(DesignFont.title2)
                            .foregroundStyle(DesignColor.textPrimary)
                        
                        Text("Accede a tus favoritos y tickets")
                            .font(DesignFont.body)
                            .foregroundStyle(DesignColor.textSecondary)
                        
                        DesignButton("Iniciar sesión", style: .primary, isFullWidth: false) {
                            viewModel.openLogin()
                        }
                    }
                    .padding(.vertical, Spacing.xl)
                },
                content: { profile in
                    VStack(spacing: Spacing.md) {
                        AvatarView(imageURL: profile.avatarURL, initials: profile.initials, size: .xlarge)
                        
                        Text(profile.name)
                            .font(DesignFont.title2)
                            .foregroundStyle(DesignColor.textPrimary)
                        
                        Text(profile.email)
                            .font(DesignFont.body)
                            .foregroundStyle(DesignColor.textSecondary)
                    }
                    .padding(.vertical, Spacing.lg)
                }
            )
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
    var topRoute: AppRoute? { .settings }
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

private extension AppConfiguration {
    static var previewConfig: AppConfiguration {
        AppConfiguration.default
    }
}

#Preview {
    SettingsView(
        viewModel: SettingsViewModel(
            profileRepository: PreviewMockProfileRepository(),
            router: PreviewMockRouter(),
            userState: .previewState,
            configuration: .previewConfig
        )
    )
}
#endif
