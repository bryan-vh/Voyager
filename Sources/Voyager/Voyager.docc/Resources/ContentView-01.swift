import SwiftUI
import Voyager

struct ContentView: View {
  @State private var router = TabRouter<AppRoute>(tabs: [.shop, .orders], selected: .shop)

  var body: some View {
    Text("Shop")
  }
}
