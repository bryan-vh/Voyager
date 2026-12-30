import SwiftUI
import Voyager

struct ShopView: View {
  @Environment(Router<AppRoute>.self) private var router

  var body: some View {
    List {
      LabeledContent("Espresso beans", value: "$18")
      LabeledContent("Pour-over kettle", value: "$64")
      Button("View cart") {
        router.present(.cart, option: .sheet(detents: [.medium]))
      }
    }
    .navigationTitle("Shop")
  }
}

struct CartView: View {
  var body: some View {
    List {
      LabeledContent("Espresso beans", value: "$18")
    }
    .navigationTitle("Cart")
  }
}

struct OrdersView: View {
  var body: some View {
    List([42, 41, 40], id: \.self) { id in
      NavigationLink("Order #\(id)", value: AppRoute.order(id))
    }
    .navigationTitle("Orders")
  }
}

struct OrderView: View {
  let id: Int

  @Environment(Router<AppRoute>.self) private var router

  var body: some View {
    List {
      LabeledContent("Status", value: "Out for delivery")
      Button("Show receipt") {
        router.present(.receipt(id), option: .sheet(detents: [.medium]))
      }
    }
    .navigationTitle("Order #\(id)")
  }
}

struct ReceiptView: View {
  let id: Int

  @Environment(Router<AppRoute>.self) private var router

  var body: some View {
    List {
      LabeledContent("Total", value: "$18")
    }
    .navigationTitle("Receipt #\(id)")
    .toolbar {
      Button("Done") {
        router.dismiss()
      }
    }
  }
}
