import SwiftUI

enum NapoliTheme {
    static let cream = Color(hex: 0xFAF6F0)
    static let warmSurface = Color(hex: 0xF3ECE1)
    static let cardWhite = Color(hex: 0xFFFFFF)
    static let crimson = Color(hex: 0xB52328)
    static let crimsonDark = Color(hex: 0x8F1A1E)
    static let espresso = Color(hex: 0x1D1916)
    static let espressoSoft = Color(hex: 0x2E2823)
    static let basil = Color(hex: 0x3E5C3A)
    static let gold = Color(hex: 0xC88A2E)
    static let mutedText = Color(hex: 0x6E645B)
    static let border = Color(hex: 0xE6DDD0)

    static let restaurantPhone = "04-8886677"
    static let restaurantPhoneURL = URL(string: "tel://048886677")!

    static func formatNIS(_ amount: Int) -> String {
        "₪\(amount)"
    }

    static func normalizePhone(_ raw: String) -> String {
        let digits = raw.filter { $0.isNumber }
        if digits.hasPrefix("972") && digits.count >= 11 {
            return "0" + String(digits.dropFirst(3))
        }
        return digits
    }

    static func formatTime(_ isoString: String) -> String {
        let parser = ISO8601DateFormatter()
        parser.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        var date = parser.date(from: isoString)
        if date == nil {
            let fallback = ISO8601DateFormatter()
            date = fallback.date(from: isoString)
        }
        guard let validDate = date else { return "" }
        let fmt = DateFormatter()
        fmt.timeZone = TimeZone(identifier: "Asia/Jerusalem")
        fmt.locale = Locale(identifier: "he_IL")
        fmt.dateFormat = "HH:mm"
        return fmt.string(from: validDate)
    }

    static func formatDateTime(_ isoString: String) -> String {
        let parser = ISO8601DateFormatter()
        parser.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        var date = parser.date(from: isoString)
        if date == nil {
            let fallback = ISO8601DateFormatter()
            date = fallback.date(from: isoString)
        }
        guard let validDate = date else { return "" }
        let fmt = DateFormatter()
        fmt.timeZone = TimeZone(identifier: "Asia/Jerusalem")
        fmt.locale = Locale(identifier: "he_IL")
        fmt.dateFormat = "dd/MM HH:mm"
        return fmt.string(from: validDate)
    }
}

extension Color {
    init(hex: UInt, alpha: Double = 1.0) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255.0,
            green: Double((hex >> 8) & 0xFF) / 255.0,
            blue: Double(hex & 0xFF) / 255.0,
            opacity: alpha
        )
    }
}
