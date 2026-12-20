import SwiftUI

@main
struct NapoliCourierApp: App {
    @StateObject private var store = CourierStore()

    var body: some Scene {
        WindowGroup {
            Group {
                if store.isLoggedIn {
                    CourierRootView()
                } else {
                    CourierLoginView()
                }
            }
            .environmentObject(store)
            .environment(\.layoutDirection, .rightToLeft)
            .preferredColorScheme(.light)
        }
    }
}
