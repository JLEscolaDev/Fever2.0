import SwiftUI
import DesignSystem

struct TicketsView: View {
    @State private var model: TicketsViewModel

    init(viewModel: TicketsViewModel) {
        _model = State(initialValue: viewModel)
    }

    var body: some View {
        @Bindable var viewModel = model

        VStack(spacing: 0) {
            // Header
            HStack {
                Text("Tickets")
                    .font(DesignFont.title)
                    .foregroundStyle(DesignColor.textPrimary)
                Spacer()
            }
            .padding(.horizontal, Spacing.screenHorizontal)
            .padding(.vertical, Spacing.lg)
            
            // Content
            LoadableStateView(
                state: viewModel.state,
                retryAction: { Task { await viewModel.load() } },
                empty: {
                    EmptyStateView(
                        illustration: .tickets,
                        title: "No hay tickets comprados",
                        message: "¡Aún no compraste tickets para tus planes favoritos!",
                        actionTitle: "Ver planes"
                    ) {
                        viewModel.openSearch()
                    }
                },
                content: { tickets in
                    ticketsListView(tickets: tickets, viewModel: viewModel)
                }
            )
        }
        .background(DesignColor.background)
        .navigationBarHidden(true)
        .task {
            await viewModel.load()
        }
    }
    
    private func ticketsListView(tickets: [Ticket], viewModel: TicketsViewModel) -> some View {
        ScrollView {
            LazyVStack(spacing: Spacing.cardGap) {
                ForEach(tickets) { ticket in
                    TicketCardView(ticket: ticket)
                        .onTapGesture {
                            viewModel.openTicket(ticket)
                        }
                }
            }
            .padding(.horizontal, Spacing.screenHorizontal)
            .padding(.top, Spacing.md)
        }
    }
}

// MARK: - Ticket Card

struct TicketCardView: View {
    let ticket: Ticket
    
    var body: some View {
        HStack(spacing: Spacing.md) {
            // Image
            AsyncImage(url: URL(string: ticket.imageURL)) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                case .failure, .empty:
                    Rectangle()
                        .fill(DesignColor.surface)
                        .overlay(
                            Image(systemName: "ticket")
                                .foregroundStyle(DesignColor.textMuted)
                        )
                @unknown default:
                    Rectangle().fill(DesignColor.surface)
                }
            }
            .frame(width: 80, height: 80)
            .clipShape(RoundedRectangle(cornerRadius: CornerRadius.sm))
            
            // Content
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text(ticket.eventTitle)
                    .font(DesignFont.bodyMedium)
                    .foregroundStyle(DesignColor.textPrimary)
                    .lineLimit(2)
                
                Text(ticket.venue)
                    .font(DesignFont.caption)
                    .foregroundStyle(DesignColor.textSecondary)
                
                HStack(spacing: Spacing.xs) {
                    Image(systemName: "calendar")
                        .font(.system(size: 12))
                    Text(ticket.date)
                    Text("·")
                    Text(ticket.time)
                }
                .font(DesignFont.caption)
                .foregroundStyle(DesignColor.textMuted)
                
                Spacer(minLength: 0)
                
                // Status badge
                BadgeView(ticket.status.title, style: ticket.status.badgeStyle)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(DesignColor.textMuted)
        }
        .padding(Spacing.cardPadding)
        .background(DesignColor.surface)
        .clipShape(RoundedRectangle(cornerRadius: CornerRadius.card))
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
    var topRoute: AppRoute? { .tickets }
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
    TicketsView(
        viewModel: TicketsViewModel(
            router: PreviewMockRouter(),
            userState: .previewState
        )
    )
}
#endif

