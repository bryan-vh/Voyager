import Foundation
import Observation

@MainActor
@Observable
public final class Router<T: Route> {
    
    public private(set) var root: T
    
    public var path: [T] = []
    
    private(set) var modal: Modal<T>?
    
    @ObservationIgnored private weak var parent: Router<T>?
    
    public init(root: T) {
        self.root = root
    }
    
    init(root: T, parent: Router<T>) {
        self.root = root
        self.parent = parent
    }
    
    public var presentedRoute: T? { modal?.router.root }
    
    public var presentedRouter: Router<T>? { modal?.router }
    
    /// `onDismiss` only applies to modals, not pushed routes.
    public func present(_ route: T, option: PresentationOption = .navigation, onDismiss: (() -> Void)? = nil) {
        guard option.kind != .navigation else {
            path.append(route)
            return
        }
        
        modal?.end()
        modal = Modal(route: route, option: option, parent: self, onDismiss: onDismiss)
    }
    
    public func updateRoot(_ route: T) {
        dismissModal()
        path.removeAll()
        root = route
    }
    
    /// Closes the presented modal, else pops, else closes the modal this router lives in.
    public func dismiss() {
        if modal != nil {
            dismissModal()
        } else if !path.isEmpty {
            path.removeLast()
        } else {
            dismissFlow()
        }
    }
    
    func dismissModal() {
        guard let modal else { return }
        modal.end()
        self.modal = nil
    }
    
    /// Closes the modal this router lives in.
    public func dismissFlow() {
        guard let parent, parent.modal?.router === self else { return }
        parent.dismissModal()
    }
    
    public func popToRoot() {
        path.removeAll()
    }
    
    public func open(_ deeplink: Deeplink<T>) {
        dismissModal()
        if let path = deeplink.path {
            self.path = path
        }
        if let route = deeplink.route {
            present(route, option: deeplink.option)
        }
    }
}
