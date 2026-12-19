import SwiftUI

struct ItemCustomizationSheet: View {
    @EnvironmentObject var store: CustomerStore
    @Environment(\.dismiss) private var dismiss

    let item: MenuItem

    @State private var selectedVariantId: String = ""
    @State private var selectedDough: String = "בצק דק"
    @State private var sesameCrust: Bool = false
    @State private var selectedToppingsA: Set<String> = []
    @State private var selectedToppingsB: Set<String> = []
    @State private var biancaExtraMozz: Bool = false

    @State private var selectedPastaSauce: String = "שמנת"
    @State private var pastaGratin: String = "ללא"

    @State private var selectedSaladBread: String = "לחם שום"
    @State private var selectedExtraSaladSauces: Set<String> = []

    @State private var breadExtraCheese: String = "ללא"
    @State private var selectedBagelExtras: Set<String> = []

    @State private var dealSideChoice: String = "שתייה 1.5 ליטר"
    @State private var dealSaladChoice: String = "סלט יווני"
    @State private var drinkFlavor: String = "קוקה קולה"

    @State private var itemNotes: String = ""
    @State private var quantity: Int = 1

    private var activeVariant: MenuVariant? {
        guard let variants = item.variants, !variants.isEmpty else { return nil }
        return variants.first(where: { $0.id == selectedVariantId }) ?? variants.first
    }

    private var isPersonalSize: Bool {
        activeVariant?.id == "personal"
    }

    private var toppingAPrice: Int {
        isPersonalSize ? 3 : 10
    }

    private var toppingBPrice: Int {
        isPersonalSize ? 5 : 12
    }

    private var unitPrice: Int {
        var total = activeVariant?.price ?? item.price
        switch item.customizationType {
        case "pizza", "special_pizza", "special_pizza_bianca":
            total += selectedToppingsA.count * toppingAPrice
            total += selectedToppingsB.count * toppingBPrice
            if item.customizationType == "special_pizza_bianca" && biancaExtraMozz {
                total += 10
            }
        case "pasta":
            if pastaGratin != "ללא" {
                total += 10
            }
        case "salad_with_bread", "salad_no_bread":
            total += selectedExtraSaladSauces.count * 2
        case "bread":
            if breadExtraCheese != "ללא" {
                total += isPersonalSize ? 3 : 10
            }
        case "bagel":
            total += selectedBagelExtras.count * 3
        case "deal_family_meal":
            if dealSaladChoice != "סלט יווני" && dealSaladChoice != "סלט טונה" {
                total += 3
            }
        default:
            break
        }
        return total
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(item.name)
                            .font(.title2.weight(.bold))
                            .foregroundStyle(NapoliTheme.espresso)
                        if !item.description.isEmpty {
                            Text(item.description)
                                .font(.subheadline)
                                .foregroundStyle(NapoliTheme.mutedText)
                        }
                    }

                    if let variants = item.variants, variants.count > 1 {
                        sectionHeader("בחירת גודל")
                        HStack(spacing: 8) {
                            ForEach(variants) { v in
                                let chosen = (activeVariant?.id == v.id)
                                Button {
                                    selectedVariantId = v.id
                                } label: {
                                    VStack(spacing: 4) {
                                        Text(v.label)
                                            .font(.subheadline.weight(.bold))
                                        Text("₪\(v.price)")
                                            .font(.caption)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 10)
                                    .background(chosen ? NapoliTheme.crimson : NapoliTheme.warmSurface)
                                    .foregroundStyle(chosen ? .white : NapoliTheme.espresso)
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                                }
                            }
                        }
                    }

                    customizationSections

