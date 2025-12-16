import Foundation
import SwiftUI

protocol Routing: AnyObject {
    func push(_ route: AppRoute)
    func pop()
    func setRoot(_ route: AppRoute)
    func reset()
    func presentSheet(_ route: AppRoute, detents: [PresentationDetent])
    func dismissSheet()
    // MARK: - Derived navigation state
    var isCurrentTabAtRoot: Bool { get }
    var topRoute: AppRoute? { get }
}

