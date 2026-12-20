import SwiftUI

struct ShopCouriersView: View {
    @EnvironmentObject var store: ShopStore
    @State private var expandedPhones: Set<String> = []

    var body: some View {
        VStack(spacing: 0) {
            // Top bar with distribution action
            HStack(spacing: 10) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("מעקב שליחים לפי מספר טלפון")
                        .font(.headline.weight(.bold))
                        .foregroundStyle(NapoliTheme.espresso)
                    Text("משלוחים בלבד · \(store.couriers.filter { $0.active }.count) זמינים מתוך \(store.couriers.count)")
                        .font(.caption)
                        .foregroundStyle(NapoliTheme.mutedText)
                }
                Spacer()
                Button {
                    Task { await store.distributeUnassignedOrders() }
                } label: {
                    Label("חלק משלוחים", systemImage: "arrow.triangle.branch")
                        .font(.caption.weight(.black))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(NapoliTheme.crimson)
                        .foregroundStyle(.white)
                        .clipShape(Capsule())
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(NapoliTheme.cardWhite)
            .overlay(Divider(), alignment: .bottom)

            if store.couriers.isEmpty {
                VStack(spacing: 12) {
                    Spacer()
                    Image(systemName: "bicycle")
                        .font(.system(size: 50))
                        .foregroundStyle(NapoliTheme.mutedText)
                    Text("אין עדיין שליחים רשומים")
                        .font(.title3.weight(.bold))
                        .foregroundStyle(NapoliTheme.espresso)
                    Text("ברגע ששליח יתחבר באפליקציית נאפולי שליחים עם מספר הטלפון שלו, הוא יופיע כאן למעקב אישי")
                        .font(.subheadline)
                        .foregroundStyle(NapoliTheme.mutedText)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 28)
                    Spacer()
                }
            } else {
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(store.couriers) { courier in
                            courierCard(courier)
                        }
                    }
                    .padding(16)
                }
                .refreshable {
                    await store.loadCouriers()
                    await store.loadOrders(silent: true)
                }
            }
        }
    }

    private func courierCard(_ courier: CourierSummary) -> some View {
        let isExpanded = expandedPhones.contains(courier.phone)
        let activeList = courier.activeOrders ?? []
        let deliveredList = courier.deliveredOrders ?? []

        return VStack(alignment: .leading, spacing: 12) {
            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    if isExpanded {
                        expandedPhones.remove(courier.phone)
                    } else {
                        expandedPhones.insert(courier.phone)
                    }
                }
            } label: {
                HStack(spacing: 12) {
                    ZStack {
                        Circle()
                            .fill(courier.active ? NapoliTheme.basil.opacity(0.15) : Color.gray.opacity(0.15))
                            .frame(width: 44, height: 44)
                        Image(systemName: "bicycle")
                            .font(.headline.weight(.bold))
                            .foregroundStyle(courier.active ? NapoliTheme.basil : .gray)
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 8) {
                            Text(courier.phone)
                                .font(.headline.weight(.black))
                                .foregroundStyle(NapoliTheme.espresso)
                            if !courier.name.isEmpty {
                                Text("· \(courier.name)")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(NapoliTheme.mutedText)
                            }
                        }

                        HStack(spacing: 8) {
                            Text(courier.active ? "זמין" : "לא זמין")
                                .font(.caption2.weight(.black))
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(courier.active ? NapoliTheme.basil : Color.gray)
                                .foregroundStyle(.white)
                                .clipShape(Capsule())

                            Text("פעילים: \(courier.activeOrdersCount)")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(NapoliTheme.crimson)

                            Text("נמסרו: \(courier.deliveredCount)")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(NapoliTheme.basil)
                        }
                    }

                    Spacer()

                    if let url = URL(string: "tel://\(courier.phone)") {
                        Link(destination: url) {
                            Image(systemName: "phone.fill")
                                .font(.subheadline.weight(.bold))
                                .frame(width: 34, height: 34)
                                .background(NapoliTheme.basil.opacity(0.15))
                                .foregroundStyle(NapoliTheme.basil)
                                .clipShape(Circle())
                        }
                    }

                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(NapoliTheme.mutedText)
                }
            }
            .buttonStyle(.plain)

            if isExpanded {
                Divider()

                VStack(alignment: .leading, spacing: 8) {
                    Text("משלוחים פעילים (\(activeList.count))")
                        .font(.caption.weight(.black))
                        .foregroundStyle(NapoliTheme.crimson)

                    if activeList.isEmpty {
                        Text("אין כרגע משלוחים פעילים אצל שליח זה")
                            .font(.caption)
                            .foregroundStyle(NapoliTheme.mutedText)
                    } else {
                        ForEach(activeList) { order in
                            orderMiniRow(order, isDelivered: false)
                        }
                    }
                }

                Divider()

                VStack(alignment: .leading, spacing: 8) {
                    Text("משלוחים שנמסרו (\(deliveredList.count))")
                        .font(.caption.weight(.black))
                        .foregroundStyle(NapoliTheme.basil)

                    if deliveredList.isEmpty {
                        Text("עדיין לא נמסרו משלוחים")
                            .font(.caption)
                            .foregroundStyle(NapoliTheme.mutedText)
                    } else {
                        ForEach(deliveredList.prefix(15)) { order in
                            orderMiniRow(order, isDelivered: true)
                        }
                    }
                }
            }
        }
        .padding(14)
        .background(NapoliTheme.cardWhite)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(NapoliTheme.border, lineWidth: 1))
    }

    private func orderMiniRow(_ order: Order, isDelivered: Bool) -> some View {
        HStack(alignment: .top, spacing: 10) {
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text("#\(order.id)")
                        .font(.subheadline.weight(.black))
                        .foregroundStyle(NapoliTheme.espresso)
                    Text(order.status.hebrewLabel)
                        .font(.caption2.weight(.bold))
                        .padding(.horizontal, 7)
                        .padding(.vertical, 2)
                        .background(order.status.shortBadgeColor)
                        .foregroundStyle(.white)
                        .clipShape(Capsule())
                }
                Text("\(order.customerName) · \(order.address)")
                    .font(.caption)
                    .foregroundStyle(NapoliTheme.mutedText)
                if isDelivered {
                    Text("נמסר: \(NapoliTheme.formatDateTime(order.deliveredAt ?? order.updatedAt))")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(NapoliTheme.basil)
                }
            }
            Spacer()
            Text(NapoliTheme.formatNIS(order.totalNIS))
                .font(.subheadline.weight(.bold))
                .foregroundStyle(NapoliTheme.espresso)
        }
        .padding(10)
        .background(NapoliTheme.warmSurface.opacity(0.6))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}
