import Foundation
import Observation

/// Controls the selected tab and gives each tab its own ``Router``.
///
/// Give a tab router to a ``TabRouteView``. Child views can read it from the environment to switch tabs, along with the router of the tab they're in:
///
/// ```swift
/// @Environment(TabRouter<AppRoute>.self) private var tabRouter
///
/// tabRouter.selected = .orders
/// ```
@MainActor
@Observable
public final class TabRouter<T: Route> {
    
    /// The tabs, in order. Each is the root of its own router.
    ///
    /// Tabs that stay keep their router and path. If the selected tab is removed, the first tab is selected.
    public var tabs: [T] {
        didSet { syncRouters() }
    }
    
    /// The selected tab.
    public var selected: T
    
    private var routers: [T: Router<T>] = [:]
    
    /// Creates a tab router.
    ///
    /// - Parameters:
    ///   - tabs: The tabs, in order. Each must be unique.
    ///   - selected: The tab to select first. It must be one of `tabs`.
    public init(tabs: [T], selected: T) {
        self.tabs = tabs
        self.selected = selected
        self.routers = makeRouters()
    }
    
    /// The router of the selected tab.
    public var selectedRouter: Router<T>? { routers[selected] }
    
    /// Returns the router of a tab, or `nil` if it isn't one of ``tabs``.
    public func router(for tab: T) -> Router<T>? { routers[tab] }
    
    /// Opens a deep link, whatever is on screen.
    ///
    /// Closes any modal in the way, selects the link's tab, then applies its path and route. A link without a tab opens in the selected one.
    ///
    /// - Returns: `false` if the link's tab isn't one of ``tabs``, in which case nothing changes.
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
