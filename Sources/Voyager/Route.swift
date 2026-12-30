import SwiftUI

/// A screen your app can navigate to, usually a case of an enum.
///
/// Conform to `Route` directly to keep views out of the enum, and pass a content closure to the route view. Otherwise, conform to ``DestinationRoute``.
///
/// ```swift
/// enum AppRoute: Route {
///   case shop
///   case order(Int)
/// }
/// ```
public protocol Route: Hashable, Identifiable {}

public extension Route {
    var id: Self { self }
}

/// A route that builds its own view.
///
/// Route views use ``destination`` automatically, so they don't need a content closure.
///
/// ```swift
/// enum AppRoute: DestinationRoute {
///   case shop
///   case order(Int)
///
///   var destination: some View {
///     switch self {
///     case .shop: ShopView()
///     case .order(let id): OrderView(id: id)
///     }
///   }
/// }
/// ```
public protocol DestinationRoute: Route {
    associatedtype Destination: View
    
    /// The view to show for this route.
    @MainActor @ViewBuilder
    var destination: Destination { get }
}
