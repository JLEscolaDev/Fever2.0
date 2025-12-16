import SwiftUI
import DesignSystem
import FeverAPI

struct CheckoutView: View {
    @State private var model: CheckoutViewModel

    init(viewModel: CheckoutViewModel) {
        _model = State(initialValue: viewModel)
    }

    var body: some View {
        @Bindable var viewModel = model

        LoadableStateView(
            state: viewModel.state,
            retryAction: { Task { await viewModel.start() } },
            empty: {
                ContentUnavailableView(L10n.localized("checkout.title"), systemImage: "questionmark")
            },
            content: { summary in
                VStack(spacing: Spacing.lg) {
                    Image(systemName: "ticket.fill")
                        .font(.system(size: 56))
                        .foregroundStyle(DesignColor.primary)
                    Text(L10n.localized("checkout.title"))
                        .font(DesignFont.title)
                    VStack(alignment: .leading, spacing: Spacing.sm) {
                        Label(String(format: L10n.localized("checkout.order"), String(summary.orderID.prefix(6))), systemImage: "number")
                        Label(String(format: L10n.localized("checkout.payBefore"), summary.expiresAt.formatted(date: .omitted, time: .shortened)), systemImage: "clock")
                        Link(L10n.localized("checkout.openPayment"), destination: summary.paymentURL)
                            .font(DesignFont.subtitle)
                            .foregroundStyle(DesignColor.accent)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    DesignButton(L10n.localized("checkout.done"), style: .secondary) {
                        viewModel.closeFlow()
                    }
                }
                .padding()
            }
        )
        .task {
            await viewModel.start()
        }
        .padding()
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
    var topRoute: AppRoute? { .checkout(activityID: "") }
}

private struct PreviewMockOrderRepository: OrderRepository {
    func startCheckout(activityID: String) async throws -> CheckoutResponseDTO {
        CheckoutResponseDTO(
            orderID: "order123",
            paymentURL: URL(string: "https://feverup.com/checkout/\(activityID)")!,
            expiresAt: Date().addingTimeInterval(900)
        )
    }
}

#Preview {
    NavigationStack {
        CheckoutView(
            viewModel: CheckoutViewModel(
                activityID: "genesis_tribute",
                orderRepository: PreviewMockOrderRepository(),
                router: PreviewMockRouter()
            )
        )
    }
}
#endif
