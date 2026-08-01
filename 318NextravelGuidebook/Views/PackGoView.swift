import SwiftUI

struct PackGoView: View {
    @ObservedObject var store: AppDataStore
    @State private var showAddList = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                DiagonalBanner(
                    imageName: "bannerPack",
                    title: "Pack & Go",
                    subtitle: "Checklists, plans, and phrases"
                )
                .padding(.top, 8)

                PassportSectionHeader(title: "Packing Manifest")

                Picker("Section", selection: $store.packGoSegment) {
                    ForEach(PackGoSegment.allCases) { segment in
                        Text(segment.title.uppercased()).tag(segment)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .onChange(of: store.packGoSegment) { newValue in
                    if newValue == .packing {
                        store.lastViewedListType = .packing
                    } else if newValue == .itinerary {
                        store.lastViewedListType = .itinerary
                    }
                    HapticFeedback.light()
                }

                Group {
                    switch store.packGoSegment {
                    case .packing:
                        tripListsContent(type: .packing)
                    case .itinerary:
                        tripListsContent(type: .itinerary)
                    case .phrases:
                        PhrasesView(store: store)
                    }
                }
            }
            .screenBackground()
            .navigationBarHidden(true)
            .sheet(isPresented: $showAddList) {
                AddTripListSheet(store: store, type: currentListType)
            }
        }
    }

    private var currentListType: TripListType {
        store.packGoSegment == .itinerary ? .itinerary : .packing
    }

    @ViewBuilder
    private func tripListsContent(type: TripListType) -> some View {
        let lists = store.lists(for: type)
        ZStack(alignment: .bottomTrailing) {
            VStack(spacing: 0) {
                if type == .packing {
                    templateStrip
                }

                if lists.isEmpty {
                    EmptyStateView(
                        title: "Your Packing Journey Starts Here!",
                        systemImage: "suitcase.fill"
                    )
                    .frame(maxHeight: .infinity)
                } else {
                    List {
                        ForEach(lists) { list in
                            NavigationLink {
                                TripListDetailView(store: store, listID: list.id)
                            } label: {
                                EmbossedCard {
                                    HStack(alignment: .center, spacing: 12) {
                                        Rectangle()
                                            .fill(Color.appPrimary)
                                            .frame(width: 4)
                                            .padding(.vertical, -4)

                                        VStack(alignment: .leading, spacing: 6) {
                                            Text(list.title.uppercased())
                                                .font(.system(size: 14, weight: .bold, design: .serif))
                                                .tracking(0.8)
                                                .foregroundStyle(Color("AppTextPrimary"))
                                            Text("\(list.items.filter(\.isChecked).count)/\(list.items.count) READY")
                                                .font(.system(size: 11, weight: .medium, design: .monospaced))
                                                .foregroundStyle(Color("AppTextSecondary"))
                                        }
                                        Spacer()
                                        Image(systemName: list.isFullyChecked ? "checkmark.seal.fill" : "chevron.right")
                                            .foregroundStyle(list.isFullyChecked ? Color.appPrimary : Color("AppTextSecondary"))
                                    }
                                }
                            }
                            .listRowInsets(EdgeInsets(top: 7, leading: 16, bottom: 7, trailing: 16))
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                            .swipeActions(edge: .leading, allowsFullSwipe: false) {
                                Button {
                                    store.duplicateTripList(list)
                                } label: {
                                    Label("Copy", systemImage: "plus.square.on.square")
                                }
                                .tint(Color.appPrimary)
                            }
                        }
                        .onDelete { indexSet in
                            for index in indexSet {
                                store.deleteTripList(lists[index])
                            }
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                    .padding(.bottom, 88)
                }
            }

            Button {
                showAddList = true
                HapticFeedback.light()
            } label: {
                Text("+ LIST")
                    .font(.system(size: 12, weight: .bold, design: .serif))
                    .tracking(1.5)
                    .foregroundStyle(Color("AppTextPrimary"))
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                    .background(
                        RoundedRectangle(cornerRadius: 3, style: .continuous)
                            .fill(Color.appPrimary)
                            .shadow(color: Color.black.opacity(0.35), radius: 0, x: 2, y: 3)
                    )
                    .overlay {
                        RoundedRectangle(cornerRadius: 3, style: .continuous)
                            .strokeBorder(Color.appAccent, lineWidth: 1.5)
                    }
            }
            .buttonStyle(.plain)
            .padding(.trailing, 22)
            .padding(.bottom, 96)
        }
    }

    private var templateStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(PackingTemplate.allCases) { template in
                    Button {
                        store.addList(from: template)
                        HapticFeedback.medium()
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: template.symbol)
                            Text(template.title.uppercased())
                                .font(.system(size: 10, weight: .bold, design: .serif))
                                .tracking(0.8)
                        }
                        .foregroundStyle(Color("AppTextPrimary"))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(
                            RoundedRectangle(cornerRadius: 3, style: .continuous)
                                .fill(Color("AppSurface"))
                        )
                        .overlay {
                            RoundedRectangle(cornerRadius: 3, style: .continuous)
                                .strokeBorder(Color.appAccent.opacity(0.5), lineWidth: 1)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 8)
        }
    }
}

struct TripListDetailView: View {
    @ObservedObject var store: AppDataStore
    let listID: UUID
    @State private var showAddItem = false
    @State private var categoryFilter: PackingCategory?
    @State private var searchText = ""
    @State private var editMode: EditMode = .inactive

    private var list: TripList? {
        store.tripLists.first { $0.id == listID }
    }

