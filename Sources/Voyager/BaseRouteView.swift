import SwiftUI

/// Shows a router's root and its modals, without a navigation stack.
///
/// Pushed routes aren't shown. If you need them, use ``NavRouteView``.
public struct BaseRouteView<T: Route, Content: View>: View {
    
    private let router: Router<T>
    private let content: (T) -> Content
    
    /// Creates a route view that builds its views with a closure.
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
        RouterHost(router: router, embedsNavigation: false, content: content)
    }
}

public extension BaseRouteView where T: DestinationRoute, Content == T.Destination {
    
    /// Creates a route view that shows each route's ``DestinationRoute/destination``.
    ///
    /// - Parameter router: The router to show.
    init(router: Router<T>) {
        self.init(router: router) { $0.destination }
    }
}
