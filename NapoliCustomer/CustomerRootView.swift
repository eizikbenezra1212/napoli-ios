import SwiftUI

struct CustomerRootView: View {
    @EnvironmentObject var store: CustomerStore

    var body: some View {
        TabView(selection: $store.selectedTab) {
            MenuView()
                .tabItem {
                    Label("תפריט", systemImage: "fork.knife.circle.fill")
                }
                .tag(0)

            CartCheckoutView()
                .tabItem {
                    Label("סל קניות", systemImage: "bag.fill")
                }
                .badge(store.cartItemCount > 0 ? store.cartItemCount : 0)
                .tag(1)

            OrderTrackingView()
                .tabItem {
                    Label("מעקב הזמנה", systemImage: "clock.badge.checkmark.fill")
                }
                .tag(2)
        }
        .tint(NapoliTheme.crimson)
        .task {
            await store.loadMenu()
            await store.refreshTrackedOrders()
        }
    }
}
