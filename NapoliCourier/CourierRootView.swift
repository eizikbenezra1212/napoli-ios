import SwiftUI

enum CourierTab: String, CaseIterable, Identifiable {
    case active = "המשלוחים שלי"
    case delivered = "נמסרו"

    var id: String { rawValue }
}

struct CourierRootView: View {
    @EnvironmentObject var store: CourierStore
    @State private var selectedTab: CourierTab = .active
    @State private var showLogoutConfirm: Bool = false

    private let timer = Timer.publish(every: 5, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack(spacing: 0) {
            headerView
            tabBarView

            if selectedTab == .active {
                activeDeliveriesList
            } else {
                deliveredHistoryList
            }
            NapoliLegalLinks()
        }
        .background(NapoliTheme.cream.ignoresSafeArea())
        .task {
            await store.loadOrders()
        }
        .onReceive(timer) { _ in
            Task { await store.loadOrders(silent: true) }
        }
        .confirmationDialog("להחליף מספר טלפון ולהתנתק?", isPresented: $showLogoutConfirm, titleVisibility: .visible) {
            Button("התנתק והחלף טלפון", role: .destructive) {
                store.logout()
            }
            Button("ביטול", role: .cancel) {}
        }
    }

    private var headerView: some View {
        VStack(spacing: 12) {
            HStack(spacing: 10) {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 8) {
                        Text("נאפולי שליחים")
                            .font(.title3.weight(.black))
                            .foregroundStyle(NapoliTheme.cream)
                        Text("משלוחים בלבד")
                            .font(.caption2.weight(.black))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(NapoliTheme.crimson)
                            .foregroundStyle(.white)
                            .clipShape(Capsule())
                    }
                    HStack(spacing: 6) {
                        Image(systemName: "phone.fill")
                            .font(.caption2)
                        Text(store.savedName.isEmpty ? store.savedPhone : "\(store.savedName) · \(store.savedPhone)")
                            .font(.caption.weight(.semibold))
                    }
                    .foregroundStyle(NapoliTheme.cream.opacity(0.8))
                }

                Spacer()

                Button {
                    Task { await store.loadOrders() }
                } label: {
                    Image(systemName: "arrow.clockwise")
                        .font(.headline)
                        .frame(width: 38, height: 38)
                        .background(NapoliTheme.espressoSoft)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }

                Button {
                    showLogoutConfirm = true
                } label: {
                    Image(systemName: "rectangle.portrait.and.arrow.right")
                        .font(.headline)
                        .frame(width: 38, height: 38)
                        .background(NapoliTheme.espressoSoft)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }
            }

