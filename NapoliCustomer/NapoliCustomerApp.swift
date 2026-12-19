import SwiftUI

@main
struct NapoliCustomerApp: App {
    @StateObject private var store = CustomerStore()

    var body: some Scene {
        WindowGroup {
            CustomerRootView()
                .environmentObject(store)
                .environment(\.layoutDirection, .rightToLeft)
                .preferredColorScheme(.light)
        }
    }
}
