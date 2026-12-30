# ``Voyager``

One router for pushes, sheets, covers and tabs, and deep links that work from anywhere in your app.

## Overview

List your screens in an enum, give a router to a route view, and navigate from any child view:

```swift
@Environment(Router<AppRoute>.self) private var router

router.present(.order(42))               // Push
router.present(.cart, option: .sheet)    // Present
router.dismiss()                         // Go back one step
```

Every tab and modal gets its own ``Router``, so pushing inside a sheet doesn't affect the screen below. A ``Deeplink`` closes any modal in the way, selects a tab, sets its path and presents a route, all in one call.

Voyager is built on `NavigationStack`, `TabView` and Observation, and requires iOS 17.

New to Voyager? Start with <doc:Building-a-Shop-with-Deep-Links>. Coming from 1.x? See the [migration notes](https://github.com/bryan-vh/Voyager#migrating-from-1x).

## Topics

### Essentials

- <doc:Tutorials>
- ``DestinationRoute``
- ``Route``

### Navigating

- ``Router``
- ``TabRouter``
- ``PresentationOption``

### Showing routes

- ``TabRouteView``
- ``NavRouteView``
- ``BaseRouteView``

### Deep linking

- ``Deeplink``
