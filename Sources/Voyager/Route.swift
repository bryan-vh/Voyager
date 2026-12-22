import SwiftUI

public protocol Route: Hashable, Identifiable {}

public extension Route {
    var id: Self { self }
}

public protocol DestinationRoute: Route {
    associatedtype Destination: View
    
    @MainActor @ViewBuilder
    var destination: Destination { get }
}
