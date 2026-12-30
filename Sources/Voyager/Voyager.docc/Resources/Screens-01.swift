import SwiftUI

struct ShopView: View {
  var body: some View {
    Text("Shop")
  }
}

struct CartView: View {
  var body: some View {
    Text("Cart")
  }
}

struct OrdersView: View {
  var body: some View {
    Text("Orders")
  }
}

struct OrderView: View {
  let id: Int

  var body: some View {
    Text("Order \(id)")
  }
}

struct ReceiptView: View {
  let id: Int

  var body: some View {
    Text("Receipt \(id)")
  }
}
