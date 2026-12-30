# Voyager for SwiftUI

**One router for pushes, sheets, covers and tabs, and deep links that work from anywhere in your app.**

[![](https://img.shields.io/endpoint?url=https%3A%2F%2Fswiftpackageindex.com%2Fapi%2Fpackages%2Fbryan-vh%2FVoyager%2Fbadge%3Ftype%3Dswift-versions)](https://swiftpackageindex.com/bryan-vh/Voyager)
[![](https://img.shields.io/endpoint?url=https%3A%2F%2Fswiftpackageindex.com%2Fapi%2Fpackages%2Fbryan-vh%2FVoyager%2Fbadge%3Ftype%3Dplatforms)](https://swiftpackageindex.com/bryan-vh/Voyager)

<img src=".github/assets/demo.gif" alt="A deep link closes the cart sheet, switches to the Orders tab, pushes order 42 and presents its receipt" width="300">

A link arrives while the cart is open. Voyager closes the cart, switches tab, pushes the order and presents its receipt, all from one call:

```swift
router.open(Deeplink(tab: .orders, path: [.order(42)], presenting: .receipt(42), option: .sheet))
```

- **Navigate from any child view.** Push, present and dismiss through a router in the environment.
- **Every tab and modal gets its own router.** Sheets and full screen covers can push without affecting the screen below.
- **Type-safe routes.** Your destinations are cases of an enum.
- **Built on SwiftUI.** It uses `NavigationStack`, `TabView` and `@Observable`, with no other dependencies.

[Documentation](https://swiftpackageindex.com/bryan-vh/Voyager/documentation) · [Installation](#installation) · [Quick start](#quick-start) · [Compared with NavigationStack](#compared-with-navigationstack) · [Usage](#usage) · [Migrating from 1.x](#migrating-from-1x)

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

## Quick start

Define your routes, then hand a router to a route view:

```swift
import SwiftUI
import Voyager

enum AppRoute: DestinationRoute {
  case shop, orders, cart
  case order(Int)
  case receipt(Int)

  var destination: some View {
    switch self {
    case .shop: ShopView()
    case .orders: OrdersView()
    case .cart: CartView()
    case .order(let id): OrderView(id: id)
    case .receipt(let id): ReceiptView(id: id)
    }
  }
}

struct ContentView: View {
  @State private var router = TabRouter<AppRoute>(tabs: [.shop, .orders], selected: .shop)

  var body: some View {
    TabRouteView(router: router, tabItem: { route in
      switch route {
      case .shop: Label("Shop", systemImage: "bag")
      default: Label("Orders", systemImage: "shippingbox")
      }
    })
    .onOpenURL { url in
      // shop://orders/42
      guard url.host() == "orders", let id = Int(url.lastPathComponent) else { return }
      router.open(Deeplink(tab: .orders, path: [.order(id)], presenting: .receipt(id), option: .sheet))
    }
  }
}
```

Then navigate from any child view:

```swift
struct OrderView: View {
  let id: Int
  @Environment(Router<AppRoute>.self) private var router

  var body: some View {
    Button("Show receipt") {
      router.present(.receipt(id), option: .sheet)
    }
  }
}
```

## Compared with NavigationStack

SwiftUI can do all of this on its own. You keep a path and a sheet for each tab, and reset them yourself. Here's the same `ContentView` without Voyager:

```swift
struct ContentView: View {
  @State private var tab = AppRoute.shop
  @State private var shopPath: [AppRoute] = []
  @State private var ordersPath: [AppRoute] = []
  @State private var shopSheet: AppRoute?
  @State private var ordersSheet: AppRoute?

  var body: some View {
    TabView(selection: $tab) {
      NavigationStack(path: $shopPath) {
        ShopView()
          .navigationDestination(for: AppRoute.self) { $0.destination }
      }
      .sheet(item: $shopSheet) { route in
        NavigationStack { route.destination }
      }
      .tabItem { Label("Shop", systemImage: "bag") }
      .tag(AppRoute.shop)

      NavigationStack(path: $ordersPath) {
        OrdersView()
          .navigationDestination(for: AppRoute.self) { $0.destination }
      }
      .sheet(item: $ordersSheet) { route in
        NavigationStack { route.destination }
      }
      .tabItem { Label("Orders", systemImage: "shippingbox") }
      .tag(AppRoute.orders)
    }
    .onOpenURL { url in
      guard url.host() == "orders", let id = Int(url.lastPathComponent) else { return }
      shopSheet = nil
      tab = .orders
      ordersPath = [.order(id)]
      ordersSheet = .receipt(id)
    }
  }
}
```

You'd still need to pass those bindings to child views, and add more state for full screen covers, popovers and pushes inside a sheet.

| | SwiftUI alone | Voyager |
| --- | --- | --- |
| Push from a child view | Pass the path down, or use `NavigationLink` | `router.present(.order(42))` |
| Present a sheet or cover | State and a modifier for each kind | `router.present(.cart, option: .sheet)` |
| Push inside a sheet | Another stack and path | Included |
| Open a deep link | Reset each tab's state yourself | `router.open(_:)` |

**You may not need Voyager** if your app has one stack and a sheet or two, or doesn't need deep links. It also doesn't cover alerts, confirmation dialogs or `NavigationSplitView`; use SwiftUI's own APIs for those.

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
