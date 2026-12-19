import SwiftUI

struct ShopMenuManagerView: View {
    @EnvironmentObject var store: ShopStore
    @State private var selectedCatId: String = "all"
    @State private var searchText: String = ""
    @State private var editingItem: MenuItem?

    private var filteredItems: [MenuItem] {
        store.menuItems.filter { item in
            let catOK = selectedCatId == "all" || item.categoryId == selectedCatId
            let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
            let searchOK = q.isEmpty || item.name.localizedCaseInsensitiveContains(q)
            return catOK && searchOK
        }
    }

    var body: some View {
        VStack(spacing: 12) {
            // Search + category strip
            HStack(spacing: 10) {
                HStack(spacing: 8) {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(NapoliTheme.mutedText)
                    TextField("חיפוש מנה לעריכה...", text: $searchText)
                        .textFieldStyle(.plain)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(NapoliTheme.cardWhite)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(NapoliTheme.border, lineWidth: 1))
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    catButton(id: "all", name: "הכל")
                    ForEach(store.categories) { cat in
                        catButton(id: cat.id, name: cat.name)
                    }
                }
                .padding(.horizontal, 16)
            }

            ScrollView {
                LazyVStack(spacing: 10) {
                    ForEach(filteredItems) { item in
                        menuManagerRow(item)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 24)
            }
        }
        .sheet(item: $editingItem) { item in
            PriceEditorSheet(item: item)
                .environmentObject(store)
                .environment(\.layoutDirection, .rightToLeft)
        }
    }

    private func catButton(id: String, name: String) -> some View {
        let active = selectedCatId == id
        return Button {
            selectedCatId = id
        } label: {
            Text(name)
                .font(.subheadline.weight(.semibold))
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(active ? NapoliTheme.crimson : NapoliTheme.cardWhite)
                .foregroundStyle(active ? .white : NapoliTheme.espresso)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(active ? NapoliTheme.crimson : NapoliTheme.border, lineWidth: 1))
        }
    }

    private func menuManagerRow(_ item: MenuItem) -> some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Text(item.name)
                    .font(.headline)
                    .foregroundStyle(item.available ? NapoliTheme.espresso : NapoliTheme.mutedText)
                if let variants = item.variants, variants.count > 1 {
                    Text(variants.map { "\($0.label): ₪\($0.price)" }.joined(separator: " | "))
                        .font(.caption)
                        .foregroundStyle(NapoliTheme.mutedText)
                } else {
                    Text(NapoliTheme.formatNIS(item.price))
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(NapoliTheme.crimson)
                }
            }

            Spacer()

            Button {
                editingItem = item
            } label: {
                Label("ערוך מחיר", systemImage: "pencil")
                    .font(.subheadline.weight(.semibold))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(NapoliTheme.warmSurface)
                    .foregroundStyle(NapoliTheme.espresso)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
            }

            Button {
                Task { await store.toggleAvailability(item: item) }
            } label: {
                Text(item.available ? "זמין" : "אזל")
                    .font(.subheadline.weight(.bold))
                    .frame(minWidth: 66)
                    .padding(.vertical, 8)
                    .background(item.available ? NapoliTheme.basil : Color.gray.opacity(0.3))
                    .foregroundStyle(item.available ? .white : NapoliTheme.espresso)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
            }
        }
        .padding(14)
        .background(NapoliTheme.cardWhite)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(NapoliTheme.border, lineWidth: 1))
    }
}

struct PriceEditorSheet: View {
    @EnvironmentObject var store: ShopStore
    @Environment(\.dismiss) private var dismiss
    let item: MenuItem

    @State private var basePriceText: String = ""
    @State private var variantTexts: [String: String] = [:]
    @State private var isSaving: Bool = false

    var body: some View {
        NavigationStack {
            Form {
                Section("שם המנה") {
                    Text(item.name)
                        .font(.headline)
                }

                if let variants = item.variants, variants.count > 1 {
                    Section("מחירים לפי גודל (₪)") {
                        ForEach(variants) { v in
                            HStack {
                                Text(v.label)
                                Spacer()
                                TextField("₪", text: Binding(
                                    get: { variantTexts[v.id] ?? String(v.price) },
                                    set: { variantTexts[v.id] = $0 }
                                ))
                                .keyboardType(.numberPad)
                                .multilineTextAlignment(.trailing)
                                .frame(width: 90)
                            }
                        }
                    }
                } else {
                    Section("מחיר (₪)") {
                        TextField("מחיר בשקלים", text: $basePriceText)
                            .keyboardType(.numberPad)
                    }
                }
            }
            .navigationTitle("עריכת מחיר")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("ביטול") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(isSaving ? "שומר..." : "שמור") {
                        Task { await save() }
                    }
                    .disabled(isSaving)
                    .fontWeight(.bold)
                }
            }
            .onAppear {
                basePriceText = String(item.price)
                if let variants = item.variants {
                    for v in variants {
                        variantTexts[v.id] = String(v.price)
                    }
                }
            }
        }
    }

    private func save() async {
        isSaving = true
        if let variants = item.variants, variants.count > 1 {
            var vp: [String: Int] = [:]
            for v in variants {
                if let val = Int(variantTexts[v.id] ?? ""), val >= 0 {
                    vp[v.id] = val
                }
            }
            await store.updateItemPricing(itemId: item.id, price: nil, variantPrices: vp)
        } else if let p = Int(basePriceText), p >= 0 {
            await store.updateItemPricing(itemId: item.id, price: p, variantPrices: nil)
        }
        isSaving = false
        dismiss()
    }
}
