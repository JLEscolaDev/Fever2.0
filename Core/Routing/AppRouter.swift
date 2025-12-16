import Foundation
import Observation
import SwiftUI

@Observable final class AppRouter: Routing {
    static let tabDidChangeNotification = Notification.Name("RouterTabDidChange")

    struct SheetDestination: Identifiable, Equatable {
        let id = UUID()
        let route: AppRoute
        let detents: [PresentationDetent]
    }

    var root: AppRoute
    var activeTab: Tab
    private var tabPaths: [Tab: [AppRoute]]
    var path: [AppRoute] {
        get { tabPaths[activeTab] ?? [] }
        set { tabPaths[activeTab] = newValue }
    }

    // MARK: - Derived navigation state

    /// Returns true when the active tab has no pushed routes.
    var isCurrentTabAtRoot: Bool {
        (tabPaths[activeTab]?.isEmpty ?? true)
    }

    /// Returns the top-most route in the active tab stack, if any.
    var topRoute: AppRoute? {
        tabPaths[activeTab]?.last
    }

    /// Returns true when the active tab is currently showing a pushed detail.
    var isShowingDetail: Bool {
        topRoute != nil
    }

    var sheetPresentation: SheetDestination?

    init(initialRoute: AppRoute = .onboarding) {
        self.root = initialRoute
        self.activeTab = .home
        self.tabPaths = Dictionary(uniqueKeysWithValues: Tab.allCases.map { ($0, []) })
    }

    func setActiveTab(_ tab: Tab) {
        activeTab = tab
        if tabPaths[tab] == nil {
            tabPaths[tab] = []
        }
        NotificationCenter.default.post(name: Self.tabDidChangeNotification, object: tab)
    }

    func push(_ route: AppRoute) {
        print(tabPaths[activeTab])
        tabPaths[activeTab, default: []].append(route)
        print(tabPaths[activeTab])
    }

    func pop() {
        guard var current = tabPaths[activeTab], !current.isEmpty else { return }
        _ = current.popLast()
        tabPaths[activeTab] = current
    }

    func setRoot(_ route: AppRoute) {
        root = route
        tabPaths[activeTab] = []
    }

    func reset() {
        root = .home
        tabPaths = Dictionary(uniqueKeysWithValues: Tab.allCases.map { ($0, []) })
    }

    func presentSheet(_ route: AppRoute, detents: [PresentationDetent]) {
        sheetPresentation = SheetDestination(route: route, detents: detents)
    }

    func dismissSheet() {
        sheetPresentation = nil
    }
}
