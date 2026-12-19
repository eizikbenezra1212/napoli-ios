import SwiftUI

struct OrderTrackingView: View {
    @EnvironmentObject var store: CustomerStore

    private let timer = Timer.publish(every: 5, on: .main, in: .common).autoconnect()

    var body: some View {
        NavigationStack {
            ZStack {
                NapoliTheme.cream.ignoresSafeArea()

                if store.trackedOrders.isEmpty {
                    VStack(spacing: 14) {
                        Image(systemName: "clock.badge.checkmark")
                            .font(.system(size: 52))
                            .foregroundStyle(NapoliTheme.mutedText)
                        Text("אין עדיין הזמנות פעילות")
                            .font(.title2.weight(.bold))
                            .foregroundStyle(NapoliTheme.espresso)
                        Text("לאחר ביצוע הזמנה תוכלו לעקוב כאן אחר ההכנה והמשלוח בזמן אמת")
                            .font(.subheadline)
                            .foregroundStyle(NapoliTheme.mutedText)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 36)
                        Link(destination: NapoliTheme.restaurantPhoneURL) {
                            Label("חיוג לנאפולי: \(NapoliTheme.restaurantPhone)", systemImage: "phone.fill")
                                .font(.headline)
                                .foregroundStyle(.white)
                                .padding(.horizontal, 22)
                                .padding(.vertical, 12)
                                .background(NapoliTheme.basil)
                                .clipShape(Capsule())
                        }
                        .padding(.top, 8)
                    }
                } else {
                    ScrollView {
                        VStack(spacing: 16) {
                            ForEach(store.trackedOrders) { order in
                                orderCard(order)
                            }
                        }
                        .padding(16)
                    }
                    .refreshable {
                        await store.refreshTrackedOrders()
                    }
                }
            }
            .navigationTitle("מעקב הזמנה")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Link(destination: NapoliTheme.restaurantPhoneURL) {
                        Label(NapoliTheme.restaurantPhone, systemImage: "phone.fill")
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(NapoliTheme.basil)
                    }
                }
            }
            .onReceive(timer) { _ in
                Task { await store.refreshTrackedOrders() }
            }
            .task {
                await store.refreshTrackedOrders()
            }
        }
    }

    private func orderCard(_ order: Order) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text("הזמנה #\(order.id)")
                        .font(.title3.weight(.black))
                        .foregroundStyle(NapoliTheme.espresso)
                    Text("\(order.orderTypeHebrew) • \(NapoliTheme.formatDateTime(order.createdAt))")
                        .font(.caption)
                        .foregroundStyle(NapoliTheme.mutedText)
                }
                Spacer()
                Text(order.status.hebrewLabel)
                    .font(.caption.weight(.bold))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(order.status.shortBadgeColor)
                    .foregroundStyle(.white)
                    .clipShape(Capsule())
            }

            if let prep = order.prepMinutes, order.status == .preparing || order.status == .new {
                HStack(spacing: 8) {
                    Image(systemName: "timer")
                        .foregroundStyle(NapoliTheme.crimson)
                    Text("זמן הכנה משוער: כ־\(prep) דקות")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(NapoliTheme.espresso)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(NapoliTheme.warmSurface)
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }

            if order.status != .cancelled {
                progressSteps(order: order)
            }

            Divider()

            VStack(alignment: .leading, spacing: 6) {
                ForEach(order.items) { it in
                    HStack(alignment: .top) {
                        Text("\(it.quantity)× \(it.name)\(it.variantLabel != nil ? " (\(it.variantLabel!))" : "")")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(NapoliTheme.espresso)
                        Spacer()
                        Text(NapoliTheme.formatNIS(it.lineTotal))
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(NapoliTheme.espresso)
                    }
                    if !it.options.isEmpty {
                        Text(it.options.joined(separator: " • "))
                            .font(.caption)
                            .foregroundStyle(NapoliTheme.mutedText)
                    }
                }
            }

            Divider()

            HStack {
                Text("סה״כ (\(order.paymentMethodHebrew))")
                    .font(.headline)
                    .foregroundStyle(NapoliTheme.espresso)
                Spacer()
                Text(NapoliTheme.formatNIS(order.totalNIS))
                    .font(.title3.weight(.black))
                    .foregroundStyle(NapoliTheme.crimson)
            }
        }
        .padding(16)
        .background(NapoliTheme.cardWhite)
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(NapoliTheme.border, lineWidth: 1))
    }

    private func progressSteps(order: Order) -> some View {
        let steps = [
            "התקבלה",
            "בהכנה",
            order.isDelivery ? "במשלוח" : "מוכנה",
            "הושלמה"
        ]
        let current = order.status.stepIndex
        return HStack(spacing: 6) {
            ForEach(0..<steps.count, id: \.self) { idx in
                let done = idx <= current
                VStack(spacing: 6) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(done ? NapoliTheme.crimson : NapoliTheme.border)
                        .frame(height: 6)
                    Text(steps[idx])
                        .font(.caption2.weight(done ? .bold : .regular))
                        .foregroundStyle(done ? NapoliTheme.espresso : NapoliTheme.mutedText)
                }
            }
        }
    }
}