            // Availability toggle + live counters
            HStack(spacing: 10) {
                Button {
                    Task { await store.setAvailability(!store.isActive) }
                } label: {
                    HStack(spacing: 6) {
                        Circle()
                            .fill(store.isActive ? Color.green : Color.gray)
                            .frame(width: 10, height: 10)
                        Text(store.isActive ? "זמין למשלוחים" : "לא זמין")
                            .font(.subheadline.weight(.bold))
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(store.isActive ? NapoliTheme.basil : NapoliTheme.espressoSoft)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .disabled(store.isBusyAction)

                Spacer()

                counterPill(title: "פעילים", value: store.activeOrders.count, accent: NapoliTheme.crimson)
                counterPill(title: "נמסרו", value: store.deliveredOrders.count, accent: NapoliTheme.basil)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(NapoliTheme.espresso)
    }

    private func counterPill(title: String, value: Int, accent: Color) -> some View {
        HStack(spacing: 6) {
            Circle()
                .fill(accent)
                .frame(width: 8, height: 8)
            Text(title)
                .font(.caption)
                .foregroundStyle(NapoliTheme.cream.opacity(0.8))
            Text("\(value)")
                .font(.headline.weight(.black))
                .foregroundStyle(.white)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(NapoliTheme.espressoSoft)
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }

    private var tabBarView: some View {
        HStack(spacing: 10) {
            ForEach(CourierTab.allCases) { tab in
                let active = selectedTab == tab
                let count = tab == .active ? store.activeOrders.count : store.deliveredOrders.count
                Button {
                    selectedTab = tab
                } label: {
                    HStack(spacing: 6) {
                        Text(tab.rawValue)
                            .font(.subheadline.weight(.bold))
                        Text("\(count)")
                            .font(.caption.weight(.black))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(active ? Color.white.opacity(0.25) : NapoliTheme.warmSurface)
                            .foregroundStyle(active ? .white : NapoliTheme.espresso)
                            .clipShape(Capsule())
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(active ? NapoliTheme.crimson : NapoliTheme.cardWhite)
                    .foregroundStyle(active ? .white : NapoliTheme.espresso)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(active ? NapoliTheme.crimson : NapoliTheme.border, lineWidth: 1)
                    )
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(NapoliTheme.cream)
        .overlay(Divider(), alignment: .bottom)
    }

    private var activeDeliveriesList: some View {
        Group {
            if store.activeOrders.isEmpty {
                VStack(spacing: 14) {
                    Spacer()
                    Image(systemName: store.isActive ? "bicycle" : "pause.circle.fill")
                        .font(.system(size: 52))
                        .foregroundStyle(NapoliTheme.mutedText)
                    Text(store.isActive ? "אין כרגע משלוחים מוקצים אליך" : "אתה במצב לא זמין")
                        .font(.title3.weight(.bold))
                        .foregroundStyle(NapoliTheme.espresso)
                    Text(store.isActive ? "ברגע שתתקבל הזמנת משלוח חדשה, היא תחולק אליך אוטומטית" : "הפעל ״זמין למשלוחים״ כדי לקבל משלוחים אוטומטית")
                        .font(.subheadline)
                        .foregroundStyle(NapoliTheme.mutedText)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 28)
                    if !store.lastSyncText.isEmpty {
                        Text("סנכרון אחרון: \(store.lastSyncText)")
                            .font(.caption)
                            .foregroundStyle(NapoliTheme.mutedText)
                    }
                    Spacer()
                }
            } else {
                ScrollView {
                    LazyVStack(spacing: 14) {
                        ForEach(store.activeOrders) { order in
                            CourierOrderCard(order: order)
                        }
                    }
                    .padding(16)
                }
                .refreshable {
                    await store.loadOrders()
                }
            }
        }
    }

    private var deliveredHistoryList: some View {
        Group {
            if store.deliveredOrders.isEmpty {
                VStack(spacing: 12) {
                    Spacer()
                    Image(systemName: "checkmark.seal")
                        .font(.system(size: 48))
                        .foregroundStyle(NapoliTheme.mutedText)
                    Text("עדיין לא נמסרו משלוחים")
                        .font(.title3.weight(.bold))
                        .foregroundStyle(NapoliTheme.espresso)
                    Spacer()
                }
            } else {
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(store.deliveredOrders) { order in
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text("#\(order.id)")
                                        .font(.headline.weight(.black))
                                        .foregroundStyle(NapoliTheme.espresso)
                                    Spacer()
                                    Text(NapoliTheme.formatNIS(order.totalNIS))
                                        .font(.headline.weight(.black))
                                        .foregroundStyle(NapoliTheme.basil)
                                }
                                HStack {
                                    Label(order.customerName, systemImage: "person.fill")
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(NapoliTheme.espresso)
                                    Spacer()
                                    Text(order.paymentMethodHebrew)
                                        .font(.caption.weight(.bold))
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 3)
                                        .background(NapoliTheme.warmSurface)
                                        .clipShape(Capsule())
                                }
                                if !order.address.isEmpty {
                                    Label(order.address, systemImage: "mappin.and.ellipse")
                                        .font(.caption)
                                        .foregroundStyle(NapoliTheme.mutedText)
                                }
                                HStack {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundStyle(NapoliTheme.basil)
                                    Text("נמסר: \(NapoliTheme.formatDateTime(order.deliveredAt ?? order.updatedAt))")
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(NapoliTheme.mutedText)
                                }
                            }
                            .padding(14)
                            .background(NapoliTheme.cardWhite)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                            .overlay(RoundedRectangle(cornerRadius: 14).stroke(NapoliTheme.border, lineWidth: 1))
                        }
                    }
                    .padding(16)
                }
                .refreshable {
                    await store.loadOrders()
                }
            }
        }
    }
}
