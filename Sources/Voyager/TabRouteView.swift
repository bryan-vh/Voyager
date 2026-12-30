import SwiftUI

/// Shows a tab router's tabs, each with its own navigation stack and modals.
///
/// ```swift
/// @State private var router = TabRouter<AppRoute>(tabs: [.shop, .orders], selected: .shop)
///
/// var body: some View {
///   TabRouteView(router: router, tabItem: { route in
///     switch route {
///     case .shop: Label("Shop", systemImage: "bag")
///     default: Label("Orders", systemImage: "shippingbox")
///     }
///   })
/// }
/// ```
///
/// Pass `tabBar` instead of `tabItem` to replace the system tab bar with your own view. It can read the ``TabRouter`` from the environment, and content is inset so the bar doesn't cover it.
public struct TabRouteView<T: Route, Content: View, TabItem: View, TabBar: View>: View {
    
    @Bindable
    private var router: TabRouter<T>
    
    private let content: (T) -> Content
    private let tabItem: (T) -> TabItem
    private let tabBar: (() -> TabBar)?
    
    @State
    private var customTabBarHeight: CGFloat = 0
    
    private init(
        router: TabRouter<T>,
        content: @escaping (T) -> Content,
        tabItem: @escaping (T) -> TabItem,
        tabBar: (() -> TabBar)?
    ) {
        self.router = router
        self.content = content
        self.tabItem = tabItem
        self.tabBar = tabBar
    }
    
    public var body: some View {
        TabView(selection: $router.selected) {
            ForEach(router.tabs) { tab in
                if let tabRouter = router.router(for: tab) {
                    RouterHost(router: tabRouter, embedsNavigation: true, bottomInset: customTabBarHeight) { route in
                        content(route)
                            .toolbar(tabBar == nil ? .automatic : .hidden, for: .tabBar)
                    }
                    .tabItem {
                        tabItem(tab)
                    }
                    .tag(tab)
                }
            }
        }
        .overlay(alignment: .bottom) {
            tabBar?()
                .onGeometryChange(for: CGFloat.self) { proxy in
                    proxy.size.height
                } action: { height in
                    customTabBarHeight = height
                }
                .frame(maxHeight: .infinity, alignment: .bottom)
                .ignoresSafeArea(.keyboard)
        }
        .environment(router)
    }
}

public extension TabRouteView where TabBar == EmptyView {
    
    /// Creates a tab view with the system tab bar that builds its views with a closure.
    ///
    /// - Parameters:
    ///   - router: The tab router to show.
    ///   - content: Builds the view for a route.
    ///   - tabItem: Builds the label for a tab.
    init(
        router: TabRouter<T>,
        @ViewBuilder content: @escaping (T) -> Content,
        @ViewBuilder tabItem: @escaping (T) -> TabItem
    ) {
        self.init(router: router, content: content, tabItem: tabItem, tabBar: nil)
    }
    
    /// Creates a tab view with the system tab bar that shows each route's ``DestinationRoute/destination``.
    ///
    /// - Parameters:
    ///   - router: The tab router to show.
    ///   - tabItem: Builds the label for a tab.
    init(
        router: TabRouter<T>,
        @ViewBuilder tabItem: @escaping (T) -> TabItem
    ) where T: DestinationRoute, Content == T.Destination {
        self.init(router: router, content: { $0.destination }, tabItem: tabItem, tabBar: nil)
    }
}

public extension TabRouteView where TabItem == EmptyView {
    
    /// Creates a tab view with your own tab bar that builds its views with a closure.
    ///
    /// - Parameters:
    ///   - router: The tab router to show.
    ///   - content: Builds the view for a route.
    ///   - tabBar: Builds the tab bar, which is placed at the bottom of the screen.
    init(
        router: TabRouter<T>,
        @ViewBuilder content: @escaping (T) -> Content,
        @ViewBuilder tabBar: @escaping () -> TabBar
    ) {
        self.init(router: router, content: content, tabItem: { _ in EmptyView() }, tabBar: tabBar)
    }
    
    /// Creates a tab view with your own tab bar that shows each route's ``DestinationRoute/destination``.
    ///
    /// - Parameters:
    ///   - router: The tab router to show.
    ///   - tabBar: Builds the tab bar, which is placed at the bottom of the screen.
    init(
        router: TabRouter<T>,
        @ViewBuilder tabBar: @escaping () -> TabBar
    ) where T: DestinationRoute, Content == T.Destination {
        self.init(router: router, content: { $0.destination }, tabItem: { _ in EmptyView() }, tabBar: tabBar)
    }
}
