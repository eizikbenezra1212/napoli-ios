import Foundation
import SwiftUI

@MainActor
final class CustomerStore: ObservableObject {
    @Published var categories: [MenuCategory] = []
    @Published var items: [MenuItem] = []
    @Published var toppingsA: [String] = []
    @Published var toppingsB: [String] = []
    @Published var pastaSauces: [String] = []
    @Published var saladExtraSauces: [String] = []

    @Published var cart: [CartItem] = []
    @Published var trackedOrders: [Order] = []
    @Published var selectedTab: Int = 0

    @Published var isLoadingMenu: Bool = false
    @Published var isSubmittingOrder: Bool = false
    @Published var errorMessage: String?

    private let trackedIDsKey = "napoli_tracked_order_ids"
    private var trackedIDs: [String] {
        get { UserDefaults.standard.stringArray(forKey: trackedIDsKey) ?? [] }
        set { UserDefaults.standard.set(Array(newValue.prefix(15)), forKey: trackedIDsKey) }
    }

    var cartItemCount: Int {
        cart.reduce(0) { $0 + $1.quantity }
    }

    var cartTotalNIS: Int {
        cart.reduce(0) { $0 + $1.lineTotal }
    }

    func loadMenu() async {
        isLoadingMenu = true
        errorMessage = nil
        do {
            let res = try await NapoliAPI.shared.fetchMenu()
            categories = res.categories
            items = res.items
            toppingsA = res.toppingsA
            toppingsB = res.toppingsB
            pastaSauces = res.pastaSauces
            saladExtraSauces = res.saladExtraSauces
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoadingMenu = false
    }

    func addToCart(_ item: CartItem) {
        cart.append(item)
    }

    func updateQuantity(for itemId: UUID, delta: Int) {
        guard let idx = cart.firstIndex(where: { $0.id == itemId }) else { return }
        let next = cart[idx].quantity + delta
        if next <= 0 {
            cart.remove(at: idx)
        } else {
            cart[idx].quantity = next
        }
    }

    func removeFromCart(at offsets: IndexSet) {
        cart.remove(atOffsets: offsets)
    }

    func clearCart() {
        cart.removeAll()
    }

    func submitOrder(
        customerName: String,
        customerPhone: String,
        orderType: String,
        address: String,
        notes: String,
        paymentMethod: String
    ) async -> Order? {
        guard !cart.isEmpty else { return nil }
        isSubmittingOrder = true
        errorMessage = nil
        defer { isSubmittingOrder = false }

        let req = CreateOrderRequest(
            customerName: customerName.trimmingCharacters(in: .whitespacesAndNewlines),
            customerPhone: customerPhone.trimmingCharacters(in: .whitespacesAndNewlines),
            orderType: orderType,
            address: orderType == "delivery" ? address.trimmingCharacters(in: .whitespacesAndNewlines) : "",
            notes: notes.trimmingCharacters(in: .whitespacesAndNewlines),
            paymentMethod: paymentMethod,
            items: cart.map { $0.toPayload() },
            totalNIS: cartTotalNIS
        )

        do {
            let created = try await NapoliAPI.shared.createOrder(req)
            var ids = trackedIDs
            ids.removeAll { $0 == created.id }
            ids.insert(created.id, at: 0)
            trackedIDs = ids
            trackedOrders.removeAll { $0.id == created.id }
            trackedOrders.insert(created, at: 0)
            cart.removeAll()
            selectedTab = 2
            return created
        } catch {
            errorMessage = error.localizedDescription
            return nil
        }
    }

    func refreshTrackedOrders() async {
        let ids = trackedIDs
        guard !ids.isEmpty else { return }
        var refreshed: [Order] = []
        for id in ids {
            if let order = try? await NapoliAPI.shared.fetchOrder(id: id) {
                refreshed.append(order)
            }
        }
        if !refreshed.isEmpty {
            trackedOrders = refreshed
        }
    }
}