    private var canReorder: Bool {
        categoryFilter == nil && searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private var visibleItems: [TripItem] {
        guard let list else { return [] }
        return list.items.filter { item in
            if let categoryFilter, item.category != categoryFilter { return false }
            let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !query.isEmpty else { return true }
            return item.title.localizedCaseInsensitiveContains(query)
        }
    }

    var body: some View {
        Group {
            if let list {
                VStack(spacing: 0) {
                    filterBar
                    List {
                        ForEach(visibleItems) { item in
                            Button {
                                guard editMode == .inactive else { return }
                                store.toggleItem(listID: list.id, itemID: item.id)
                            } label: {
                                HStack(spacing: 12) {
                                    Image(systemName: item.isChecked ? "checkmark.square.fill" : "square")
                                        .font(.system(size: 20, weight: .semibold))
                                        .foregroundStyle(item.isChecked ? Color.appPrimary : Color("AppTextSecondary"))
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(item.title)
                                            .font(.system(size: 15, weight: .semibold, design: .default))
                                            .foregroundStyle(Color("AppTextPrimary"))
                                            .strikethrough(item.isChecked, color: Color("AppTextSecondary"))
                                        Label(item.category.title, systemImage: item.category.symbol)
                                            .font(.system(size: 11, weight: .medium, design: .default))
                                            .foregroundStyle(Color("AppTextSecondary"))
                                    }
                                    Spacer()
                                }
                                .padding(.vertical, 4)
                            }
                            .listRowBackground(Color("AppSurface").opacity(0.75))
                        }
                        .onDelete { indexSet in
                            for index in indexSet {
                                store.deleteItem(listID: list.id, itemID: visibleItems[index].id)
                            }
                        }
                        .onMove { source, destination in
                            guard canReorder else { return }
                            store.moveItems(listID: list.id, from: source, to: destination)
                            HapticFeedback.light()
                        }
                    }
                    .environment(\.editMode, $editMode)
                    .scrollContentBackground(.hidden)
                }
                .background(Color("AppBackground"))
                .navigationTitle(list.title)
                .toolbar {
                    ToolbarItem(placement: .primaryAction) {
                        HStack(spacing: 12) {
                            if canReorder {
                                EditButton()
                            }
                            Button {
                                store.duplicateTripList(list)
                                HapticFeedback.medium()
                            } label: {
                                Image(systemName: "plus.square.on.square")
                            }
                            Button {
                                showAddItem = true
                            } label: {
                                Image(systemName: "plus")
                            }
                        }
                    }
                }
                .onChange(of: searchText) { _ in
                    if !canReorder { editMode = .inactive }
                }
                .onChange(of: categoryFilter) { _ in
                    if !canReorder { editMode = .inactive }
                }
                .sheet(isPresented: $showAddItem) {
                    AddTripItemSheet(store: store, listID: list.id)
                }
            } else {
                Text("List not found")
                    .foregroundStyle(Color("AppTextSecondary"))
            }
        }
    }

    private var filterBar: some View {
        VStack(spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(Color("AppTextSecondary"))
                TextField("Search items", text: $searchText)
                    .foregroundStyle(Color("AppTextPrimary"))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color("AppSurface"))
            .padding(.horizontal, 16)
            .padding(.top, 8)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    filterChip(title: "All", selected: categoryFilter == nil) {
                        categoryFilter = nil
                    }
                    ForEach(PackingCategory.allCases) { category in
                        filterChip(title: category.title, selected: categoryFilter == category) {
                            categoryFilter = category
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 8)
            }
        }
    }

    private func filterChip(title: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button {
            action()
            HapticFeedback.light()
        } label: {
            Text(title.uppercased())
                .font(.system(size: 10, weight: .bold, design: .serif))
                .tracking(0.6)
                .foregroundStyle(selected ? Color("AppTextPrimary") : Color("AppTextSecondary"))
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(
                    RoundedRectangle(cornerRadius: 3, style: .continuous)
                        .fill(selected ? Color.appPrimary : Color("AppSurface"))
                )
        }
        .buttonStyle(.plain)
    }
}

struct AddTripListSheet: View {
    @ObservedObject var store: AppDataStore
    let type: TripListType
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var template: PackingTemplate?

    var body: some View {
        NavigationStack {
            Form {
                Section(type == .packing ? "Packing List" : "Itinerary") {
                    TextField("Title", text: $title)
                }
                if type == .packing {
                    Section("Template") {
                        Picker("Template", selection: $template) {
                            Text("None").tag(Optional<PackingTemplate>.none)
                            ForEach(PackingTemplate.allCases) { item in
                                Text(item.title).tag(Optional(item))
                            }
                        }
                        .onChange(of: template) { newValue in
                            if let newValue, title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                                title = newValue.defaultListTitle
                            }
                        }
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .scrollDismissesKeyboard(.interactively)
            .background(Color("AppBackground"))
            .dismissKeyboardOnTap()
            .navigationTitle(type == .packing ? "New Packing List" : "New Itinerary")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        KeyboardDismiss.resign()
                        store.addTripList(title: title, type: type, template: template)
                        dismiss()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") { KeyboardDismiss.resign() }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}

struct AddTripItemSheet: View {
    @ObservedObject var store: AppDataStore
    let listID: UUID
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var category: PackingCategory = .other

    var body: some View {
        NavigationStack {
            Form {
                Section("Item") {
                    TextField("Item name", text: $title)
                    Picker("Category", selection: $category) {
                        ForEach(PackingCategory.allCases) { cat in
                            Text(cat.title).tag(cat)
                        }
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .scrollDismissesKeyboard(.interactively)
            .background(Color("AppBackground"))
            .dismissKeyboardOnTap()
            .navigationTitle("Add Item")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        KeyboardDismiss.resign()
                        store.addItem(to: listID, title: title, category: category)
                        dismiss()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") { KeyboardDismiss.resign() }
                }
            }
        }
        .presentationDetents([.medium])
    }
}
