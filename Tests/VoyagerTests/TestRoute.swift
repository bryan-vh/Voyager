import SwiftUI
import Voyager

enum TestRoute: DestinationRoute {
    case route1
    case route2
    case route3
    
    var destination: some View {
        Text(String(describing: self))
    }
}