                    sectionHeader("הערות למטבח (אופציונלי)")
                    TextField("למשל: בלי בצל, חתוך ל־8, אפייה חזקה...", text: $itemNotes)
                        .padding(12)
                        .background(NapoliTheme.cardWhite)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(NapoliTheme.border, lineWidth: 1))

                    HStack {
                        Text("כמות")
                            .font(.headline)
                            .foregroundStyle(NapoliTheme.espresso)
                        Spacer()
                        HStack(spacing: 16) {
                            Button {
                                if quantity > 1 { quantity -= 1 }
                            } label: {
                                Image(systemName: "minus.circle.fill")
                                    .font(.title2)
                                    .foregroundStyle(quantity > 1 ? NapoliTheme.crimson : NapoliTheme.border)
                            }
                            Text("\(quantity)")
                                .font(.title3.weight(.bold))
                                .frame(minWidth: 28)
                            Button {
                                quantity += 1
                            } label: {
                                Image(systemName: "plus.circle.fill")
                                    .font(.title2)
                                    .foregroundStyle(NapoliTheme.crimson)
                            }
                        }
                    }
                    .padding(.top, 4)
                }
                .padding(18)
            }
            .background(NapoliTheme.cream)
            .safeAreaInset(edge: .bottom) {
                Button {
                    addSelectedItem()
                } label: {
                    HStack {
                        Text("הוסף לסל")
                            .font(.headline)
                        Spacer()
                        Text(NapoliTheme.formatNIS(unitPrice * quantity))
                            .font(.headline.weight(.black))
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 15)
                    .background(NapoliTheme.crimson)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(NapoliTheme.cream.opacity(0.96))
                }
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("סגור") { dismiss() }
                        .foregroundStyle(NapoliTheme.espresso)
                }
            }
            .onAppear {
                if let first = item.variants?.first {
                    selectedVariantId = first.id
                }
                if let firstSauce = store.pastaSauces.first {
                    selectedPastaSauce = firstSauce
                }
            }
        }
    }

    @ViewBuilder
    private var customizationSections: some View {
        switch item.customizationType {
        case "pizza", "special_pizza", "special_pizza_bianca":
            doughSection
            if item.customizationType == "special_pizza_bianca" {
                Toggle("תוספת גבינת מוצרלה (+₪10)", isOn: $biancaExtraMozz)
                    .tint(NapoliTheme.crimson)
                    .padding(12)
                    .background(NapoliTheme.cardWhite)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            toppingsGrid(
                title: "תוספות קטגוריה א׳ (+₪\(toppingAPrice) ליחידה)",
                list: store.toppingsA,
                selection: $selectedToppingsA
            )
            toppingsGrid(
                title: "תוספות קטגוריה ב׳ (+₪\(toppingBPrice) ליחידה)",
                list: store.toppingsB,
                selection: $selectedToppingsB
            )

        case "pasta":
            sectionHeader("בחירת רוטב")
            choiceGrid(options: store.pastaSauces, selected: $selectedPastaSauce)
            sectionHeader("הקרמה (+₪10)")
            choiceGrid(
                options: ["ללא", "הקרמה גבינה צהובה (+₪10)", "הקרמה בולגרית (+₪10)"],
                selected: $pastaGratin
            )

        case "salad_with_bread":
            sectionHeader("בחירת לחם (כלול במנה)")
            choiceGrid(options: ["לחם שום", "לחם זעתר"], selected: $selectedSaladBread)
            Text("מוגש עם רוטב אלף האיים ורוטב שום")
                .font(.caption)
                .foregroundStyle(NapoliTheme.basil)
            toppingsGrid(
                title: "רטבים נוספים (+₪2 ליחידה)",
                list: store.saladExtraSauces,
                selection: $selectedExtraSaladSauces
            )

        case "salad_no_bread":
            Text("מוגש ללא תוספת לחם")
                .font(.caption)
                .foregroundStyle(NapoliTheme.mutedText)
            toppingsGrid(
                title: "רטבים נוספים (+₪2 ליחידה)",
                list: store.saladExtraSauces,
                selection: $selectedExtraSaladSauces
            )

        case "bread":
            let extraP = isPersonalSize ? 3 : 10
            sectionHeader("תוספת גבינה (+₪\(extraP))")
            choiceGrid(
                options: ["ללא", "גבינה צהובה (+₪\(extraP))", "גבינה בולגרית (+₪\(extraP))"],
                selected: $breadExtraCheese
            )

        case "bagel":
            Text("מוגש עם סלט אישי. כל תוספת נוספת +₪3")
                .font(.caption)
                .foregroundStyle(NapoliTheme.basil)
            toppingsGrid(
                title: "תוספות נוספות (+₪3 ליחידה)",
                list: ["זיתים ירוקים", "זיתים שחורים", "תירס", "פטריות טריות", "בצל סגול", "טונה", "בולגרית", "ביצה קשה", "אקסטרה גבינה"],
                selection: $selectedBagelExtras
            )

        case "deal_side":
            doughSection
            sectionHeader("בחירת תוספת למבצע")
            choiceGrid(options: ["שתייה 1.5 ליטר", "לחם שום", "לחם זעתר"], selected: $dealSideChoice)

        case "deal_dough":
            doughSection

        case "deal_family_meal":
            doughSection
            sectionHeader("בחירת סלט לארוחה")
            choiceGrid(
                options: ["סלט יווני", "סלט טונה", "סלט חלומי (+₪3)", "סלט פטה (+₪3)", "סלט פסטה (+₪3)", "סלט טוסט (+₪3)", "סלט קיסר (+₪3)", "סלט פנצ׳נלה (+₪3)"],
                selected: $dealSaladChoice
            )
            sectionHeader("בחירת לחם")
            choiceGrid(options: ["לחם שום", "לחם זעתר"], selected: $selectedSaladBread)

        case "drink_choice":
            sectionHeader("בחירת טעם")
            let options = item.id == "drink_water_soda"
                ? ["מים מינרליים", "סודה"]
                : ["קוקה קולה", "קולה זירו", "ספרייט", "פאנטה", "ענבים", "תפוזים"]
            choiceGrid(options: options, selected: $drinkFlavor)

        default:
            EmptyView()
        }
    }

    private var doughSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionHeader("סוג בצק (בצק טרי ולא קפוא)")
            choiceGrid(options: ["בצק דק", "בצק עבה"], selected: $selectedDough)
            Toggle("שומשום בקצוות (ללא תוספת תשלום)", isOn: $sesameCrust)
                .tint(NapoliTheme.crimson)
                .padding(12)
                .background(NapoliTheme.cardWhite)
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }

    private func sectionHeader(_ title: String) -> some View {
        Text(title)
            .font(.headline)
            .foregroundStyle(NapoliTheme.espresso)
    }

    private func choiceGrid(options: [String], selected: Binding<String>) -> some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 125), spacing: 8)], spacing: 8) {
            ForEach(options, id: \.self) { opt in
                let isChosen = selected.wrappedValue == opt
                Button {
                    selected.wrappedValue = opt
                } label: {
                    Text(opt)
                        .font(.subheadline.weight(.medium))
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 10)
                        .background(isChosen ? NapoliTheme.crimson : NapoliTheme.cardWhite)
                        .foregroundStyle(isChosen ? .white : NapoliTheme.espresso)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(isChosen ? NapoliTheme.crimson : NapoliTheme.border, lineWidth: 1)
                        )
                }
            }
        }
    }

    private func toppingsGrid(title: String, list: [String], selection: Binding<Set<String>>) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionHeader(title)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 115), spacing: 8)], spacing: 8) {
                ForEach(list, id: \.self) { top in
                    let isChosen = selection.wrappedValue.contains(top)
                    Button {
                        if isChosen {
                            selection.wrappedValue.remove(top)
                        } else {
                            selection.wrappedValue.insert(top)
                        }
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: isChosen ? "checkmark.circle.fill" : "circle")
                                .font(.caption)
                            Text(top)
                                .font(.caption.weight(.semibold))
                                .lineLimit(1)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 9)
                        .background(isChosen ? NapoliTheme.basil : NapoliTheme.cardWhite)
                        .foregroundStyle(isChosen ? .white : NapoliTheme.espresso)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(isChosen ? NapoliTheme.basil : NapoliTheme.border, lineWidth: 1)
                        )
                    }
                }
            }
        }
    }

    private func addSelectedItem() {
        var opts: [String] = []
        switch item.customizationType {
        case "pizza", "special_pizza", "special_pizza_bianca":
            opts.append(selectedDough)
            if sesameCrust { opts.append("שומשום בקצוות") }
            if item.customizationType == "special_pizza_bianca" && biancaExtraMozz {
                opts.append("תוספת גבינת מוצרלה (+₪10)")
            }
            for t in selectedToppingsA.sorted() { opts.append("\(t) (+₪\(toppingAPrice))") }
            for t in selectedToppingsB.sorted() { opts.append("\(t) (+₪\(toppingBPrice))") }
        case "pasta":
            opts.append("רוטב: \(selectedPastaSauce)")
            if pastaGratin != "ללא" { opts.append(pastaGratin) }
        case "salad_with_bread":
            opts.append(selectedSaladBread)
            for s in selectedExtraSaladSauces.sorted() { opts.append("רוטב נוסף: \(s) (+₪2)") }
        case "salad_no_bread":
            for s in selectedExtraSaladSauces.sorted() { opts.append("רוטב נוסף: \(s) (+₪2)") }
        case "bread":
            if breadExtraCheese != "ללא" { opts.append(breadExtraCheese) }
        case "bagel":
            for e in selectedBagelExtras.sorted() { opts.append("תוספת: \(e) (+₪3)") }
        case "deal_side":
            opts.append(selectedDough)
            if sesameCrust { opts.append("שומשום בקצוות") }
            opts.append("תוספת למבצע: \(dealSideChoice)")
        case "deal_dough":
            opts.append(selectedDough)
            if sesameCrust { opts.append("שומשום בקצוות") }
        case "deal_family_meal":
            opts.append(selectedDough)
            if sesameCrust { opts.append("שומשום בקצוות") }
            opts.append(dealSaladChoice)
            opts.append(selectedSaladBread)
        case "drink_choice":
            opts.append(drinkFlavor)
        default:
            break
        }

        let cartItem = CartItem(
            id: UUID(),
            menuItemId: item.id,
            name: item.name,
            variantLabel: activeVariant?.label,
            options: opts,
            notes: itemNotes.trimmingCharacters(in: .whitespacesAndNewlines),
            quantity: quantity,
            unitPrice: unitPrice
        )
        store.addToCart(cartItem)
        dismiss()
    }
}
