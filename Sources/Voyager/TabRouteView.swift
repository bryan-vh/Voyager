import SwiftUI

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
    
    init(
        router: TabRouter<T>,
        @ViewBuilder content: @escaping (T) -> Content,
        @ViewBuilder tabItem: @escaping (T) -> TabItem
    ) {
        self.init(router: router, content: content, tabItem: tabItem, tabBar: nil)
    }
    
    init(
        router: TabRouter<T>,
        @ViewBuilder tabItem: @escaping (T) -> TabItem
    ) where T: DestinationRoute, Content == T.Destination {
        self.init(router: router, content: { $0.destination }, tabItem: tabItem, tabBar: nil)
    }
}

public extension TabRouteView where TabItem == EmptyView {
    
    init(
        router: TabRouter<T>,
        @ViewBuilder content: @escaping (T) -> Content,
        @ViewBuilder tabBar: @escaping () -> TabBar
    ) {
        self.init(router: router, content: content, tabItem: { _ in EmptyView() }, tabBar: tabBar)
    }
    
    init(
        router: TabRouter<T>,
        @ViewBuilder tabBar: @escaping () -> TabBar
    ) where T: DestinationRoute, Content == T.Destination {
        self.init(router: router, content: { $0.destination }, tabItem: { _ in EmptyView() }, tabBar: tabBar)
    }
}
