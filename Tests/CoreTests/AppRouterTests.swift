import Testing
@testable import Fever2

struct AppRouterTests {
    @Test func pushAndPopRoutes() async throws {
        let router = AppRouter(initialRoute: .home)
        #expect(router.root == .home)
        #expect(router.path.isEmpty)

        router.push(.favorites)
        #expect(router.path == [.favorites])

        router.pop()
        #expect(router.path.isEmpty)
    }
}

