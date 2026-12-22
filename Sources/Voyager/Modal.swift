import Foundation

@MainActor
final class Modal<T: Route>: Identifiable {
    
    let option: PresentationOption
    let router: Router<T>
    
    private var onDismiss: (() -> Void)?
    private var isEnded = false
    
    init(route: T, option: PresentationOption, parent: Router<T>, onDismiss: (() -> Void)?) {
        self.option = option
        self.router = Router(root: route, parent: parent, canPush: option.embedsNavigation)
        self.onDismiss = onDismiss
    }
    
    func end() {
        isEnded = true
        router.modal?.end()
    }
    
    /// Also called when the modal is merely covered, hence the `isEnded` check.
    func contentDidDisappear() {
        guard isEnded, let onDismiss else { return }
        self.onDismiss = nil
        onDismiss()
    }
}
