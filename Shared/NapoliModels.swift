import SwiftUI

struct RestaurantInfo: Codable {
    let name: String
    let subtitle: String
    let phone: String
    let doughNote: String
}

struct MenuCategory: Codable, Identifiable, Hashable {
    let id: String
    let name: String
    let icon: String
}

struct MenuVariant: Codable, Identifiable, Hashable {
    let id: String
    let label: String
    let price: Int
}

struct MenuItem: Codable, Identifiable, Hashable {
    let id: String
    let categoryId: String
    let name: String
    let description: String
    let price: Int
    let variants: [MenuVariant]?
    let customizationType: String
    let available: Bool

    var displayPriceText: String {
        if let variants = variants, variants.count > 1 {
            let minP = variants.map { $0.price }.min() ?? price
            return "החל מ־₪\(minP)"
        }
        return NapoliTheme.formatNIS(price)
    }
}

struct MenuResponse: Codable {
    let restaurant: RestaurantInfo
    let categories: [MenuCategory]
    let items: [MenuItem]
    let toppingsA: [String]
    let toppingsB: [String]
    let pastaSauces: [String]
    let saladExtraSauces: [String]
    let updatedAt: String
}

struct MenuItemPatchResponse: Codable {
    let item: MenuItem
}

enum OrderStatus: String, Codable, CaseIterable, Identifiable {
    case new = "new"
    case preparing = "preparing"
    case ready = "ready"
    case outForDelivery = "out_for_delivery"
    case completed = "completed"
    case cancelled = "cancelled"

    var id: String { rawValue }

    var hebrewLabel: String {
        switch self {
        case .new: return "הזמנה חדשה"
        case .preparing: return "בהכנה"
        case .ready: return "מוכנה לאיסוף"
        case .outForDelivery: return "יצאה למשלוח"
        case .completed: return "הושלמה"
        case .cancelled: return "בוטלה"
        }
    }

    var shortBadgeColor: Color {
        switch self {
        case .new: return NapoliTheme.crimson
        case .preparing: return NapoliTheme.gold
        case .ready, .outForDelivery: return NapoliTheme.basil
        case .completed: return NapoliTheme.mutedText
        case .cancelled: return Color.gray
        }
    }

    var stepIndex: Int {
        switch self {
        case .new: return 0
        case .preparing: return 1
        case .ready, .outForDelivery: return 2
        case .completed: return 3
        case .cancelled: return -1
        }
    }
}

struct OrderItemPayload: Codable, Identifiable, Hashable {
    let id: String
    let menuItemId: String
    let name: String
    let variantLabel: String?
    let options: [String]
    let notes: String
    let quantity: Int
    let unitPrice: Int
    let lineTotal: Int
}

struct Order: Codable, Identifiable, Hashable {
    let id: String
    let customerName: String
    let customerPhone: String
    let orderType: String
    let address: String
    let notes: String
    let paymentMethod: String
    let items: [OrderItemPayload]
    let totalNIS: Int
    let status: OrderStatus
    let prepMinutes: Int?
    let courierPhone: String?
    let courierName: String?
    let assignedAt: String?
    let pickedUpAt: String?
    let deliveredAt: String?
    let createdAt: String
    let updatedAt: String

    var isDelivery: Bool { orderType == "delivery" }

    var orderTypeHebrew: String {
        isDelivery ? "משלוח" : "איסוף עצמי"
    }

    var paymentMethodHebrew: String {
        switch paymentMethod {
        case "credit": return "אשראי"
        case "bit": return "ביט"
        default: return "מזומן"
        }
    }

    var assignedCourierLabel: String? {
        guard let phone = courierPhone, !phone.isEmpty else { return nil }
        let name = (courierName ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        return name.isEmpty ? phone : "\(name) (\(phone))"
    }
}

struct OrdersSummary: Codable {
    let activeCount: Int
    let todayCount: Int
    let todayRevenueNIS: Int
}

struct OrdersResponse: Codable {
    let orders: [Order]
    let summary: OrdersSummary
    let serverTime: String
}

struct SingleOrderResponse: Codable {
    let order: Order
}

struct CreateOrderRequest: Codable {
    let customerName: String
    let customerPhone: String
    let orderType: String
    let address: String
    let notes: String
    let paymentMethod: String
    let items: [OrderItemPayload]
    let totalNIS: Int
}

struct CartItem: Identifiable, Hashable {
    let id: UUID
    let menuItemId: String
    let name: String
    let variantLabel: String?
    let options: [String]
    let notes: String
    var quantity: Int
    let unitPrice: Int

    var lineTotal: Int { unitPrice * quantity }

    func toPayload() -> OrderItemPayload {
        OrderItemPayload(
            id: id.uuidString,
            menuItemId: menuItemId,
            name: name,
            variantLabel: variantLabel,
            options: options,
            notes: notes,
            quantity: quantity,
            unitPrice: unitPrice,
            lineTotal: lineTotal
        )
    }
}

// MARK: - Courier Models

struct CourierSummary: Codable, Identifiable, Hashable {
    var id: String { phone }
    let phone: String
    let name: String
    let active: Bool
    let createdAt: String?
    let lastSeenAt: String?
    let lastAssignedAt: String?
    let activeOrdersCount: Int
    let deliveredCount: Int
    let activeOrders: [Order]?
    let deliveredOrders: [Order]?

    var displayTitle: String {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? phone : "\(trimmed) · \(phone)"
    }
}

struct CouriersResponse: Codable {
    let couriers: [CourierSummary]
    let unassignedDeliveryCount: Int
    let serverTime: String
}

struct CourierRegisterResponse: Codable {
    let courier: CourierSummary
    let assignedCount: Int
    let serverTime: String
}

struct CourierOrdersCounts: Codable {
    let active: Int
    let delivered: Int
}

struct CourierOrdersResponse: Codable {
    let courier: CourierSummary
    let activeOrders: [Order]
    let deliveredOrders: [Order]
    let counts: CourierOrdersCounts
    let serverTime: String
}

struct DistributeOrdersResponse: Codable {
    let assignedCount: Int
    let orders: [Order]
    let serverTime: String
}
