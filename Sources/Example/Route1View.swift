//
//  Route1View.swift
//

import Voyager
import SwiftUI

struct Route1View: View {
    
    @Environment(Router<ExampleRoute>.self) private var router
    @Environment(\.openURL) private var openURL
    @State private var dismissCount = 0
    
    var body: some View {
        List {
            NavigationLink("Push detail 1", value: ExampleRoute.detail(1))
            Button("Present route 2 (sheet)") {
                router.present(.route2, option: .sheet(detents: [.medium, .large])) { dismissCount += 1 }
            }
            Button("Present route 2 (full screen)") {
                router.present(.route2, option: .fullscreenCover) { dismissCount += 1 }
            }
            Button("Present detail (popover)") {
                router.present(.detail(0), option: .popover) { dismissCount += 1 }
            }
            Button("Open voyager://detail/42") {
                openURL(URL(string: "voyager://detail/42")!)
            }
            Text("Modals dismissed: \(dismissCount)")
        }
        .navigationTitle("Route 1")
    }
}

#Preview {
    NavRouteView(router: Router<ExampleRoute>(root: .route1))
}
