//
//  Route2View.swift
//

import Voyager
import SwiftUI

struct Route2View: View {
    
    @Environment(Router<ExampleRoute>.self) private var router
    
    var body: some View {
        List {
            Button("Push detail 2") {
                router.present(.detail(2))
            }
            Button("Dismiss") {
                router.dismiss()
            }
        }
        .navigationTitle("Route 2")
    }
}

#Preview {
    NavRouteView(router: Router<ExampleRoute>(root: .route2))
}
