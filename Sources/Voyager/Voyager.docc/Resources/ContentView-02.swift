import SwiftUI
import Voyager

struct ContentView: View {
  @State private var router = TabRouter<AppRoute>(tabs: [.shop, .orders], selected: .shop)

  var body: some View {
    TabRouteView(router: router, tabItem: { route in
      switch route {
      case .shop: Label("Shop", systemImage: "bag")
      default: Label("Orders", systemImage: "shippingbox")
      }
    })
  }
}
