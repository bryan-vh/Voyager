import SwiftUI

struct RouterHost<T: Route, Content: View>: View {
    
    @Bindable var router: Router<T>
    let embedsNavigation: Bool
    var bottomInset: CGFloat = 0
    let content: (T) -> Content
    
    var body: some View {
        base
            .sheet(item: modal(.sheet)) { modal in
                ModalHost(modal: modal, content: content)
            }
            .fullScreenCover(item: modal(.fullscreenCover)) { modal in
                ModalHost(modal: modal, content: content)
            }
            .popover(item: modal(.popover)) { modal in
                ModalHost(modal: modal, content: content)
            }
            .environment(router)
    }
    
    @ViewBuilder
    private var base: some View {
        if embedsNavigation {
            NavigationStack(path: $router.path) {
                insetContent(router.root)
                    .navigationDestination(for: T.self) { route in
                        insetContent(route)
                    }
            }
        } else {
            content(router.root)
        }
    }
    
    // NavigationStack and TabView don't pass on insets applied from outside.
    private func insetContent(_ route: T) -> some View {
        content(route)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                Color.clear.frame(height: bottomInset)
            }
    }
    
    private func modal(_ kind: PresentationOption.Kind) -> Binding<Modal<T>?> {
        // Read outside the binding so `body` observes it.
        let current = router.modal.flatMap { $0.option.kind == kind ? $0 : nil }
        return Binding {
            current
        } set: { newValue in
            // The modal may have been replaced already.
            guard newValue == nil, let current, router.modal === current else { return }
            router.dismissModal()
        }
    }
}

private struct ModalHost<T: Route, Content: View>: View {
    
    let modal: Modal<T>
    let content: (T) -> Content
    
    var body: some View {
        RouterHost(router: modal.router, embedsNavigation: modal.option.embedsNavigation, content: content)
            .presentationDetents(modal.option.detents)
            .presentationDragIndicator(modal.option.dragIndicator)
            .interactiveDismissDisabled(modal.option.isDismissDisabled)
            .onDisappear {
                modal.contentDidDisappear()
            }
    }
}
