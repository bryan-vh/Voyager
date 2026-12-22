@testable import Voyager
import SwiftUI
import XCTest

@MainActor
final class RouterTests: XCTestCase {
    
    private let router = Router<TestRoute>(root: .route1)
    
    func test_init() {
        XCTAssertEqual(router.root, .route1)
        XCTAssertEqual(router.path, [])
        XCTAssertNil(router.presentedRoute)
    }
    
    func test_updateRoot_clearsPathAndModal() {
        router.present(.route2)
        router.present(.route3, option: .sheet)
        router.updateRoot(.route2)
        XCTAssertEqual(router.root, .route2)
        XCTAssertEqual(router.path, [])
        XCTAssertNil(router.presentedRoute)
    }
    
    func test_presentAndDismiss_navigation() {
        router.present(.route2)
        router.present(.route3)
        XCTAssertEqual(router.path, [.route2, .route3])
        router.dismiss()
        XCTAssertEqual(router.path, [.route2])
        router.dismiss()
        XCTAssertEqual(router.path, [])
    }
    
    func test_dismiss_atRoot_doesNothing() {
        router.dismiss()
        router.dismissFlow()
        XCTAssertEqual(router.root, .route1)
        XCTAssertEqual(router.path, [])
    }
    
    func test_popToRoot() {
        router.path = [.route2, .route3]
        router.popToRoot()
        XCTAssertEqual(router.path, [])
    }
    
    func test_presentAndDismiss_modals() {
        for option in [PresentationOption.sheet, .fullscreenCover, .popover] {
            router.present(.route2, option: option)
            XCTAssertEqual(router.presentedRoute, .route2)
            XCTAssertEqual(router.modal?.option, option)
            XCTAssertEqual(router.path, [])
            router.dismiss()
            XCTAssertNil(router.presentedRoute)
        }
    }
    
    func test_sheetOptions() {
        let option = PresentationOption.sheet(detents: [.medium], isDismissDisabled: true)
        router.present(.route2, option: option)
        XCTAssertEqual(router.modal?.option.kind, .sheet)
        XCTAssertEqual(router.modal?.option.detents, [.medium])
        XCTAssertEqual(router.modal?.option.isDismissDisabled, true)
    }
    
    func test_modalRouter_hasItsOwnStack_andDismissesItself() throws {
        router.present(.route2, option: .sheet)
        let sheet = try XCTUnwrap(router.presentedRouter)
        
        sheet.present(.route3)
        XCTAssertEqual(sheet.path, [.route3])
        XCTAssertEqual(router.path, [])
        
        sheet.dismiss()
        XCTAssertEqual(sheet.path, [])
        XCTAssertNotNil(router.presentedRoute)
        
        sheet.dismiss()
        XCTAssertNil(router.presentedRoute)
    }
    
    func test_pushInPopover_isIgnored_soDismissClosesIt() throws {
        router.present(.route2, option: .popover)
        let popover = try XCTUnwrap(router.presentedRouter)
        popover.present(.route3)
        XCTAssertEqual(popover.path, [])
        popover.dismiss()
        XCTAssertNil(router.presentedRoute)
    }
    
    func test_dismissFlow_closesModalWithPushedRoutes() throws {
        router.present(.route2, option: .sheet)
        let sheet = try XCTUnwrap(router.presentedRouter)
        sheet.path = [.route3, .route1]
        sheet.dismissFlow()
        XCTAssertNil(router.presentedRoute)
    }
    
    func test_staleModalRouter_doesNotCloseItsReplacement() throws {
        router.present(.route2, option: .sheet)
        let stale = try XCTUnwrap(router.presentedRouter)
        router.present(.route3, option: .sheet)
        stale.dismiss()
        XCTAssertEqual(router.presentedRoute, .route3)
    }
    
    func test_onDismiss_runsOnceAfterModalHasGone() throws {
        for option in [PresentationOption.sheet, .fullscreenCover, .popover] {
            var count = 0
            router.present(.route2, option: option) { count += 1 }
            let modal = try XCTUnwrap(router.modal)
            
            modal.contentDidDisappear()
            XCTAssertEqual(count, 0)
            
            router.dismiss()
            modal.contentDidDisappear()
            modal.contentDidDisappear()
            XCTAssertEqual(count, 1)
        }
    }
    
    func test_onDismiss_runsForReplacedAndNestedModals() throws {
        var dismissed: [String] = []
        router.present(.route2, option: .sheet) { dismissed.append("first") }
        let first = try XCTUnwrap(router.modal)
        router.present(.route2, option: .sheet) { dismissed.append("second") }
        let second = try XCTUnwrap(router.modal)
        first.contentDidDisappear()
        XCTAssertEqual(dismissed, ["first"])
        
        second.router.present(.route3, option: .sheet) { dismissed.append("nested") }
        let nested = try XCTUnwrap(second.router.modal)
        router.dismissModal()
        nested.contentDidDisappear()
        second.contentDidDisappear()
        XCTAssertEqual(dismissed, ["first", "nested", "second"])
    }
    
    func test_open_replacesPathAndPresents() {
        router.path = [.route3]
        router.present(.route2, option: .fullscreenCover)
        router.open(Deeplink(path: [.route2, .route3], presenting: .route1, option: .sheet))
        XCTAssertEqual(router.path, [.route2, .route3])
        XCTAssertEqual(router.presentedRoute, .route1)
    }
    
    func test_open_withoutPath_keepsPath() {
        router.path = [.route3]
        router.open(Deeplink(presenting: .route2, option: .sheet))
        XCTAssertEqual(router.path, [.route3])
        XCTAssertEqual(router.presentedRoute, .route2)
    }
}
