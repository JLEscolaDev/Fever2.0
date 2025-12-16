import Foundation

protocol Routing: AnyObject {
    func push(_ route: AppRoute)
    func pop()
    func setRoot(_ route: AppRoute)
}

