import SwiftUI

public struct NavRouteView<T: Route, Content: View>: View {
    
    private let router: Router<T>
    private let content: (T) -> Content
    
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
    
    init(router: Router<T>) {
        self.init(router: router) { $0.destination }
    }
}
