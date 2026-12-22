import Foundation

public struct Deeplink<T: Route> {
    
    public var tab: T?
    /// `nil` keeps the current path.
    public var path: [T]?
    public var route: T?
    public var option: PresentationOption
    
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
