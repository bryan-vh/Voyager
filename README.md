[![](https://img.shields.io/endpoint?url=https%3A%2F%2Fswiftpackageindex.com%2Fapi%2Fpackages%2Fbryan-vh%2FVoyager%2Fbadge%3Ftype%3Dswift-versions)](https://swiftpackageindex.com/bryan-vh/Voyager)
[![](https://img.shields.io/endpoint?url=https%3A%2F%2Fswiftpackageindex.com%2Fapi%2Fpackages%2Fbryan-vh%2FVoyager%2Fbadge%3Ftype%3Dplatforms)](https://swiftpackageindex.com/bryan-vh/Voyager)

<img src="https://images.ctfassets.net/ooa29xqb8tix/6MFFWO1k38yxTrLKRZ26e8/2c07fa6c2c4653bfae00dd87625d6e56/swift-logo.png?w=400&q=50" alt="Voyager" width="200">

> Lightweight framework for navigation & routing in SwiftUI

# Voyager

**Voyager** empowers developers to power their SwiftUI-based apps with routing that not only applies to navigation, but also tabs.

## Installation

In Xcode add the dependency to your project via *File > Add Packages > Search or Enter Package URL* and use the following url:
```
https://github.com/bryan-vh/Voyager.git
```

Or add it to your `Package.swift`:
```swift
.package(url: "https://github.com/bryan-vh/Voyager.git", from: "2.0.0")
```

Once added, import the package in your code:
```swift
import Voyager
```

Voyager 2 requires iOS 17 and Xcode 16. If you need iOS 16, stay on 1.x. If you're upgrading, see [Migrating from 1.x](#migrating-from-1x).

## Usage

### Route
```swift
enum ExampleRoute: DestinationRoute {
  case route1
  case route2(String)

  var destination: some View {
    switch self {
    case .route1: Route1View()
    case .route2(let name): Route2View(name: name)
    }
  }
}
```

To keep views out of the enum, conform to `Route` instead and pass a content closure to the route view.

### NavRouteView
```swift
@State private var router = Router<ExampleRoute>(root: .route1)

NavRouteView(router: router)
```

Uses NavigationStack under the hood, so `NavigationLink(value:)` works in child views. Use `BaseRouteView` if you don't need navigation.

### TabRouteView
```swift
@State private var router = TabRouter<ExampleRoute>(tabs: [.route1, .route2("Tab")], selected: .route1)

TabRouteView(router: router, tabItem: { route in
  // Design a label for your tab item
})
```

Each tab has its own navigation. To use a custom tab bar, pass `tabBar` instead of `tabItem`:

```swift
TabRouteView(router: router, tabBar: { ExampleTabBar() })

struct ExampleTabBar: View {
  @Environment(TabRouter<ExampleRoute>.self) private var router

  var body: some View {
    HStack {
      ForEach(router.tabs) { tab in
        Button(String(describing: tab)) { router.selected = tab }
      }
    }
  }
}
```

### Router
```swift
@Environment(Router<ExampleRoute>.self) private var router

router.present(.route1)  // Push
router.present(.route1, option: .sheet(detents: [.medium, .large]))
router.present(.route1, option: .fullscreenCover) {
  // Runs once the cover is dismissed
}

router.dismiss()      // Go back one step
router.dismissFlow()  // Close the modal you're in
router.popToRoot()

router.path = [.route1]     // Replace the stack
router.updateRoot(.route1)  // Replace the root
```

You can access a router in any child view of a route view.

Each modal has its own router. Sheets and full screen covers also get their own navigation stack. Popovers don't, so pushing inside one does nothing.

Set detents through `option`. SwiftUI ignores `.presentationDetents` set inside the presented view when it's in a `TabRouteView`.

On iPad, `.popover` isn't anchored to the button that opened it. Use SwiftUI's own `.popover` there for now.

### Deeplink
```swift
TabRouteView(router: router, tabItem: { ... })
  .onOpenURL { url in
    router.open(Deeplink(tab: .route1, path: [.route2(url.lastPathComponent)]))
  }
```

`open` closes any modal in the way, selects the tab, sets the path, and can present a route on top. It works the same for notifications and widgets.

## Migrating from 1.x

- `BaseVoyagerView`, `NavVoyagerView` and `TabVoyagerView` are now `BaseRouteView`, `NavRouteView` and `TabRouteView`.
- Replace `@StateObject` with `@State`, and `@EnvironmentObject` with `@Environment(Router<ExampleRoute>.self)`.
- Modals include a navigation stack. Remove your own, or present with `embedsNavigation: false`.
- `present` still pushes by default. `dismiss(_:)` no longer takes an option. `dismiss()` goes back one step.
- `DeeplinkHandler` is gone. Parse URLs in `onOpenURL` and pass a `Deeplink` to `router.open(_:)`.
- `shouldUseCustomTabBar` is gone. Pass `tabItem` or `tabBar`.
- `updateSelectedTab(_:)` is gone. Set `selected` instead.

## License
[MIT License](LICENSE)
