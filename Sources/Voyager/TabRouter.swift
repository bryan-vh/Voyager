import Foundation
import Observation

@MainActor
@Observable
public final class TabRouter<T: Route> {
    
    public var tabs: [T] {
        didSet { syncRouters() }
    }
    
    public var selected: T
    
    private var routers: [T: Router<T>] = [:]
    
    public init(tabs: [T], selected: T) {
        self.tabs = tabs
        self.selected = selected
        self.routers = makeRouters()
    }
    
    public var selectedRouter: Router<T>? { routers[selected] }
    
    public func router(for tab: T) -> Router<T>? { routers[tab] }
    
    @discardableResult
    public func open(_ deeplink: Deeplink<T>) -> Bool {
        let tab = deeplink.tab ?? selected
        guard let router = routers[tab] else { return false }
        if tab != selected {
            selectedRouter?.dismissModal()
            selected = tab
        }
        router.open(deeplink)
        return true
    }
    
    private func syncRouters() {
        for (tab, router) in routers where !tabs.contains(tab) {
            router.dismissModal()
        }
        routers = makeRouters()
        if !tabs.contains(selected), let first = tabs.first {
            selected = first
        }
    }
    
    private func makeRouters() -> [T: Router<T>] {
        Dictionary(
            tabs.map { ($0, routers[$0] ?? Router(root: $0)) },
            uniquingKeysWith: { first, _ in first }
        )
    }
}
