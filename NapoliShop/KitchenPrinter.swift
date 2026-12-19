import UIKit

enum KitchenPrinter {
    static func printOrder(_ order: Order) {
        let itemsHTML = order.items.map { item -> String in
            let variant = item.variantLabel.map { " (\($0))" } ?? ""
            let opts = item.options.isEmpty ? "" : "<div class='opts'>\(item.options.joined(separator: " • "))</div>"
            let note = item.notes.isEmpty ? "" : "<div class='note'>הערה: \(item.notes)</div>"
            return """
            <div class="item">
              <div class="row"><strong>\(item.quantity)× \(item.name)\(variant)</strong><span>₪\(item.lineTotal)</span></div>
              \(opts)
              \(note)
            </div>
            """
        }.joined()

        let addressLine = order.isDelivery && !order.address.isEmpty
            ? "<p><strong>כתובת:</strong> \(order.address)</p>"
            : ""
        let orderNotesLine = !order.notes.isEmpty
            ? "<p class='note'><strong>הערה להזמנה:</strong> \(order.notes)</p>"
            : ""
        let prepLine = order.prepMinutes.map { "<p><strong>זמן הכנה:</strong> \($0) דק׳</p>" } ?? ""

        let html = """
        <!DOCTYPE html>
        <html lang="he" dir="rtl">
        <head>
        <meta charset="utf-8">
        <style>
          body { font-family: -apple-system, sans-serif; direction: rtl; padding: 16px; color: #111; }
          h1 { margin: 0 0 4px 0; font-size: 24px; }
          .meta { font-size: 14px; margin-bottom: 12px; border-bottom: 2px solid #111; padding-bottom: 8px; }
          .item { padding: 8px 0; border-bottom: 1px dashed #999; }
          .row { display: flex; justify-content: space-between; font-size: 16px; }
          .opts { font-size: 13px; color: #333; margin-top: 3px; }
          .note { font-size: 13px; color: #900; font-weight: bold; margin-top: 3px; }
          .total { font-size: 20px; font-weight: bold; margin-top: 14px; display: flex; justify-content: space-between; }
        </style>
        </head>
        <body>
          <h1>נאפולי — הזמנה #\(order.id)</h1>
          <div class="meta">
            <p><strong>סוג:</strong> \(order.orderTypeHebrew) | <strong>שעה:</strong> \(NapoliTheme.formatDateTime(order.createdAt))</p>
            <p><strong>לקוח:</strong> \(order.customerName) | <strong>טלפון:</strong> \(order.customerPhone)</p>
            \(addressLine)
            <p><strong>תשלום:</strong> \(order.paymentMethodHebrew)</p>
            \(prepLine)
            \(orderNotesLine)
          </div>
          \(itemsHTML)
          <div class="total"><span>סה״כ לתשלום</span><span>₪\(order.totalNIS)</span></div>
        </body>
        </html>
        """

        let controller = UIPrintInteractionController.shared
        let info = UIPrintInfo(dictionary: nil)
        info.outputType = .general
        info.jobName = "Napoli Order \(order.id)"
        controller.printInfo = info
        controller.printFormatter = UIMarkupTextPrintFormatter(markupText: html)
        controller.present(animated: true, completionHandler: nil)
    }
}
