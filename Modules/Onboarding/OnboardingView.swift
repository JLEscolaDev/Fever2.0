import SwiftUI
import DesignSystem

struct OnboardingView: View {
    @State private var model: OnboardingViewModel
    @State private var currentPage = 0
    @Bindable var userState: UserState
    let router: AppRouter

    init(viewModel: OnboardingViewModel, router: AppRouter, userState: UserState) {
        _model = State(initialValue: viewModel)
        self.router = router
        self.userState = userState
    }
    
    private let pages: [(icon: String, title: String, subtitle: String)] = [
        ("sparkles", "Descubre experiencias únicas", "Encuentra los mejores planes de tu ciudad"),
        ("heart.fill", "Guarda tus favoritos", "Crea tu lista de planes imperdibles"),
        ("ticket.fill", "Compra con un toque", "Reserva al instante y disfruta")
    ]

    var body: some View {
        @Bindable var viewModel = model

        ZStack {
            // Background gradient
            LinearGradient(
                colors: [
                    DesignColor.background,
                    DesignColor.backgroundSecondary
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Logo
                HStack {
                    Text("fever")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundStyle(DesignColor.primary)
                    Spacer()
                }
                .padding(.horizontal, Spacing.screenHorizontal)
                .padding(.top, Spacing.xl)
                
                Spacer()
                
                // Page content
                TabView(selection: $currentPage) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        pageContent(page: pages[index])
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                
                // Page indicators
                HStack(spacing: Spacing.sm) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        Circle()
                            .fill(currentPage == index ? DesignColor.primary : DesignColor.textMuted)
                            .frame(width: 8, height: 8)
                            .animation(.easeInOut, value: currentPage)
                    }
                }
                .padding(.bottom, Spacing.xxl)
                
                // CTA
                VStack(spacing: Spacing.lg) {
                    DesignButton("Empezar", style: .primary) {
                        completeOnboarding()
                    }
                    
                    Button {
                        completeOnboarding()
                    } label: {
                        Text("Ya tengo cuenta")
                            .font(DesignFont.body)
                            .foregroundStyle(DesignColor.primary)
                    }
                }
                .padding(.horizontal, Spacing.screenHorizontal)
                .padding(.bottom, Spacing.xxxl)
            }
        }
    }
    
    private func pageContent(page: (icon: String, title: String, subtitle: String)) -> some View {
        VStack(spacing: Spacing.xl) {
            ZStack {
                Circle()
                    .fill(DesignColor.primaryMuted)
                    .frame(width: 140, height: 140)
                
                Image(systemName: page.icon)
                    .font(.system(size: 56, weight: .light))
                    .foregroundStyle(DesignColor.primary)
            }
            
            VStack(spacing: Spacing.md) {
                Text(page.title)
                    .font(DesignFont.title)
                    .foregroundStyle(DesignColor.textPrimary)
                    .multilineTextAlignment(.center)
                
                Text(page.subtitle)
                    .font(DesignFont.body)
                    .foregroundStyle(DesignColor.textSecondary)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(.horizontal, Spacing.xxl)
    }
    
    // MARK: - Actions
    
    private func completeOnboarding() {
        // Update userState directly so SwiftUI can observe the change
        userState.hasCompletedOnboarding = true
        // Update router to navigate to home
        router.setRoot(.home)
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
    var topRoute: AppRoute? { .onboarding }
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
    let previewRouter = AppRouter(initialRoute: .onboarding)
    let previewState = UserState.previewState
    OnboardingView(
        viewModel: OnboardingViewModel(
            router: previewRouter,
            userState: previewState
        ),
        router: previewRouter,
        userState: previewState
    )
}
#endif
