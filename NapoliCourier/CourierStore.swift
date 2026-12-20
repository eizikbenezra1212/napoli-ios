import Foundation
import SwiftUI

@MainActor
final class CourierStore: ObservableObject {
    @AppStorage("napoli_courier_phone") var savedPhone: String = ""
    @AppStorage("napoli_courier_name") var savedName: String = ""

    @Published var isLoggedIn: Bool = false
    @Published var isActive: Bool = true
    @Published var activeOrders: [Order] = []
    @Published var deliveredOrders: [Order] = []
    @Published var isLoading: Bool = false
    @Published var isBusyAction: Bool = false
    @Published var errorMessage: String?
    @Published var lastSyncText: String = ""

    init() {
        let normalized = NapoliTheme.normalizePhone(savedPhone)
        if normalized.count >= 9 {
            savedPhone = normalized
            isLoggedIn = true
        }
    }

    func login(phone: String, name: String) async {
        let normalized = NapoliTheme.normalizePhone(phone)
        guard normalized.count >= 9 else {
            errorMessage = "יש להזין מספר טלפון תקין (לפחות 9 ספרות)"
            return
        }
        isLoading = true
        errorMessage = nil
        do {
            let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
            let res = try await NapoliAPI.shared.registerCourier(phone: normalized, name: trimmedName.isEmpty ? nil : trimmedName)
            savedPhone = res.courier.phone
            savedName = res.courier.name
            isActive = res.courier.active
            isLoggedIn = true
            await loadOrders(silent: true)
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    func logout() {
        savedPhone = ""
        savedName = ""
        isLoggedIn = false
        isActive = true
        activeOrders = []
        deliveredOrders = []
        errorMessage = nil
    }

    func loadOrders(silent: Bool = false) async {
        let phone = NapoliTheme.normalizePhone(savedPhone)
        guard phone.count >= 9 else { return }
        if !silent { isLoading = true }
        do {
            let res = try await NapoliAPI.shared.fetchCourierOrders(phone: phone)
            // Strict defense-in-depth: delivery orders only
            activeOrders = res.activeOrders.filter { $0.isDelivery }
            deliveredOrders = res.deliveredOrders.filter { $0.isDelivery }
            isActive = res.courier.active
            if !res.courier.name.isEmpty {
                savedName = res.courier.name
            }
            lastSyncText = NapoliTheme.formatTime(res.serverTime)
            errorMessage = nil
        } catch {
            if !silent {
                errorMessage = error.localizedDescription
            }
        }
        if !silent { isLoading = false }
    }

    func setAvailability(_ active: Bool) async {
        let phone = NapoliTheme.normalizePhone(savedPhone)
        guard phone.count >= 9 else { return }
        isBusyAction = true
        do {
            let res = try await NapoliAPI.shared.updateCourier(phone: phone, active: active)
            isActive = res.courier.active
            await loadOrders(silent: true)
        } catch {
            errorMessage = error.localizedDescription
        }
        isBusyAction = false
    }

    func markOutForDelivery(orderId: String) async {
        isBusyAction = true
        do {
            _ = try await NapoliAPI.shared.updateOrder(id: orderId, status: .outForDelivery)
            await loadOrders(silent: true)
        } catch {
            errorMessage = error.localizedDescription
        }
        isBusyAction = false
    }

    func markDelivered(orderId: String) async {
        isBusyAction = true
        do {
            _ = try await NapoliAPI.shared.updateOrder(id: orderId, status: .completed)
            await loadOrders(silent: true)
        } catch {
            errorMessage = error.localizedDescription
        }
        isBusyAction = false
    }
}
