import SwiftUI

struct CartCheckoutView: View {
    @EnvironmentObject var store: CustomerStore

    @State private var orderType: String = "delivery"
    @State private var customerName: String = ""
    @State private var customerPhone: String = ""
    @State private var address: String = ""
    @State private var paymentMethod: String = "credit"
    @State private var notes: String = ""
    @State private var validationAlert: String?

    var body: some View {
        NavigationStack {
            ZStack {
                NapoliTheme.cream.ignoresSafeArea()

                if store.cart.isEmpty {
                    VStack(spacing: 14) {
                        Image(systemName: "bag")
                            .font(.system(size: 52))
                            .foregroundStyle(NapoliTheme.mutedText)
                        Text("סל הקניות ריק")
                            .font(.title2.weight(.bold))
                            .foregroundStyle(NapoliTheme.espresso)
                        Text("הוסיפו פיצות, פסטות או מבצעים מהתפריט כדי להתחיל הזמנה")
                            .font(.subheadline)
                            .foregroundStyle(NapoliTheme.mutedText)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 36)
                        Button {
                            store.selectedTab = 0
                        } label: {
                            Text("חזרה לתפריט")
                                .font(.headline)
                                .foregroundStyle(.white)
                                .padding(.horizontal, 28)
                                .padding(.vertical, 12)
                                .background(NapoliTheme.crimson)
                                .clipShape(Capsule())
                        }
                        .padding(.top, 6)
                    }
                } else {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 18) {
                            // Cart items
                            VStack(spacing: 10) {
                                ForEach(store.cart) { item in
                                    cartRow(item)
                                }
                            }

                            // Delivery / Pickup
                            VStack(alignment: .leading, spacing: 10) {
                                Text("אופן קבלה")
                                    .font(.headline)
                                    .foregroundStyle(NapoliTheme.espresso)
                                Picker("אופן קבלה", selection: $orderType) {
                                    Text("משלוח").tag("delivery")
                                    Text("איסוף עצמי").tag("pickup")
                                }
                                .pickerStyle(.segmented)
                            }
                            .padding(14)
                            .background(NapoliTheme.cardWhite)
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                            .overlay(RoundedRectangle(cornerRadius: 16).stroke(NapoliTheme.border, lineWidth: 1))

                            // Customer details
                            VStack(alignment: .leading, spacing: 12) {
                                Text("פרטי הזמנה")
                                    .font(.headline)
                                    .foregroundStyle(NapoliTheme.espresso)

                                fieldBox("שם מלא", text: $customerName)
                                fieldBox("טלפון לחזרה", text: $customerPhone, keyboard: .phonePad)
                                if orderType == "delivery" {
                                    fieldBox("כתובת מלאה (עיר, רחוב, בית, דירה)", text: $address)
                                }

                                Text("אמצעי תשלום")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(NapoliTheme.espresso)
                                    .padding(.top, 4)

                                Picker("אמצעי תשלום", selection: $paymentMethod) {
                                    Text("אשראי").tag("credit")
                                    Text("מזומן").tag("cash")
                                    Text("ביט").tag("bit")
                                }
                                .pickerStyle(.segmented)

                                fieldBox("הערות להזמנה / לשליח (אופציונלי)", text: $notes)
                            }
                            .padding(14)
                            .background(NapoliTheme.cardWhite)
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                            .overlay(RoundedRectangle(cornerRadius: 16).stroke(NapoliTheme.border, lineWidth: 1))

                            // Total + Submit
                            VStack(spacing: 12) {
                                HStack {
                                    Text("סה״כ לתשלום")
                                        .font(.title3.weight(.bold))
                                        .foregroundStyle(NapoliTheme.espresso)
                                    Spacer()
                                    Text(NapoliTheme.formatNIS(store.cartTotalNIS))
                                        .font(.title2.weight(.black))
                                        .foregroundStyle(NapoliTheme.crimson)
                                }

                                Button {
                                    Task { await handleSubmit() }
                                } label: {
                                    HStack {
                                        if store.isSubmittingOrder {
                                            ProgressView().tint(.white)
                                        }
                                        Text(store.isSubmittingOrder ? "שולח הזמנה..." : "שלח הזמנה לנאפולי")
                                            .font(.headline)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 16)
                                    .background(NapoliTheme.crimson)
                                    .foregroundStyle(.white)
                                    .clipShape(RoundedRectangle(cornerRadius: 14))
                                }
                                .disabled(store.isSubmittingOrder)
                            }
                            .padding(16)
                            .background(NapoliTheme.cardWhite)
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                            .overlay(RoundedRectangle(cornerRadius: 16).stroke(NapoliTheme.border, lineWidth: 1))
                        }
                        .padding(16)
                    }
                }
            }
            .navigationTitle("סל קניות")
            .alert("נא להשלים פרטים", isPresented: Binding(
                get: { validationAlert != nil },
                set: { if !$0 { validationAlert = nil } }
            )) {
                Button("הבנתי", role: .cancel) {}
            } message: {
                Text(validationAlert ?? "")
            }
        }
    }

    private func cartRow(_ item: CartItem) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(item.variantLabel != nil ? "\(item.name) (\(item.variantLabel!))" : item.name)
                        .font(.headline)
                        .foregroundStyle(NapoliTheme.espresso)
                    if !item.options.isEmpty {
                        Text(item.options.joined(separator: " • "))
                            .font(.caption)
                            .foregroundStyle(NapoliTheme.mutedText)
                    }
                    if !item.notes.isEmpty {
                        Text("הערה: \(item.notes)")
                            .font(.caption)
                            .foregroundStyle(NapoliTheme.gold)
                    }
                }
                Spacer()
                Text(NapoliTheme.formatNIS(item.lineTotal))
                    .font(.headline.weight(.bold))
                    .foregroundStyle(NapoliTheme.crimson)
            }

            HStack {
                Spacer()
                HStack(spacing: 14) {
                    Button {
                        store.updateQuantity(for: item.id, delta: -1)
                    } label: {
                        Image(systemName: item.quantity == 1 ? "trash.circle.fill" : "minus.circle.fill")
                            .font(.title3)
                            .foregroundStyle(NapoliTheme.crimson)
                    }
                    Text("\(item.quantity)")
                        .font(.subheadline.weight(.bold))
                    Button {
                        store.updateQuantity(for: item.id, delta: 1)
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                            .foregroundStyle(NapoliTheme.crimson)
                    }
                }
            }
        }
        .padding(14)
        .background(NapoliTheme.cardWhite)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(NapoliTheme.border, lineWidth: 1))
    }

    private func fieldBox(_ placeholder: String, text: Binding<String>, keyboard: UIKeyboardType = .default) -> some View {
        TextField(placeholder, text: text)
            .keyboardType(keyboard)
            .padding(12)
            .background(NapoliTheme.warmSurface.opacity(0.65))
            .clipShape(RoundedRectangle(cornerRadius: 10))
    }

    private func handleSubmit() async {
        if customerName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            validationAlert = "אנא הזינו שם מלא."
            return
        }
        if customerPhone.trimmingCharacters(in: .whitespacesAndNewlines).count < 7 {
            validationAlert = "אנא הזינו מספר טלפון תקין."
            return
        }
        if orderType == "delivery" && address.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            validationAlert = "אנא הזינו כתובת למשלוח."
            return
        }
        let created = await store.submitOrder(
            customerName: customerName,
            customerPhone: customerPhone,
            orderType: orderType,
            address: address,
            notes: notes,
            paymentMethod: paymentMethod
        )
        if created == nil, let err = store.errorMessage {
            validationAlert = err
        }
    }
}
