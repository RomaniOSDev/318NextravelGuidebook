import SwiftUI

struct DestinationsView: View {
    @ObservedObject var store: AppDataStore
    @State private var showAddSheet = false
    @State private var searchText = ""
    @State private var filter: DestinationFilter = .all
    @State private var packingDestination: Destination?
    @State private var spendDestinationID: UUID?

    private var filteredDestinations: [Destination] {
        store.destinations.filter { destination in
            switch filter {
            case .all: break
            case .planned: if destination.visited { return false }
            case .visited: if !destination.visited { return false }
            }
            let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !query.isEmpty else { return true }
            return destination.name.localizedCaseInsensitiveContains(query)
                || destination.country.localizedCaseInsensitiveContains(query)
                || destination.note.localizedCaseInsensitiveContains(query)
        }
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottomTrailing) {
                VStack(spacing: 0) {
                    DiagonalBanner(
                        imageName: "bannerPassport",
                        title: "Destinations",
                        subtitle: "Your passport of dream trips"
                    )
                    .padding(.top, 8)
                    .padding(.bottom, 6)

                    dailyTipCard
                        .padding(.horizontal, 16)
                        .padding(.bottom, 8)

                    PassportSectionHeader(title: "Departure")

                    searchAndFilter
                        .padding(.bottom, 4)

                    if store.destinations.isEmpty {
                        Spacer()
                        EmptyStateView(
                            title: "Tap + to add your dream trips",
                            systemImage: "globe.americas.fill"
                        )
                        Spacer()
                    } else if filteredDestinations.isEmpty {
                        Spacer()
                        EmptyStateView(
                            title: "No trips match your search",
                            systemImage: "magnifyingglass"
                        )
                        Spacer()
                    } else {
                        List {
                            ForEach(filteredDestinations) { destination in
                                TicketStubCard(
                                    destination: destination,
                                    totalSpend: store.totalSpend(for: destination.id),
                                    onOpenSpendLog: {
                                        spendDestinationID = destination.id
                                    },
                                    onCreatePackingList: {
                                        packingDestination = destination
                                    }
                                )
                                .listRowInsets(EdgeInsets(top: 8, leading: 0, bottom: 8, trailing: 0))
                                .listRowBackground(Color.clear)
                                .listRowSeparator(.hidden)
                                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                    if !destination.visited {
                                        Button {
                                            store.markVisited(destination)
                                        } label: {
                                            Label("Visited", systemImage: "checkmark.circle.fill")
                                        }
                                        .tint(Color.appPrimary)
                                    }
                                    Button(role: .destructive) {
                                        store.deleteDestination(destination)
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                }
                            }
                        }
                        .listStyle(.plain)
                        .scrollContentBackground(.hidden)
                    }
                }
                .padding(.bottom, 88)

                Button {
                    showAddSheet = true
                    HapticFeedback.light()
                } label: {
                    Text("+ ADD")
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
            .screenBackground()
            .navigationBarHidden(true)
            .background {
                NavigationLink(
                    destination: Group {
                        if let spendDestinationID {
                            SpendLogView(store: store, destinationID: spendDestinationID)
                        }
                    },
                    isActive: Binding(
                        get: { spendDestinationID != nil },
                        set: { if !$0 { spendDestinationID = nil } }
                    )
                ) {
                    EmptyView()
                }
                .hidden()
            }
            .sheet(isPresented: $showAddSheet) {
                AddDestinationSheet(store: store)
            }
            .confirmationDialog(
                "Packing list template",
                isPresented: Binding(
                    get: { packingDestination != nil },
                    set: { if !$0 { packingDestination = nil } }
                ),
                titleVisibility: .visible
            ) {
                Button("Basic") {
                    if let destination = packingDestination {
                        store.createPackingList(for: destination)
                    }
                    packingDestination = nil
                }
                ForEach(PackingTemplate.allCases) { template in
                    Button(template.title) {
                        if let destination = packingDestination {
                            store.createPackingList(for: destination, template: template)
                        }
                        packingDestination = nil
                    }
                }
                Button("Cancel", role: .cancel) {
                    packingDestination = nil
                }
            }
        }
    }

    private var dailyTipCard: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "lightbulb.fill")
                .foregroundStyle(Color.appAccent)
                .font(.system(size: 14, weight: .bold))
            VStack(alignment: .leading, spacing: 4) {
                Text("TODAY'S TIP")
                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                    .tracking(1.2)
                    .foregroundStyle(Color.appAccent)
                Text(TravelTips.tip())
                    .font(.system(size: 12, weight: .medium, design: .default))
                    .foregroundStyle(Color("AppTextPrimary"))
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 4, style: .continuous)
                .fill(Color("AppSurface"))
                .shadow(color: Color.black.opacity(0.25), radius: 0, x: 2, y: 2)
        )
        .overlay {
            RoundedRectangle(cornerRadius: 4, style: .continuous)
                .strokeBorder(Color.appAccent.opacity(0.35), style: StrokeStyle(lineWidth: 1, dash: [4, 3]))
        }
    }

    private var searchAndFilter: some View {
        VStack(spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(Color("AppTextSecondary"))
                TextField("Search city or country", text: $searchText)
                    .foregroundStyle(Color("AppTextPrimary"))
                if !searchText.isEmpty {
                    Button {
                        searchText = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(Color("AppTextSecondary"))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(Color("AppSurface"))
            .padding(.horizontal, 16)

            HStack(spacing: 8) {
                ForEach(DestinationFilter.allCases) { option in
                    Button {
                        filter = option
                        HapticFeedback.light()
                    } label: {
                        Text(option.title.uppercased())
                            .font(.system(size: 10, weight: .bold, design: .serif))
                            .tracking(0.8)
                            .foregroundStyle(filter == option ? Color("AppTextPrimary") : Color("AppTextSecondary"))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 7)
                            .background(
                                RoundedRectangle(cornerRadius: 3, style: .continuous)
                                    .fill(filter == option ? Color.appPrimary : Color("AppSurface"))
                            )
                    }
                    .buttonStyle(.plain)
                }
                Spacer()
            }
            .padding(.horizontal, 16)
        }
    }
}

struct AddDestinationSheet: View {
    @ObservedObject var store: AppDataStore
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var country = ""
    @State private var note = ""
    @State private var hasDate = false
    @State private var plannedDate = Date()
    @State private var hasLimit = false
    @State private var limitText = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Destination") {
                    TextField("City or place", text: $name)
                    TextField("Country", text: $country)
                    TextField("Note (optional)", text: $note)
                }
                Section("Plan") {
                    Toggle("Planned date", isOn: $hasDate)
                    if hasDate {
                        DatePicker("Date", selection: $plannedDate, displayedComponents: .date)
                    }
                }
                Section("Spend") {
                    Toggle("Set limit", isOn: $hasLimit)
                    if hasLimit {
                        TextField("Limit amount", text: $limitText)
                            .keyboardType(.decimalPad)
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .scrollDismissesKeyboard(.interactively)
            .background(Color("AppBackground"))
            .dismissKeyboardOnTap()
            .navigationTitle("New Trip")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        KeyboardDismiss.resign()
                        store.addDestination(
                            name: name,
                            country: country,
                            note: note,
                            plannedDate: hasDate ? plannedDate : nil,
                            spendLimit: hasLimit ? AmountFormat.parse(limitText) : nil
                        )
                        dismiss()
                    }
                    .disabled(
                        name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                            || country.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                    )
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
