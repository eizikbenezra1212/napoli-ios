import Foundation

enum NapoliAPIError: LocalizedError {
    case invalidURL
    case serverError(Int, String)
    case decodingError

    var errorDescription: String? {
        switch self {
        case .invalidURL: return "כתובת שרת לא תקינה"
        case .serverError(let code, let msg): return "שגיאת שרת (\(code)): \(msg)"
        case .decodingError: return "שגיאה בקריאת הנתונים מהשרת"
        }
    }
}

final class NapoliAPI {
    static let shared = NapoliAPI()
    private let baseURL = "https://napoli-api.eizikbenezra9191.workers.dev"
    private let session: URLSession

    private init() {
        let cfg = URLSessionConfiguration.default
        cfg.timeoutIntervalForRequest = 15
        cfg.timeoutIntervalForResource = 25
        cfg.requestCachePolicy = .reloadIgnoringLocalCacheData
        self.session = URLSession(configuration: cfg)
    }

    private func request<T: Decodable>(
        path: String,
        method: String = "GET",
        body: Data? = nil
    ) async throws -> T {
        guard let url = URL(string: baseURL + path) else {
            throw NapoliAPIError.invalidURL
        }
        var req = URLRequest(url: url)
        req.httpMethod = method
        req.setValue("application/json; charset=utf-8", forHTTPHeaderField: "Content-Type")
        req.httpBody = body

        let (data, resp) = try await session.data(for: req)
        if let http = resp as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
            let txt = String(data: data, encoding: .utf8) ?? ""
            throw NapoliAPIError.serverError(http.statusCode, txt)
        }
        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            throw NapoliAPIError.decodingError
        }
    }

    func fetchMenu() async throws -> MenuResponse {
        try await request(path: "/api/menu")
    }

    func patchMenuItem(
        id: String,
        price: Int? = nil,
        available: Bool? = nil,
        variantPrices: [String: Int]? = nil
    ) async throws -> MenuItem {
        var payload: [String: Any] = [:]
        if let price { payload["price"] = price }
        if let available { payload["available"] = available }
        if let variantPrices { payload["variantPrices"] = variantPrices }
        let body = try JSONSerialization.data(withJSONObject: payload)
        let res: MenuItemPatchResponse = try await request(
            path: "/api/menu/item/\(id)",
            method: "PATCH",
            body: body
        )
        return res.item
    }

    func createOrder(_ req: CreateOrderRequest) async throws -> Order {
        let body = try JSONEncoder().encode(req)
        let res: SingleOrderResponse = try await request(
            path: "/api/orders",
            method: "POST",
            body: body
        )
        return res.order
    }

    func fetchOrders() async throws -> OrdersResponse {
        try await request(path: "/api/orders")
    }

    func fetchOrder(id: String) async throws -> Order {
        let res: SingleOrderResponse = try await request(path: "/api/orders/\(id)")
        return res.order
    }

    func updateOrder(id: String, status: OrderStatus? = nil, prepMinutes: Int? = nil) async throws -> Order {
        var payload: [String: Any] = [:]
        if let status { payload["status"] = status.rawValue }
        if let prepMinutes { payload["prepMinutes"] = prepMinutes }
        let body = try JSONSerialization.data(withJSONObject: payload)
        let res: SingleOrderResponse = try await request(
            path: "/api/orders/\(id)",
            method: "PATCH",
            body: body
        )
        return res.order
    }

    // MARK: - Couriers & Delivery Distribution

    func registerCourier(phone: String, name: String? = nil) async throws -> CourierRegisterResponse {
        var payload: [String: Any] = ["phone": NapoliTheme.normalizePhone(phone)]
        if let name, !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            payload["name"] = name.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        let body = try JSONSerialization.data(withJSONObject: payload)
        return try await request(path: "/api/couriers/register", method: "POST", body: body)
    }

    func fetchCouriers() async throws -> CouriersResponse {
        try await request(path: "/api/couriers")
    }

    func updateCourier(phone: String, active: Bool? = nil, name: String? = nil) async throws -> CourierRegisterResponse {
        let normalized = NapoliTheme.normalizePhone(phone)
        var payload: [String: Any] = [:]
        if let active { payload["active"] = active }
        if let name { payload["name"] = name }
        let body = try JSONSerialization.data(withJSONObject: payload)
        return try await request(path: "/api/couriers/\(normalized)", method: "PATCH", body: body)
    }

    func fetchCourierOrders(phone: String) async throws -> CourierOrdersResponse {
        let normalized = NapoliTheme.normalizePhone(phone)
        return try await request(path: "/api/couriers/\(normalized)/orders")
    }

    func distributeOrders() async throws -> DistributeOrdersResponse {
        try await request(path: "/api/orders/distribute", method: "POST")
    }

    func assignOrder(id: String, courierPhone: String?) async throws -> Order {
        let payload: [String: Any]
        if let courierPhone, !courierPhone.isEmpty {
            payload = ["courierPhone": NapoliTheme.normalizePhone(courierPhone)]
        } else {
            payload = ["courierPhone": NSNull()]
        }
        let body = try JSONSerialization.data(withJSONObject: payload)
        let res: SingleOrderResponse = try await request(
            path: "/api/orders/\(id)/assign",
            method: "PATCH",
            body: body
        )
        return res.order
    }
}
