import Foundation

/// A place in your app to open from a URL, notification or widget.
///
/// Create one from the URL, then pass it to ``TabRouter/open(_:)`` or ``Router/open(_:)``:
///
/// ```swift
/// .onOpenURL { url in
///   // shop://orders/42
///   guard url.host() == "orders", let id = Int(url.lastPathComponent) else { return }
///   router.open(Deeplink(tab: .orders, path: [.order(id)], presenting: .receipt(id), option: .sheet))
/// }
/// ```
public struct Deeplink<T: Route> {
    
    /// The tab to select, or `nil` to stay on the selected one.
    public var tab: T?
    /// The routes to push on the tab's root, or `nil` to keep the current path. An empty array goes back to the root.
    public var path: [T]?
    /// The route to present once the path is set.
    public var route: T?
    /// How to present ``route``.
    public var option: PresentationOption
    
    /// Creates a deep link.
    ///
    /// - Parameters:
    ///   - tab: The tab to select, or `nil` to stay on the selected one.
    ///   - path: The routes to push on the tab's root, or `nil` to keep the current path.
    ///   - route: The route to present once the path is set.
    ///   - option: How to present `route`. The default pushes it.
    public init(
        tab: T? = nil,
        path: [T]? = nil,
        presenting route: T? = nil,
        option: PresentationOption = .navigation
    ) {
        self.tab = tab
        self.path = path
        self.route = route
        self.option = option
    }
}
