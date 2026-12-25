import SwiftUI

enum ShopMainMode: String, CaseIterable {
    case orders = "הזמנות"
    case couriers = "שליחים"
    case menu = "ניהול תפריט"
}

enum ShopOrderFilter: String, CaseIterable, Identifiable {
    case new = "חדשות"
    case preparing = "בהכנה"
    case ready = "מוכנות ובמשלוח"
    case completed = "הושלמו"

    var id: String { rawValue }
}

struct ShopRootView: View {
    @EnvironmentObject var store: ShopStore
    @Environment(\.horizontalSizeClass) private var sizeClass

    @State private var mode: ShopMainMode = .orders
    @State private var selectedFilter: ShopOrderFilter = .new

    private let timer = Timer.publish(every: 4, on: .main, in: .common).autoconnect()

    private func ordersFor(_ filter: ShopOrderFilter) -> [Order] {
        switch filter {
        case .new:
            return store.orders.filter { $0.status == .new }
        case .preparing:
            return store.orders.filter { $0.status == .preparing }
        case .ready:
            return store.orders.filter { $0.status == .ready || $0.status == .outForDelivery }
        case .completed:
            return store.orders.filter { $0.status == .completed || $0.status == .cancelled }
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            espressoHeader

            switch mode {
            case .orders:
                ordersBoard
            case .couriers:
                ShopCouriersView()
            case .menu:
                ShopMenuManagerView()
            }
            NapoliLegalLinks()
        }
        .background(NapoliTheme.cream.ignoresSafeArea())
        .task {
            await store.loadOrders()
            await store.loadCouriers()
            await store.loadMenu()
        }
        .onReceive(timer) { _ in
            Task {
                await store.loadOrders(silent: true)
                await store.loadCouriers(silent: true)
            }
        }
    }

    private var espressoHeader: some View {
        VStack(spacing: 12) {
            HStack(spacing: 10) {
                HStack(spacing: 8) {
                    Text("נאפולי חנות")
                        .font(.title3.weight(.black))
                        .foregroundStyle(NapoliTheme.cream)
                    Text("LIVE")
                        .font(.caption2.weight(.black))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(NapoliTheme.basil)
                        .foregroundStyle(.white)
                        .clipShape(Capsule())
                }

                Spacer()

                Button {
                    store.isMuted.toggle()
                } label: {
                    Image(systemName: store.isMuted ? "speaker.slash.fill" : "speaker.wave.2.fill")
                        .font(.headline)
                        .frame(width: 38, height: 38)
                        .background(store.isMuted ? Color.gray.opacity(0.35) : NapoliTheme.espressoSoft)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }

                Button {
                    Task {
                        await store.loadOrders()
                        await store.loadCouriers()
                        await store.loadMenu()
                    }
                } label: {
                    Image(systemName: "arrow.clockwise")
                        .font(.headline)
                        .frame(width: 38, height: 38)
                        .background(NapoliTheme.espressoSoft)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }
            }

            // Mode switcher
            HStack(spacing: 8) {
                ForEach(ShopMainMode.allCases, id: \.self) { m in
                    Button {
                        mode = m
                    } label: {
                        HStack(spacing: 6) {
                            Text(m.rawValue)
                                .font(.subheadline.weight(.bold))
                            if m == .couriers {
                                Text("\(store.couriers.filter { $0.active }.count)")
                                    .font(.caption2.weight(.black))
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(Color.white.opacity(0.2))
                                    .clipShape(Capsule())
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 9)
                        .background(mode == m ? NapoliTheme.crimson : NapoliTheme.espressoSoft)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                }
            }

            // Live daily KPI summary strip
            HStack(spacing: 10) {
                kpiPill(title: "הזמנות פעילות", value: "\(store.summary.activeCount)", accent: NapoliTheme.crimson)
                kpiPill(title: "הזמנות היום", value: "\(store.summary.todayCount)", accent: NapoliTheme.gold)
                kpiPill(title: "פדיון היום", value: NapoliTheme.formatNIS(store.summary.todayRevenueNIS), accent: NapoliTheme.basil)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(NapoliTheme.espresso)
    }

    private func kpiPill(title: String, value: String, accent: Color) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.caption)
                    .foregroundStyle(NapoliTheme.cream.opacity(0.75))
                Text(value)
                    .font(.title3.weight(.black))
                    .foregroundStyle(.white)
            }
            Spacer()
            Circle()
                .fill(accent)
                .frame(width: 10, height: 10)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(NapoliTheme.espressoSoft)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var ordersBoard: some View {
        VStack(spacing: 0) {
            // Unassigned delivery banner
            if store.unassignedDeliveryCount > 0 {
                HStack(spacing: 10) {
                    Image(systemName: "bicycle")
                        .foregroundStyle(NapoliTheme.gold)
                    Text("יש \(store.unassignedDeliveryCount) משלוחים ממתינים לשיוך שליח")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(NapoliTheme.espresso)
                    Spacer()
                    Button {
                        Task { await store.distributeUnassignedOrders() }
                    } label: {
                        Text("חלק אוטומטית")
                            .font(.caption.weight(.black))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(NapoliTheme.crimson)
                            .foregroundStyle(.white)
                            .clipShape(Capsule())
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(NapoliTheme.gold.opacity(0.18))
            }

            // Status filter tabs
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(ShopOrderFilter.allCases) { f in
                        let count = ordersFor(f).count
                        let active = selectedFilter == f
                        Button {
                            selectedFilter = f
                        } label: {
                            HStack(spacing: 8) {
                                Text(f.rawValue)
                                    .font(.subheadline.weight(.bold))
                                Text("\(count)")
                                    .font(.caption.weight(.black))
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 2)
                                    .background(active ? Color.white.opacity(0.25) : NapoliTheme.warmSurface)
                                    .foregroundStyle(active ? .white : NapoliTheme.espresso)
                                    .clipShape(Capsule())
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .background(active ? NapoliTheme.crimson : NapoliTheme.cardWhite)
                            .foregroundStyle(active ? .white : NapoliTheme.espresso)
                            .clipShape(Capsule())
                            .overlay(Capsule().stroke(active ? NapoliTheme.crimson : NapoliTheme.border, lineWidth: 1))
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
            .background(NapoliTheme.cream)
            .overlay(Divider(), alignment: .bottom)

            let list = ordersFor(selectedFilter)
            if list.isEmpty {
                VStack(spacing: 12) {
                    Spacer()
                    Image(systemName: "tray")
                        .font(.system(size: 48))
                        .foregroundStyle(NapoliTheme.mutedText)
                    Text("אין הזמנות בלשונית \"\(selectedFilter.rawValue)\"")
                        .font(.title3.weight(.bold))
                        .foregroundStyle(NapoliTheme.espresso)
                    if !store.lastSyncText.isEmpty {
                        Text("סנכרון חי אחרון: \(store.lastSyncText)")
                            .font(.caption)
                            .foregroundStyle(NapoliTheme.mutedText)
                    }
                    Spacer()
                }
            } else {
                ScrollView {
                    let cols = sizeClass == .regular
                        ? [GridItem(.flexible(), spacing: 16), GridItem(.flexible(), spacing: 16)]
                        : [GridItem(.flexible())]
                    LazyVGrid(columns: cols, alignment: .center, spacing: 16) {
                        ForEach(list) { order in
                            OrderTicketCard(order: order)
                        }
                    }
                    .padding(16)
                }
                .refreshable {
                    await store.loadOrders()
                    await store.loadCouriers()
                }
            }
        }
    }
}
