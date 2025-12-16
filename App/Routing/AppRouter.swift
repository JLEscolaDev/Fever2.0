import Foundation
import Observation

@Observable
final class AppRouter: Routing {
    var path: [AppRoute] = []
    var root: AppRoute

    init(initial: AppRoute = .home) {
        self.root = initial
    }

    func push(_ route: AppRoute) {
        path.append(route)
    }

    func pop() {
        _ = path.popLast()
    }

    func setRoot(_ route: AppRoute) {
        root = route
        path.removeAll()
    }
}

