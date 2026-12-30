import Foundation
import Observation

/// Controls one navigation stack and the modal presented over it.
///
/// Give a router to a ``NavRouteView`` or ``BaseRouteView``, then read it from the environment in any child view:
///
/// ```swift
/// @Environment(Router<AppRoute>.self) private var router
///
/// router.present(.order(42))
/// router.present(.cart, option: .sheet)
/// router.dismiss()
/// ```
///
/// Each tab and each modal has its own router. A child view always gets the one it's shown by, so pushing inside a sheet doesn't affect the screen below.
@MainActor
@Observable
public final class Router<T: Route> {
    
    /// The route at the bottom of the stack. Change it with ``updateRoot(_:)``.
    public private(set) var root: T
    
    /// The routes pushed on top of ``root``. Set it to replace the whole stack.
    public var path: [T] = []
    
    private(set) var modal: Modal<T>?
    
    @ObservationIgnored private weak var parent: Router<T>?
    @ObservationIgnored private var canPush = true
    
    /// Creates a router with an empty stack.
    ///
    /// - Parameter root: The route at the bottom of the stack.
    public init(root: T) {
        self.root = root
    }
    
    init(root: T, parent: Router<T>, canPush: Bool) {
        self.root = root
        self.parent = parent
        self.canPush = canPush
    }
    
    /// The route that the presented modal opened with, or `nil` if there is no modal.
    public var presentedRoute: T? { modal?.router.root }
    
    /// The router of the presented modal, or `nil` if there is no modal.
    public var presentedRouter: Router<T>? { modal?.router }
    
    /// Pushes a route, or presents it in a modal.
    ///
    /// Presenting a modal replaces the one this router already presents. Pushes are ignored in modals without a navigation stack, such as popovers.
    ///
    /// - Parameters:
    ///   - route: The route to show.
    ///   - option: How to show the route. The default pushes it.
    ///   - onDismiss: Runs once the modal has gone, however it was dismissed. Not used for pushes.
    public func present(_ route: T, option: PresentationOption = .navigation, onDismiss: (() -> Void)? = nil) {
        guard option.kind != .navigation else {
            if canPush {
                path.append(route)
            }
            return
        }
        
        modal?.end()
        modal = Modal(route: route, option: option, parent: self, onDismiss: onDismiss)
    }
    
    /// Replaces the root, clearing the path and closing any presented modal.
    public func updateRoot(_ route: T) {
        dismissModal()
        path.removeAll()
        root = route
    }
    
    /// Goes back one step.
    ///
    /// Closes the presented modal. If there is none, it pops the last route, and if the path is empty, it closes the modal this router belongs to. Otherwise, it does nothing.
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
    
    /// Closes the modal this router belongs to, however many routes were pushed inside it.
    ///
    /// Does nothing if the router isn't in a modal.
    public func dismissFlow() {
        guard let parent, parent.modal?.router === self else { return }
        parent.dismissModal()
    }
    
    /// Clears the path. A presented modal stays open.
    public func popToRoot() {
        path.removeAll()
    }
    
    /// Closes any presented modal, then applies the deep link's path and route.
    ///
    /// The link's ``Deeplink/tab`` is ignored. To switch tabs, use ``TabRouter/open(_:)``.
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
