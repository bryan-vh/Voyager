@testable import Voyager
import XCTest

@MainActor
final class TabRouterTests: XCTestCase {
    
    private let router = TabRouter<TestRoute>(tabs: [.route1, .route2], selected: .route1)
    
    func test_init() {
        XCTAssertEqual(router.tabs, [.route1, .route2])
        XCTAssertEqual(router.selected, .route1)
        XCTAssertEqual(router.selectedRouter?.root, .route1)
        XCTAssertEqual(router.router(for: .route2)?.root, .route2)
        XCTAssertNil(router.router(for: .route3))
    }
    
    func test_selected_changesSelectedRouter() {
        router.selected = .route2
        XCTAssertEqual(router.selectedRouter?.root, .route2)
    }
    
    func test_changingTabs_keepsExistingRoutersAndAddsNewOnes() {
        let existing = router.router(for: .route2)
        existing?.present(.route3)
        router.tabs = [.route3, .route2]
        
        XCTAssertTrue(router.router(for: .route2) === existing)
        XCTAssertEqual(existing?.path, [.route3])
        XCTAssertEqual(router.router(for: .route3)?.root, .route3)
        XCTAssertNil(router.router(for: .route1))
        XCTAssertEqual(router.selected, .route3)
    }
    
    func test_removingTab_endsItsModal() throws {
        var count = 0
        router.selectedRouter?.present(.route3, option: .sheet) { count += 1 }
        let modal = try XCTUnwrap(router.selectedRouter?.modal)
        router.tabs = [.route2]
        modal.contentDidDisappear()
        XCTAssertEqual(count, 1)
    }
    
    func test_open_onlyAffectsItsTab() {
        router.selectedRouter?.present(.route3, option: .sheet)
        
        XCTAssertTrue(router.open(Deeplink(tab: .route2, path: [.route3])))
        XCTAssertEqual(router.selected, .route2)
        XCTAssertEqual(router.selectedRouter?.path, [.route3])
        XCTAssertEqual(router.router(for: .route1)?.path, [])
        XCTAssertNil(router.router(for: .route1)?.presentedRoute)
    }
    
    func test_open_withoutTab_usesSelectedTab() {
        XCTAssertTrue(router.open(Deeplink(presenting: .route3)))
        XCTAssertEqual(router.router(for: .route1)?.path, [.route3])
    }
    
    func test_open_unknownTab_changesNothing() {
        XCTAssertFalse(router.open(Deeplink(tab: .route3, path: [.route2])))
        XCTAssertEqual(router.selected, .route1)
        XCTAssertEqual(router.selectedRouter?.path, [])
    }
}
