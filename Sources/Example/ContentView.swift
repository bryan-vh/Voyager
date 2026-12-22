//
//  ContentView.swift
//  Example
//
//  Created by Bryan Van Horn on 2/26/24.
//

import Voyager
import SwiftUI

enum ExampleRoute: DestinationRoute {
    case route1
    case route2
    case detail(Int)
    
    var destination: some View {
        switch self {
        case .route1: Route1View()
        case .route2: Route2View()
        case .detail(let number): DetailView(number: number)
        }
    }
}

struct ContentView: View {
    
    @State private var router = TabRouter<ExampleRoute>(tabs: [.route1, .route2], selected: .route1)
    
    var body: some View {
        TabRouteView(router: router, tabItem: { route in
            switch route {
            case .route1: Label("Route 1", systemImage: "1.circle")
            case .route2: Label("Route 2", systemImage: "2.circle")
            case .detail: EmptyView()
            }
        })
        .onOpenURL { url in
            if let deeplink = Deeplink(url: url) {
                router.open(deeplink)
            }
        }
    }
}

extension Deeplink<ExampleRoute> {
    
    init?(url: URL) {
        guard url.host() == "detail", let number = Int(url.lastPathComponent) else { return nil }
        self.init(tab: .route2, path: [.detail(number)])
    }
}

#Preview {
    ContentView()
}
