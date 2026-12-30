import SwiftUI

/// Shows a router's root in a navigation stack, along with its pushes and modals.
///
/// ```swift
/// @State private var router = Router<AppRoute>(root: .shop)
///
/// var body: some View {
///   NavRouteView(router: router)
/// }
/// ```
///
/// It uses `NavigationStack`, so `NavigationLink(value:)` works in child views. For tabs, use ``TabRouteView``.
public struct NavRouteView<T: Route, Content: View>: View {
    
    private let router: Router<T>
    private let content: (T) -> Content
    
    /// Creates a navigation view that builds its views with a closure.
    ///
    /// - Parameters:
    ///   - router: The router to show.
    ///   - content: Builds the view for a route.
    public init(
        router: Router<T>,
        @ViewBuilder content: @escaping (T) -> Content
    ) {
        self.router = router
        self.content = content
    }
    
    public var body: some View {
        RouterHost(router: router, embedsNavigation: true, content: content)
    }
}

public extension NavRouteView where T: DestinationRoute, Content == T.Destination {
    
    /// Creates a navigation view that shows each route's ``DestinationRoute/destination``.
    ///
    /// - Parameter router: The router to show.
    init(router: Router<T>) {
        self.init(router: router) { $0.destination }
    }
}
