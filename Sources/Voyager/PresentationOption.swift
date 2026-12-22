import SwiftUI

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
    
    public static let navigation = PresentationOption(kind: .navigation)
    public static let sheet = PresentationOption(kind: .sheet)
    public static let fullscreenCover = PresentationOption(kind: .fullscreenCover)
    public static let popover = PresentationOption(kind: .popover, embedsNavigation: false)
    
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
    
    public static func fullscreenCover(embedsNavigation: Bool) -> PresentationOption {
        PresentationOption(kind: .fullscreenCover, embedsNavigation: embedsNavigation)
    }
}
