import SwiftUI

struct MenuView: View {
    @EnvironmentObject var store: CustomerStore
    @State private var selectedCategoryId: String = "all"
    @State private var searchText: String = ""
    @State private var activeItem: MenuItem?

    private var filteredItems: [MenuItem] {
        store.items.filter { item in
            let matchesCat = (selectedCategoryId == "all") || (item.categoryId == selectedCategoryId)
            let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
            let matchesSearch = q.isEmpty ||
                item.name.localizedCaseInsensitiveContains(q) ||
                item.description.localizedCaseInsensitiveContains(q)
            return matchesCat && matchesSearch
        }
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                NapoliTheme.cream.ignoresSafeArea()

                ScrollView {
                    LazyVStack(spacing: 16, pinnedViews: [.sectionHeaders]) {
                        heroHeader

                        Section {
                            if store.isLoadingMenu && store.items.isEmpty {
                                ProgressView("טוען את התפריט...")
                                    .padding(.vertical, 60)
                            } else if filteredItems.isEmpty {
                                VStack(spacing: 10) {
                                    Image(systemName: "magnifyingglass")
                                        .font(.system(size: 36))
                                        .foregroundStyle(NapoliTheme.mutedText)
                                    Text("לא נמצאו מנות תואמות")
                                        .font(.headline)
                                        .foregroundStyle(NapoliTheme.espresso)
                                }
                                .padding(.vertical, 50)
                            } else {
                                if selectedCategoryId == "all" && searchText.isEmpty {
                                    ForEach(store.categories) { cat in
                                        let catItems = filteredItems.filter { $0.categoryId == cat.id }
                                        if !catItems.isEmpty {
                                            categorySection(cat: cat, items: catItems)
                                        }
                                    }
                                } else {
                                    VStack(spacing: 12) {
                                        ForEach(filteredItems) { item in
                                            menuCard(item)
                                        }
                                    }
                                    .padding(.horizontal, 16)
                                }
                            }
                            NapoliLegalLinks()
                                .padding(.top, 8)
                            Spacer(minLength: store.cartItemCount > 0 ? 96 : 24)
                        } header: {
                            stickyFilterHeader
                        }
                    }
                }
                .refreshable {
                    await store.loadMenu()
                }

                if store.cartItemCount > 0 {
                    floatingCartBar
                }
            }
            .navigationBarHidden(true)
            .sheet(item: $activeItem) { item in
                ItemCustomizationSheet(item: item)
                    .environmentObject(store)
                    .environment(\.layoutDirection, .rightToLeft)
            }
        }
    }

    private var heroHeader: some View {
        ZStack {
            LinearGradient(
                colors: [NapoliTheme.espresso, Color(hex: 0x331B18)],
                startPoint: .topTrailing,
                endPoint: .bottomLeading
            )
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .center) {
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 8) {
                            Text("נאפולי")
                                .font(.system(size: 32, weight: .black))
                                .foregroundStyle(NapoliTheme.cream)
                            Text("NAPOLI")
                                .font(.caption.weight(.bold))
                                .tracking(2)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(NapoliTheme.crimson)
                                .foregroundStyle(.white)
                                .clipShape(Capsule())
                        }
                        Text("פיצרייה ומטבח איטלקי • בצק טרי ולא קפוא")
                            .font(.subheadline)
                            .foregroundStyle(NapoliTheme.cream.opacity(0.85))
                    }
                    Spacer()
                    Link(destination: NapoliTheme.restaurantPhoneURL) {
                        VStack(spacing: 2) {
                            Image(systemName: "phone.fill")
                                .font(.subheadline)
                            Text(NapoliTheme.restaurantPhone)
                                .font(.caption2.weight(.bold))
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(NapoliTheme.basil)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }
                // Italian tricolor accent bar
                HStack(spacing: 0) {
                    NapoliTheme.basil
                    Color.white.opacity(0.9)
                    NapoliTheme.crimson
                }
                .frame(height: 3)
                .clipShape(Capsule())
            }
            .padding(.horizontal, 18)
            .padding(.top, 14)
            .padding(.bottom, 16)
        }
    }

    private var stickyFilterHeader: some View {
        VStack(spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(NapoliTheme.mutedText)
                TextField("חיפוש פיצה, פסטה, סלט, מבצע...", text: $searchText)
                    .textFieldStyle(.plain)
                if !searchText.isEmpty {
                    Button {
                        searchText = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(NapoliTheme.mutedText)
                    }
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(NapoliTheme.cardWhite)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(NapoliTheme.border, lineWidth: 1)
            )
            .padding(.horizontal, 16)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    categoryPill(id: "all", title: "הכל", icon: "square.grid.2x2.fill")
                    ForEach(store.categories) { cat in
                        categoryPill(id: cat.id, title: cat.name, icon: cat.icon)
                    }
                }
                .padding(.horizontal, 16)
            }
        }
        .padding(.vertical, 10)
        .background(NapoliTheme.cream.opacity(0.97))
        .overlay(Divider(), alignment: .bottom)
    }

    private func categoryPill(id: String, title: String, icon: String) -> some View {
        let isSelected = selectedCategoryId == id
        return Button {
            withAnimation(.easeInOut(duration: 0.18)) {
                selectedCategoryId = id
            }
        } label: {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.caption)
                Text(title)
                    .font(.subheadline.weight(.semibold))
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(isSelected ? NapoliTheme.crimson : NapoliTheme.cardWhite)
            .foregroundStyle(isSelected ? .white : NapoliTheme.espresso)
            .clipShape(Capsule())
            .overlay(
                Capsule()
                    .stroke(isSelected ? NapoliTheme.crimson : NapoliTheme.border, lineWidth: 1)
            )
        }
    }

    private func categorySection(cat: MenuCategory, items: [MenuItem]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: cat.icon)
                    .foregroundStyle(NapoliTheme.crimson)
                Text(cat.name)
                    .font(.title3.weight(.bold))
                    .foregroundStyle(NapoliTheme.espresso)
                Spacer()
                Text("\(items.count) מנות")
                    .font(.caption)
                    .foregroundStyle(NapoliTheme.mutedText)
            }
            .padding(.horizontal, 18)
            .padding(.top, 6)

            VStack(spacing: 10) {
                ForEach(items) { item in
                    menuCard(item)
                }
            }
            .padding(.horizontal, 16)
        }
    }

    private func menuCard(_ item: MenuItem) -> some View {
        Button {
            if item.available {
                activeItem = item
            }
        } label: {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 6) {
                        Text(item.name)
                            .font(.headline)
                            .foregroundStyle(item.available ? NapoliTheme.espresso : NapoliTheme.mutedText)
                            .multilineTextAlignment(.leading)
                        if !item.available {
                            Text("אזל מהמלאי")
                                .font(.caption2.weight(.bold))
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(Color.gray.opacity(0.2))
                                .foregroundStyle(NapoliTheme.mutedText)
                                .clipShape(Capsule())
                        }
                    }

                    if !item.description.isEmpty {
                        Text(item.description)
                            .font(.subheadline)
                            .foregroundStyle(NapoliTheme.mutedText)
                            .multilineTextAlignment(.leading)
                            .lineLimit(3)
                    }

                    if let variants = item.variants, variants.count > 1 {
                        HStack(spacing: 6) {
                            ForEach(variants) { v in
                                Text("\(v.label) ₪\(v.price)")
                                    .font(.caption2.weight(.semibold))
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(NapoliTheme.warmSurface)
                                    .foregroundStyle(NapoliTheme.espresso)
                                    .clipShape(Capsule())
                            }
                        }
                        .padding(.top, 2)
                    }
                }

                Spacer(minLength: 8)

                VStack(alignment: .trailing, spacing: 10) {
                    Text(item.displayPriceText)
                        .font(.headline.weight(.bold))
                        .foregroundStyle(item.available ? NapoliTheme.crimson : NapoliTheme.mutedText)

                    if item.available {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundStyle(NapoliTheme.crimson)
                    }
                }
            }
            .padding(14)
            .background(NapoliTheme.cardWhite)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(NapoliTheme.border, lineWidth: 1)
            )
            .opacity(item.available ? 1.0 : 0.58)
        }
        .buttonStyle(.plain)
        .disabled(!item.available)
    }

    private var floatingCartBar: some View {
        Button {
            store.selectedTab = 1
        } label: {
            HStack {
                HStack(spacing: 8) {
                    Text("\(store.cartItemCount)")
                        .font(.subheadline.weight(.bold))
                        .frame(width: 28, height: 28)
                        .background(Color.white.opacity(0.22))
                        .clipShape(Circle())
                    Text("לסל הקניות ולהזמנה")
                        .font(.headline)
                }
                Spacer()
                Text(NapoliTheme.formatNIS(store.cartTotalNIS))
                    .font(.headline.weight(.black))
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 18)
            .padding(.vertical, 14)
            .background(NapoliTheme.crimson)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .shadow(color: NapoliTheme.espresso.opacity(0.22), radius: 10, y: 4)
            .padding(.horizontal, 16)
            .padding(.bottom, 12)
        }
    }
}
