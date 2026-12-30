import SwiftUI
import Voyager

enum AppRoute: DestinationRoute {
  case shop
  case cart
  case orders
  case order(Int)
  case receipt(Int)

  var destination: some View {
    switch self {
    case .shop: ShopView()
    case .cart: CartView()
    case .orders: OrdersView()
    case .order(let id): OrderView(id: id)
    case .receipt(let id): ReceiptView(id: id)
    }
  }
}
