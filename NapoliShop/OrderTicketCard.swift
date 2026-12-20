import SwiftUI

struct OrderTicketCard: View {
    @EnvironmentObject var store: ShopStore
    let order: Order

    @State private var selectedPrep: Int = 25
    @State private var showCancelConfirm: Bool = false

    private let prepOptions = [15, 25, 35, 45]

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            // Ticket header
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 8) {
                        Text("#\(order.id)")
                            .font(.title2.weight(.black))
                            .foregroundStyle(NapoliTheme.espresso)
                        Text(NapoliTheme.formatTime(order.createdAt))
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(NapoliTheme.mutedText)
                    }
                    HStack(spacing: 6) {
                        badge(
                            text: order.orderTypeHebrew,
                            icon: order.isDelivery ? "bicycle" : "bag.fill",
                            color: order.isDelivery ? NapoliTheme.crimson : NapoliTheme.basil
                        )
                        badge(
                            text: order.paymentMethodHebrew,
                            icon: "creditcard.fill",
                            color: NapoliTheme.espressoSoft
                        )
                        if let prep = order.prepMinutes {
                            badge(text: "\(prep) דק׳", icon: "timer", color: NapoliTheme.gold)
                        }
                    }
                }
                Spacer()
                Text(NapoliTheme.formatNIS(order.totalNIS))
                    .font(.title2.weight(.black))
                    .foregroundStyle(NapoliTheme.crimson)
            }

            // Customer contact & address
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Label(order.customerName, systemImage: "person.fill")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(NapoliTheme.espresso)
                    Spacer()
                    if let url = URL(string: "tel://\(order.customerPhone.filter { $0.isNumber || $0 == "+" })") {
                        Link(destination: url) {
                            Label(order.customerPhone, systemImage: "phone.fill")
                                .font(.subheadline.weight(.bold))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(NapoliTheme.basil.opacity(0.14))
                                .foregroundStyle(NapoliTheme.basil)
                                .clipShape(Capsule())
                        }
                    }
                }

                if order.isDelivery && !order.address.isEmpty {
                    Label(order.address, systemImage: "mappin.and.ellipse")
                        .font(.subheadline)
                        .foregroundStyle(NapoliTheme.espresso)
                }

                if !order.notes.isEmpty {
                    HStack(alignment: .top, spacing: 6) {
                        Image(systemName: "exclamationmark.bubble.fill")
                            .foregroundStyle(NapoliTheme.gold)
                        Text("הערה: \(order.notes)")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(NapoliTheme.espresso)
                    }
                    .padding(10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(NapoliTheme.gold.opacity(0.15))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }
            }
            .padding(12)
            .background(NapoliTheme.warmSurface.opacity(0.7))
            .clipShape(RoundedRectangle(cornerRadius: 12))

            // Courier tracking & reassignment row (delivery orders only)
            if order.isDelivery {
                HStack(spacing: 8) {
                    Image(systemName: "bicycle")
                        .foregroundStyle(order.assignedCourierLabel != nil ? NapoliTheme.basil : NapoliTheme.gold)

                    if let label = order.assignedCourierLabel {
                        Text("שליח: \(label)")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(NapoliTheme.espresso)
                    } else {
                        Text("ממתין לשליח")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(NapoliTheme.gold)
                    }

                    Spacer()

                    if order.status != .completed && order.status != .cancelled {
                        if order.courierPhone == nil && !store.couriers.isEmpty {
                            Button {
                                Task { await store.distributeUnassignedOrders() }
                            } label: {
                                Text("חלק")
                                    .font(.caption2.weight(.black))
                                    .padding(.horizontal, 9)
                                    .padding(.vertical, 5)
                                    .background(NapoliTheme.crimson)
                                    .foregroundStyle(.white)
                                    .clipShape(Capsule())
                            }
                        }

                        if !store.couriers.isEmpty {
                            Menu {
                                ForEach(store.couriers) { c in
                                    Button {
                                        Task { await store.assignOrder(orderId: order.id, courierPhone: c.phone) }
                                    } label: {
                                        Text("\(c.displayTitle) (\(c.activeOrdersCount) פעילים)")
                                    }
                                }
                                if order.courierPhone != nil {
                                    Divider()
                                    Button(role: .destructive) {
                                        Task { await store.assignOrder(orderId: order.id, courierPhone: nil) }
                                    } label: {
                                        Text("הסר שיוך שליח")
                                    }
                                }
                            } label: {
                                Label(order.courierPhone == nil ? "שייך שליח" : "שנה שליח", systemImage: "arrow.left.arrow.right")
                                    .font(.caption2.weight(.bold))
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 5)
                                    .background(NapoliTheme.cardWhite)
                                    .foregroundStyle(NapoliTheme.espresso)
                                    .clipShape(Capsule())
                                    .overlay(Capsule().stroke(NapoliTheme.border, lineWidth: 1))
                            }
                        }
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 9)
                .background(order.assignedCourierLabel != nil ? NapoliTheme.basil.opacity(0.1) : NapoliTheme.gold.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }

            // Items list
            VStack(alignment: .leading, spacing: 10) {
                ForEach(order.items) { it in
                    VStack(alignment: .leading, spacing: 6) {
                        HStack(alignment: .top) {
                            Text("\(it.quantity)×")
                                .font(.headline.weight(.black))
                                .foregroundStyle(NapoliTheme.crimson)
                                .frame(minWidth: 28, alignment: .leading)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(it.variantLabel != nil ? "\(it.name) (\(it.variantLabel!))" : it.name)
                                    .font(.headline)
                                    .foregroundStyle(NapoliTheme.espresso)

                                if !it.options.isEmpty {
                                    FlowChipRow(chips: it.options)
                                }

                                if !it.notes.isEmpty {
                                    Text("הערה למטבח: \(it.notes)")
                                        .font(.caption.weight(.bold))
                                        .foregroundStyle(NapoliTheme.crimson)
                                }
                            }
                            Spacer()
                            Text(NapoliTheme.formatNIS(it.lineTotal))
                                .font(.subheadline.weight(.bold))
                                .foregroundStyle(NapoliTheme.mutedText)
                        }
                    }
                    if it.id != order.items.last?.id {
                        Divider()
                    }
                }
            }

            // Prep time selector for new orders
            if order.status == .new {
                VStack(alignment: .leading, spacing: 8) {
                    Text("זמן הכנה משוער:")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(NapoliTheme.mutedText)
                    HStack(spacing: 8) {
                        ForEach(prepOptions, id: \.self) { mins in
                            Button {
                                selectedPrep = mins
                            } label: {
                                Text("\(mins) דק׳")
                                    .font(.subheadline.weight(.bold))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 8)
                                    .background(selectedPrep == mins ? NapoliTheme.espresso : NapoliTheme.warmSurface)
                                    .foregroundStyle(selectedPrep == mins ? .white : NapoliTheme.espresso)
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                            }
                        }
                    }
                }
            }

            // Action buttons
            HStack(spacing: 10) {
                primaryActionButton

                Button {
                    KitchenPrinter.printOrder(order)
                } label: {
                    Image(systemName: "printer.fill")
                        .font(.headline)
                        .frame(width: 48, height: 48)
                        .background(NapoliTheme.warmSurface)
                        .foregroundStyle(NapoliTheme.espresso)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }

                if order.status != .completed && order.status != .cancelled {
                    Button {
                        showCancelConfirm = true
                    } label: {
                        Image(systemName: "xmark")
                            .font(.headline.weight(.bold))
                            .frame(width: 48, height: 48)
                            .background(Color.red.opacity(0.12))
                            .foregroundStyle(.red)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }
            }
        }
        .padding(16)
        .background(NapoliTheme.cardWhite)
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(order.status == .new ? NapoliTheme.crimson : NapoliTheme.border, lineWidth: order.status == .new ? 2.5 : 1)
        )
        .shadow(color: NapoliTheme.espresso.opacity(0.06), radius: 8, y: 3)
        .confirmationDialog("לבטל את הזמנה #\(order.id)?", isPresented: $showCancelConfirm, titleVisibility: .visible) {
            Button("בטל הזמנה", role: .destructive) {
                Task { await store.updateOrderStatus(orderId: order.id, status: .cancelled) }
            }
            Button("חזור", role: .cancel) {}
        }
    }

    @ViewBuilder
    private var primaryActionButton: some View {
        switch order.status {
        case .new:
            Button {
                Task {
                    await store.updateOrderStatus(orderId: order.id, status: .preparing, prepMinutes: selectedPrep)
                }
            } label: {
                Label("אשר והתחל הכנה (\(selectedPrep) דק׳)", systemImage: "flame.fill")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .background(NapoliTheme.crimson)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        case .preparing:
            let nextStatus: OrderStatus = order.isDelivery ? .outForDelivery : .ready
            let labelText = order.isDelivery ? "מוכן — יצא למשלוח" : "מוכן לאיסוף"
            Button {
                Task {
                    await store.updateOrderStatus(orderId: order.id, status: nextStatus)
                }
            } label: {
                Label(labelText, systemImage: order.isDelivery ? "bicycle" : "checkmark.circle.fill")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .background(NapoliTheme.basil)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        case .ready, .outForDelivery:
            Button {
                Task {
                    await store.updateOrderStatus(orderId: order.id, status: .completed)
                }
            } label: {
                Label("סמן כהושלם", systemImage: "checkmark.seal.fill")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .background(NapoliTheme.espresso)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        case .completed, .cancelled:
            Text(order.status.hebrewLabel)
                .font(.subheadline.weight(.bold))
                .frame(maxWidth: .infinity)
                .frame(height: 48)
                .background(NapoliTheme.warmSurface)
                .foregroundStyle(NapoliTheme.mutedText)
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }

    private func badge(text: String, icon: String, color: Color) -> some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.caption2)
            Text(text)
                .font(.caption.weight(.bold))
        }
        .padding(.horizontal, 9)
        .padding(.vertical, 4)
        .background(color)
        .foregroundStyle(.white)
        .clipShape(Capsule())
    }
}

struct FlowChipRow: View {
    let chips: [String]

    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 110), spacing: 6)], alignment: .leading, spacing: 6) {
            ForEach(chips, id: \.self) { chip in
                Text(chip)
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(NapoliTheme.warmSurface)
                    .foregroundStyle(NapoliTheme.espresso)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
            }
        }
    }
}
