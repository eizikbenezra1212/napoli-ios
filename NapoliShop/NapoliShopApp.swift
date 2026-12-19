import SwiftUI

@main
struct NapoliShopApp: App {
    @StateObject private var store = ShopStore()

    var body: some Scene {
        WindowGroup {
            ShopRootView()
                .environmentObject(store)
                .environment(\.layoutDirection, .rightToLeft)
                .preferredColorScheme(.light)
        }
    }
}
