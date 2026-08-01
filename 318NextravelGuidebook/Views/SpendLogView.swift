import SwiftUI

struct SpendLogView: View {
    @ObservedObject var store: AppDataStore
    let destinationID: UUID
    @State private var showAdd = false
    @State private var limitText = ""

    private var destination: Destination? {
        store.destinations.first { $0.id == destinationID }
    }

    private var entries: [SpendEntry] {
        store.spendEntries(for: destinationID)
    }

    private var total: Double {
        store.totalSpend(for: destinationID)
    }

    var body: some View {
        List {
            Section {
                HStack {
                    Text("TOTAL")
                        .font(.system(size: 11, weight: .bold, design: .serif))
                        .tracking(1)
                        .foregroundStyle(Color("AppTextSecondary"))
                    Spacer()
                    Text(AmountFormat.string(total))
                        .font(.system(size: 20, weight: .bold, design: .monospaced))
                        .foregroundStyle(Color.appPrimary)
                }
                if let limit = destination?.spendLimit {
                    HStack {
                        Text("LIMIT")
                            .font(.system(size: 11, weight: .bold, design: .serif))
                            .tracking(1)
                            .foregroundStyle(Color("AppTextSecondary"))
                        Spacer()
                        Text(AmountFormat.string(limit))
                            .font(.system(size: 14, weight: .bold, design: .monospaced))
                            .foregroundStyle(Color("AppTextPrimary"))
                    }
                    ProgressView(value: min(total, limit), total: max(limit, 0.01))
                        .tint(total > limit ? Color.appAccent : Color.appPrimary)
                    if total > limit {
                        Text("Over limit by \(AmountFormat.string(total - limit))")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(Color.appAccent)
                    }
                }
            } header: {
                Text("Summary")
            } footer: {
                Text("Amounts are plain numbers only.")
            }

            Section("Limit") {
                HStack {
                    TextField("Optional limit", text: $limitText)
                        .keyboardType(.decimalPad)
                    Button("Save") {
                        let value = AmountFormat.parse(limitText)
                        store.updateSpendLimit(for: destinationID, limit: value)
                        KeyboardDismiss.resign()
                        HapticFeedback.soft()
                    }
                    .disabled(limitText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                              && destination?.spendLimit == nil)
                }
                if destination?.spendLimit != nil {
                    Button("Clear limit", role: .destructive) {
                        store.updateSpendLimit(for: destinationID, limit: nil)
                        limitText = ""
                    }
                }
            }

            Section("Entries") {
                if entries.isEmpty {
                    Text("No spend entries yet.")
                        .foregroundStyle(Color("AppTextSecondary"))
                } else {
                    ForEach(entries) { entry in
                        HStack {
                            VStack(alignment: .leading, spacing: 3) {
                                Text(entry.title)
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundStyle(Color("AppTextPrimary"))
                                Text(entry.createdAt.formatted(date: .abbreviated, time: .omitted))
                                    .font(.system(size: 11, design: .monospaced))
                                    .foregroundStyle(Color("AppTextSecondary"))
                            }
                            Spacer()
                            Text(AmountFormat.string(entry.amount))
                                .font(.system(size: 15, weight: .bold, design: .monospaced))
                                .foregroundStyle(Color("AppTextPrimary"))
                        }
                        .listRowBackground(Color("AppSurface").opacity(0.75))
                    }
                    .onDelete { indexSet in
                        for index in indexSet {
                            store.deleteSpend(entries[index])
                        }
                    }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(Color("AppBackground"))
        .navigationTitle(destination?.name ?? "Spend Log")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    showAdd = true
                } label: {
                    Image(systemName: "plus")
                }
            }
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") { KeyboardDismiss.resign() }
            }
        }
        .onAppear {
            if let limit = destination?.spendLimit {
                limitText = AmountFormat.string(limit)
            }
        }
        .sheet(isPresented: $showAdd) {
            AddSpendSheet(store: store, destinationID: destinationID)
        }
    }
}

private struct AddSpendSheet: View {
    @ObservedObject var store: AppDataStore
    let destinationID: UUID
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var amountText = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Entry") {
                    TextField("Title", text: $title)
                    TextField("Amount", text: $amountText)
                        .keyboardType(.decimalPad)
                }
            }
            .scrollContentBackground(.hidden)
            .scrollDismissesKeyboard(.interactively)
            .background(Color("AppBackground"))
            .dismissKeyboardOnTap()
            .navigationTitle("Add Spend")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        KeyboardDismiss.resign()
                        guard let amount = AmountFormat.parse(amountText) else { return }
                        store.addSpend(destinationID: destinationID, title: title, amount: amount)
                        dismiss()
                    }
                    .disabled(
                        title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                            || AmountFormat.parse(amountText) == nil
                    )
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
