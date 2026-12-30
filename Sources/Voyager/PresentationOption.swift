import SwiftUI

/// How a router shows a route: pushed, or in a sheet, full screen cover or popover.
///
/// ```swift
/// router.present(.cart, option: .sheet(detents: [.medium, .large]))
/// ```
public struct PresentationOption: Hashable, Sendable {
    
    enum Kind: Hashable, Sendable {
        case navigation
        case sheet
        case fullscreenCover
        case popover
    }
    
    var kind: Kind
    var embedsNavigation = true
    var detents: Set<PresentationDetent> = []
    var dragIndicator: Visibility = .automatic
    var isDismissDisabled = false
    
    /// Pushes the route onto the navigation stack.
    public static let navigation = PresentationOption(kind: .navigation)
    /// Presents the route in a sheet with its own navigation stack.
    public static let sheet = PresentationOption(kind: .sheet)
    /// Presents the route in a full screen cover with its own navigation stack.
    public static let fullscreenCover = PresentationOption(kind: .fullscreenCover)
    /// Presents the route in a popover.
    ///
    /// Popovers have no navigation stack, so pushing inside one does nothing.
    ///
    /// > Note: On iPad, the popover isn't anchored to the button that opened it. Use SwiftUI's own `popover` modifier there.
    public static let popover = PresentationOption(kind: .popover, embedsNavigation: false)
    
    /// Presents the route in a customized sheet.
    ///
    /// Set detents here, because SwiftUI ignores `presentationDetents` set inside the presented view when it's in a ``TabRouteView``.
    ///
    /// - Parameters:
    ///   - detents: The heights the sheet can rest at. Leave it empty for the system default.
    ///   - dragIndicator: Whether to show the drag indicator.
    ///   - isDismissDisabled: Whether to stop people from swiping the sheet away. Routers can still dismiss it.
    ///   - embedsNavigation: Whether the sheet gets its own navigation stack. Without one, pushes inside it are ignored.
    public static func sheet(
        detents: Set<PresentationDetent> = [],
        dragIndicator: Visibility = .automatic,
        isDismissDisabled: Bool = false,
        embedsNavigation: Bool = true
    ) -> PresentationOption {
        PresentationOption(
            kind: .sheet,
            embedsNavigation: embedsNavigation,
            detents: detents,
            dragIndicator: dragIndicator,
            isDismissDisabled: isDismissDisabled
        )
    }
    
    /// Presents the route in a full screen cover, with or without its own navigation stack.
    ///
    /// - Parameter embedsNavigation: Whether the cover gets its own navigation stack. Without one, pushes inside it are ignored.
    public static func fullscreenCover(embedsNavigation: Bool) -> PresentationOption {
        PresentationOption(kind: .fullscreenCover, embedsNavigation: embedsNavigation)
    }
}
