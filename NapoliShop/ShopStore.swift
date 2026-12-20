import Foundation
import SwiftUI
import AudioToolbox

@MainActor
final class ShopStore: ObservableObject {
    @Published var orders: [Order] = []
    @Published var summary: OrdersSummary = OrdersSummary(activeCount: 0, todayCount: 0, todayRevenueNIS: 0)
    @Published var categories: [MenuCategory] = []
    @Published var menuItems: [MenuItem] = []
    @Published var couriers: [CourierSummary] = []
    @Published var unassignedDeliveryCount: Int = 0

    @Published var isMuted: Bool = false
    @Published var isLoadingOrders: Bool = false
    @Published var isLoadingMenu: Bool = false
    @Published var isLoadingCouriers: Bool = false
    @Published var lastSyncText: String = ""
    @Published var errorMessage: String?

    private var knownNewOrderIDs: Set<String> = []
    private var hasCompletedInitialLoad: Bool = false

    func loadOrders(silent: Bool = false) async {
        if !silent { isLoadingOrders = true }
        do {
            let res = try await NapoliAPI.shared.fetchOrders()
            let currentNewIDs = Set(res.orders.filter { $0.status == .new }.map { $0.id })
            if hasCompletedInitialLoad {
                let arrived = currentNewIDs.subtracting(knownNewOrderIDs)
                if !arrived.isEmpty && !isMuted {
                    AudioServicesPlaySystemSound(1007)
                }
            }
            knownNewOrderIDs = currentNewIDs
            hasCompletedInitialLoad = true
            orders = res.orders
            summary = res.summary
            lastSyncText = NapoliTheme.formatTime(res.serverTime)
            errorMessage = nil
        } catch {
            if !silent {
                errorMessage = error.localizedDescription
            }
        }
        if !silent { isLoadingOrders = false }
    }

    func loadCouriers(silent: Bool = false) async {
        if !silent { isLoadingCouriers = true }
        do {
            let res = try await NapoliAPI.shared.fetchCouriers()
            couriers = res.couriers
            unassignedDeliveryCount = res.unassignedDeliveryCount
        } catch {
            if !silent {
                errorMessage = error.localizedDescription
            }
        }
        if !silent { isLoadingCouriers = false }
    }

    func distributeUnassignedOrders() async {
        do {
            _ = try await NapoliAPI.shared.distributeOrders()
            await loadOrders(silent: true)
            await loadCouriers(silent: true)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func assignOrder(orderId: String, courierPhone: String?) async {
        do {
            let updated = try await NapoliAPI.shared.assignOrder(id: orderId, courierPhone: courierPhone)
            if let idx = orders.firstIndex(where: { $0.id == orderId }) {
                orders[idx] = updated
            }
            await loadCouriers(silent: true)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func loadMenu() async {
        isLoadingMenu = true
        do {
            let res = try await NapoliAPI.shared.fetchMenu()
            categories = res.categories
            menuItems = res.items
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoadingMenu = false
    }

    func updateOrderStatus(orderId: String, status: OrderStatus, prepMinutes: Int? = nil) async {
        do {
            let updated = try await NapoliAPI.shared.updateOrder(id: orderId, status: status, prepMinutes: prepMinutes)
            if let idx = orders.firstIndex(where: { $0.id == orderId }) {
                orders[idx] = updated
            }
            await loadOrders(silent: true)
            await loadCouriers(silent: true)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func toggleAvailability(item: MenuItem) async {
        do {
            let updated = try await NapoliAPI.shared.patchMenuItem(id: item.id, available: !item.available)
            if let idx = menuItems.firstIndex(where: { $0.id == item.id }) {
                menuItems[idx] = updated
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func updateItemPricing(itemId: String, price: Int?, variantPrices: [String: Int]?) async {
        do {
            let updated = try await NapoliAPI.shared.patchMenuItem(
                id: itemId,
                price: price,
                variantPrices: variantPrices
            )
            if let idx = menuItems.firstIndex(where: { $0.id == itemId }) {
                menuItems[idx] = updated
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
