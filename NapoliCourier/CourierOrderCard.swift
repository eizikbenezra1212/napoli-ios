import SwiftUI

struct CourierOrderCard: View {
    @EnvironmentObject var store: CourierStore
    @Environment(\.openURL) private var openURL
    let order: Order

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            // Header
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
                        Text(order.status.hebrewLabel)
                            .font(.caption.weight(.bold))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(order.status.shortBadgeColor)
                            .foregroundStyle(.white)
                            .clipShape(Capsule())

                        Text(order.paymentMethodHebrew)
                            .font(.caption.weight(.bold))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(NapoliTheme.espressoSoft)
                            .foregroundStyle(.white)
                            .clipShape(Capsule())
                    }
                }
                Spacer()
                Text(NapoliTheme.formatNIS(order.totalNIS))
                    .font(.title2.weight(.black))
                    .foregroundStyle(NapoliTheme.crimson)
            }

            // Customer & address block
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Label(order.customerName, systemImage: "person.fill")
                        .font(.headline)
                        .foregroundStyle(NapoliTheme.espresso)
                    Spacer()
                    if let url = URL(string: "tel://\(order.customerPhone.filter { $0.isNumber || $0 == "+" })") {
                        Link(destination: url) {
                            Label(order.customerPhone, systemImage: "phone.fill")
                                .font(.subheadline.weight(.bold))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(NapoliTheme.basil)
                                .foregroundStyle(.white)
                                .clipShape(Capsule())
                        }
                    }
                }

                if !order.address.isEmpty {
                    HStack(alignment: .top, spacing: 6) {
                        Image(systemName: "mappin.and.ellipse")
                            .foregroundStyle(NapoliTheme.crimson)
                        Text(order.address)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(NapoliTheme.espresso)
                    }

                    // One-tap navigation buttons (Waze & Apple Maps)
                    HStack(spacing: 8) {
                        Button {
                            openWaze(address: order.address)
                        } label: {
                            Label("נווט ב־Waze", systemImage: "location.fill")
                                .font(.caption.weight(.bold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 9)
                                .background(Color(hex: 0x33CCFF).opacity(0.2))
                                .foregroundStyle(NapoliTheme.espresso)
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                        }

                        Button {
                            openAppleMaps(address: order.address)
                        } label: {
                            Label("Apple Maps", systemImage: "map.fill")
                                .font(.caption.weight(.bold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 9)
                                .background(NapoliTheme.cardWhite)
                                .foregroundStyle(NapoliTheme.espresso)
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                                .overlay(RoundedRectangle(cornerRadius: 10).stroke(NapoliTheme.border, lineWidth: 1))
                        }
                    }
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
            .background(NapoliTheme.warmSurface.opacity(0.75))
            .clipShape(RoundedRectangle(cornerRadius: 12))

            // Items list
            VStack(alignment: .leading, spacing: 6) {
                ForEach(order.items) { it in
                    HStack(alignment: .top) {
                        Text("\(it.quantity)×")
                            .font(.subheadline.weight(.black))
                            .foregroundStyle(NapoliTheme.crimson)
                            .frame(minWidth: 24, alignment: .leading)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(it.variantLabel != nil ? "\(it.name) (\(it.variantLabel!))" : it.name)
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(NapoliTheme.espresso)
                            if !it.options.isEmpty {
                                Text(it.options.joined(separator: " · "))
                                    .font(.caption)
                                    .foregroundStyle(NapoliTheme.mutedText)
                            }
                        }
                        Spacer()
                        Text(NapoliTheme.formatNIS(it.lineTotal))
                            .font(.caption.weight(.bold))
                            .foregroundStyle(NapoliTheme.mutedText)
                    }
                }
            }

            // Status Action Button
            if order.status == .outForDelivery {
                Button {
                    Task { await store.markDelivered(orderId: order.id) }
                } label: {
                    Label("נמסר ללקוח", systemImage: "checkmark.seal.fill")
                        .font(.headline.weight(.bold))
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background(NapoliTheme.basil)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                .disabled(store.isBusyAction)
            } else {
                Button {
                    Task { await store.markOutForDelivery(orderId: order.id) }
                } label: {
                    Label("יצאתי למשלוח", systemImage: "bicycle")
                        .font(.headline.weight(.bold))
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background(NapoliTheme.crimson)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                .disabled(store.isBusyAction)
            }
        }
        .padding(16)
        .background(NapoliTheme.cardWhite)
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(order.status == .outForDelivery ? NapoliTheme.basil : NapoliTheme.border, lineWidth: order.status == .outForDelivery ? 2 : 1)
        )
        .shadow(color: NapoliTheme.espresso.opacity(0.06), radius: 8, y: 3)
    }

    private func openWaze(address: String) {
        let encoded = address.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        if let wazeURL = URL(string: "waze://?q=\(encoded)&navigate=yes") {
            openURL(wazeURL) { accepted in
                if !accepted {
                    openAppleMaps(address: address)
                }
            }
        }
    }

    private func openAppleMaps(address: String) {
        let encoded = address.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        if let url = URL(string: "http://maps.apple.com/?q=\(encoded)") {
            openURL(url)
        }
    }
}
