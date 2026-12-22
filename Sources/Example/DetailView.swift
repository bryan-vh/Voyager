//
//  DetailView.swift
//

import Voyager
import SwiftUI

struct DetailView: View {
    
    let number: Int
    
    @Environment(Router<ExampleRoute>.self) private var router
    
    var body: some View {
        VStack(spacing: 16) {
            Text("Detail \(number)")
            Button("Push detail \(number + 1)") {
                router.present(.detail(number + 1))
            }
            Button("Pop to root") {
                router.popToRoot()
            }
            Button("Close flow") {
                router.dismissFlow()
            }
        }
        .padding()
        .navigationTitle("Detail \(number)")
    }
}

#Preview {
    NavRouteView(router: Router<ExampleRoute>(root: .detail(1)))
}
