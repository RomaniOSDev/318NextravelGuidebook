import Foundation
import Combine

final class AppDataStore: ObservableObject {
    static let shared = AppDataStore()

    @Published var hasSeenOnboarding: Bool {
        didSet { persist() }
    }

    @Published var destinations: [Destination] {
        didSet { persist() }
    }

    @Published var tripLists: [TripList] {
        didSet { persist() }
    }

    @Published var spendEntries: [SpendEntry] {
        didSet { persist() }
    }

    @Published var lastViewedListType: TripListType {
        didSet { persist() }
    }

    @Published var selectedLanguage: PhraseLanguage? {
        didSet { persist() }
    }

    @Published var favoritePhrases: Set<String> {
        didSet { persist() }
    }

    @Published var destinationsAdded: Int {
        didSet { persist() }
    }

    @Published var checklistsCompleted: Int {
        didSet { persist() }
    }

    @Published var tripsCompleted: Int {
        didSet { persist() }
    }

    @Published var streakDays: Int {
        didSet { persist() }
    }

    @Published var lastActivityDate: String {
        didSet { persist() }
    }

    @Published var achievementsUnlocked: Set<AchievementID> {
        didSet { persist() }
    }

    @Published var pendingAchievementBanner: AchievementID?
    @Published var selectedTab: MainTab = .destinations
    @Published var packGoSegment: PackGoSegment = .packing
    @Published var highlightedListID: UUID?

    @Published var soundEnabled: Bool {
        didSet { UserDefaults.standard.set(soundEnabled, forKey: Self.soundKey) }
    }

    @Published var hapticsEnabled: Bool {
        didSet { UserDefaults.standard.set(hapticsEnabled, forKey: Self.hapticsKey) }
    }

    @Published var appearanceMode: AppearanceMode {
        didSet { UserDefaults.standard.set(appearanceMode.rawValue, forKey: Self.appearanceKey) }
    }

    @Published var accentStyle: AccentStyle {
        didSet {
            UserDefaults.standard.set(accentStyle.rawValue, forKey: Self.accentKey)
            objectWillChange.send()
        }
    }

    @Published var awardsSortMode: AwardsSortMode {
        didSet { UserDefaults.standard.set(awardsSortMode.rawValue, forKey: Self.awardsSortKey) }
    }

    @Published var remindersEnabled: Bool {
        didSet {
            UserDefaults.standard.set(remindersEnabled, forKey: Self.remindersEnabledKey)
            guard !isBootstrapping else { return }
            refreshReminders()
        }
    }

    @Published var reminderDaysBefore: Int {
        didSet {
            UserDefaults.standard.set(reminderDaysBefore, forKey: Self.reminderDaysKey)
            guard !isBootstrapping else { return }
            refreshReminders()
        }
    }

    private let defaultsKey = "AppDataStore.v1"
    private static let soundKey = "AppPrefs.soundEnabled"
    private static let hapticsKey = "AppPrefs.hapticsEnabled"
    private static let appearanceKey = "AppPrefs.appearanceMode"
    private static let accentKey = "AppPrefs.accentStyle"
    private static let awardsSortKey = "AppPrefs.awardsSortMode"
    private static let remindersEnabledKey = "AppPrefs.remindersEnabled"
    private static let reminderDaysKey = "AppPrefs.reminderDaysBefore"
    private var achievementQueue: [AchievementID] = []
    private var isLoading = false
    private var isBootstrapping = true

    private init() {
        let snapshot = Self.loadSnapshot()
        hasSeenOnboarding = snapshot.hasSeenOnboarding
        destinations = snapshot.destinations
        tripLists = snapshot.tripLists
        spendEntries = snapshot.spendEntries ?? []
        lastViewedListType = TripListType(rawValue: snapshot.lastViewedListType) ?? .packing
        selectedLanguage = snapshot.selectedLanguage.flatMap(PhraseLanguage.init(rawValue:))
        favoritePhrases = Set(snapshot.favoritePhrases)
        destinationsAdded = snapshot.destinationsAdded
        checklistsCompleted = snapshot.checklistsCompleted
        tripsCompleted = snapshot.tripsCompleted
        streakDays = snapshot.streakDays
        lastActivityDate = snapshot.lastActivityDate
        achievementsUnlocked = Set(snapshot.achievementsUnlocked.compactMap(AchievementID.init(rawValue:)))
        soundEnabled = Self.boolPref(Self.soundKey, default: true)
        hapticsEnabled = Self.boolPref(Self.hapticsKey, default: true)
        appearanceMode = AppearanceMode(rawValue: UserDefaults.standard.string(forKey: Self.appearanceKey) ?? "") ?? .dark
        accentStyle = AccentStyle(rawValue: UserDefaults.standard.string(forKey: Self.accentKey) ?? "") ?? .forest
        awardsSortMode = AwardsSortMode(rawValue: UserDefaults.standard.string(forKey: Self.awardsSortKey) ?? "") ?? .defaultOrder
        let days = UserDefaults.standard.object(forKey: Self.reminderDaysKey) as? Int
        reminderDaysBefore = days ?? 3
        remindersEnabled = Self.boolPref(Self.remindersEnabledKey, default: false)
        packGoSegment = lastViewedListType == .itinerary ? .itinerary : .packing
        isBootstrapping = false
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleDataReset),
            name: .dataReset,
            object: nil
        )
        refreshReminders()
    }

    private static func boolPref(_ key: String, default defaultValue: Bool) -> Bool {
        if UserDefaults.standard.object(forKey: key) == nil { return defaultValue }
        return UserDefaults.standard.bool(forKey: key)
    }

    // MARK: - Destinations

    func addDestination(name: String, country: String, note: String, plannedDate: Date?, spendLimit: Double? = nil) {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedCountry = country.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty, !trimmedCountry.isEmpty else { return }
        destinations.insert(
            Destination(
                name: trimmedName,
                country: trimmedCountry,
                note: note.trimmingCharacters(in: .whitespacesAndNewlines),
                plannedDate: plannedDate,
                spendLimit: spendLimit
            ),
            at: 0
        )
        destinationsAdded += 1
        HapticFeedback.medium()
        HapticFeedback.playSuccessSound()
        recordActivity()
        evaluateAchievements()
        refreshReminders()
    }

    func updateSpendLimit(for destinationID: UUID, limit: Double?) {
        guard let index = destinations.firstIndex(where: { $0.id == destinationID }) else { return }
        destinations[index].spendLimit = limit
    }

    func markVisited(_ destination: Destination) {
        guard let index = destinations.firstIndex(where: { $0.id == destination.id }) else { return }
        if destinations[index].visited { return }
        destinations[index].visited = true
        tripsCompleted += 1
        HapticFeedback.success()
        HapticFeedback.playCompleteSound()
        recordActivity()
        evaluateAchievements()
        ReminderScheduler.cancel(for: destination.id)
        refreshReminders()
    }

    func deleteDestination(_ destination: Destination) {
        destinations.removeAll { $0.id == destination.id }
        spendEntries.removeAll { $0.destinationID == destination.id }
        ReminderScheduler.cancel(for: destination.id)
        refreshReminders()
    }

    func createPackingList(for destination: Destination, template: PackingTemplate? = nil) {
        let items = template?.items ?? [
            TripItem(title: "Passport / ID", category: .documents),
            TripItem(title: "Phone charger", category: .electronics),
            TripItem(title: "Comfortable shoes", category: .clothing),
            TripItem(title: "Toiletry kit", category: .toiletries)
        ]
        let title = template.map { "\(destination.name) · \($0.title)" } ?? destination.name
        let list = TripList(
            title: title,
            type: .packing,
            items: items,
            destinationID: destination.id
        )
        tripLists.insert(list, at: 0)
        lastViewedListType = .packing
        packGoSegment = .packing
        highlightedListID = list.id
        selectedTab = .packGo
        HapticFeedback.soft()
        recordActivity()
        NotificationCenter.default.post(name: .switchToPackGoTab, object: nil)
    }

    // MARK: - Trip lists

    func addTripList(title: String, type: TripListType, template: PackingTemplate? = nil) {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        let items = (type == .packing ? template?.items : nil) ?? []
        tripLists.insert(TripList(title: trimmed, type: type, items: items), at: 0)
        lastViewedListType = type
        HapticFeedback.medium()
        recordActivity()
    }

    func addList(from template: PackingTemplate) {
        addTripList(title: template.defaultListTitle, type: .packing, template: template)
    }

    func duplicateTripList(_ list: TripList) {
        let copiedItems = list.items.map {
            TripItem(title: $0.title, category: $0.category, isChecked: false)
        }
        let copy = TripList(
            title: "\(list.title) Copy",
            type: list.type,
            items: copiedItems,
            destinationID: list.destinationID
        )
        tripLists.insert(copy, at: 0)
        highlightedListID = copy.id
        HapticFeedback.medium()
        recordActivity()
    }

    func deleteTripList(_ list: TripList) {
        tripLists.removeAll { $0.id == list.id }
    }

    func addItem(to listID: UUID, title: String, category: PackingCategory) {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        guard let index = tripLists.firstIndex(where: { $0.id == listID }) else { return }
        tripLists[index].items.append(TripItem(title: trimmed, category: category))
        recordActivity()
    }

    func toggleItem(listID: UUID, itemID: UUID) {
        guard let listIndex = tripLists.firstIndex(where: { $0.id == listID }) else { return }
        guard let itemIndex = tripLists[listIndex].items.firstIndex(where: { $0.id == itemID }) else { return }
        tripLists[listIndex].items[itemIndex].isChecked.toggle()
        if tripLists[listIndex].items[itemIndex].isChecked {
            HapticFeedback.soft()
            HapticFeedback.playCompleteSound()
        }
        if tripLists[listIndex].isFullyChecked && !tripLists[listIndex].completedCounted {
            tripLists[listIndex].completedCounted = true
            checklistsCompleted += 1
            HapticFeedback.success()
            evaluateAchievements()
        }
        recordActivity()
    }

    func deleteItem(listID: UUID, itemID: UUID) {
        guard let listIndex = tripLists.firstIndex(where: { $0.id == listID }) else { return }
        tripLists[listIndex].items.removeAll { $0.id == itemID }
    }

    func moveItems(listID: UUID, from source: IndexSet, to destination: Int) {
        guard let listIndex = tripLists.firstIndex(where: { $0.id == listID }) else { return }
        tripLists[listIndex].items.move(fromOffsets: source, toOffset: destination)
    }

    func lists(for type: TripListType) -> [TripList] {
        tripLists.filter { $0.type == type }
    }

    // MARK: - Spend log

    func spendEntries(for destinationID: UUID) -> [SpendEntry] {
        spendEntries
            .filter { $0.destinationID == destinationID }
            .sorted { $0.createdAt > $1.createdAt }
    }

    func totalSpend(for destinationID: UUID) -> Double {
        spendEntries(for: destinationID).reduce(0) { $0 + $1.amount }
    }

    func addSpend(destinationID: UUID, title: String, amount: Double) {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, amount > 0 else { return }
        spendEntries.insert(
            SpendEntry(destinationID: destinationID, title: trimmed, amount: amount),
            at: 0
        )
        HapticFeedback.soft()
        recordActivity()
    }

    func deleteSpend(_ entry: SpendEntry) {
        spendEntries.removeAll { $0.id == entry.id }
    }

    // MARK: - Phrases

    func toggleFavoritePhrase(_ id: String) {
        if favoritePhrases.contains(id) {
            favoritePhrases.remove(id)
        } else {
            favoritePhrases.insert(id)
            HapticFeedback.light()
        }
        recordActivity()
    }

    func selectLanguage(_ language: PhraseLanguage) {
        selectedLanguage = language
        HapticFeedback.light()
        recordActivity()
    }

    // MARK: - Awards

    func sortedAchievements() -> [AchievementID] {
        let all = AchievementID.allCases
        switch awardsSortMode {
        case .defaultOrder:
            return all
        case .unlockedFirst:
            return all.sorted { lhs, rhs in
                let lu = achievementsUnlocked.contains(lhs)
                let ru = achievementsUnlocked.contains(rhs)
                if lu != ru { return lu && !ru }
                return lhs.rawValue < rhs.rawValue
            }
        case .progressFirst:
            return all.sorted { lhs, rhs in
                let lu = achievementsUnlocked.contains(lhs)
                let ru = achievementsUnlocked.contains(rhs)
                if lu != ru { return !lu && ru }
                let lp = lhs.progress(in: self)
                let rp = rhs.progress(in: self)
                if lp != rp { return lp > rp }
                return lhs.rawValue < rhs.rawValue
            }
        }
    }

    // MARK: - Achievements

    func evaluateAchievements() {
        let checks: [(AchievementID, Bool)] = [
            (.firstStep, destinationsAdded >= 1),
            (.worldExplorer, destinationsAdded >= 10),
            (.readyTraveler, checklistsCompleted >= 1),
            (.powerUser, destinationsAdded >= 50),
            (.activeUser, tripsCompleted >= 10),
            (.dedicatedUser, tripsCompleted >= 50),
            (.threeDayStreak, streakDays >= 3),
            (.weekLongHabit, streakDays >= 7)
        ]

        for (id, met) in checks where met && !achievementsUnlocked.contains(id) {
            achievementsUnlocked.insert(id)
            enqueueAchievement(id)
        }
    }

    func dismissAchievementBanner() {
        pendingAchievementBanner = nil
        if !achievementQueue.isEmpty {
            let next = achievementQueue.removeFirst()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { [weak self] in
                self?.pendingAchievementBanner = next
            }
        }
    }

    private func enqueueAchievement(_ id: AchievementID) {
        if pendingAchievementBanner == nil {
            pendingAchievementBanner = id
        } else {
            achievementQueue.append(id)
        }
    }

    // MARK: - Reminders

    func refreshReminders() {
        ReminderScheduler.reschedule(
            destinations: destinations,
            daysBefore: reminderDaysBefore,
            enabled: remindersEnabled
        )
    }

    func enableRemindersWithPermission() {
        ReminderScheduler.requestPermissionIfNeeded { [weak self] granted in
            guard let self else { return }
            self.remindersEnabled = granted
            if granted {
                self.refreshReminders()
            }
        }
    }

    // MARK: - Streak / Reset

    func recordActivity() {
        let today = Self.dayKey(for: Date())
        if lastActivityDate.isEmpty {
            streakDays = 1
            lastActivityDate = today
            evaluateAchievements()
            return
        }
        if lastActivityDate == today {
            return
        }
        if let last = Self.date(from: lastActivityDate),
           let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: Date()),
           Self.dayKey(for: yesterday) == Self.dayKey(for: last) {
            streakDays += 1
        } else {
            streakDays = 1
        }
        lastActivityDate = today
        evaluateAchievements()
    }

    func completeOnboarding() {
        hasSeenOnboarding = true
        HapticFeedback.success()
    }

    func resetAllData() {
        isLoading = true
        hasSeenOnboarding = false
        destinations = []
        tripLists = []
        spendEntries = []
        lastViewedListType = .packing
        selectedLanguage = nil
        favoritePhrases = []
        destinationsAdded = 0
        checklistsCompleted = 0
        tripsCompleted = 0
        streakDays = 0
        lastActivityDate = ""
        achievementsUnlocked = []
        pendingAchievementBanner = nil
        achievementQueue = []
        selectedTab = .destinations
        packGoSegment = .packing
        highlightedListID = nil
        isLoading = false
        UserDefaults.standard.removeObject(forKey: defaultsKey)
        ReminderScheduler.reschedule(destinations: [], daysBefore: reminderDaysBefore, enabled: false)
        NotificationCenter.default.post(name: .dataReset, object: nil)
    }

    @objc private func handleDataReset() {}

    // MARK: - Persistence

    private func persist() {
        guard !isLoading else { return }
        let snapshot = Snapshot(
            hasSeenOnboarding: hasSeenOnboarding,
            destinations: destinations,
            tripLists: tripLists,
            spendEntries: spendEntries,
            lastViewedListType: lastViewedListType.rawValue,
            selectedLanguage: selectedLanguage?.rawValue,
            favoritePhrases: Array(favoritePhrases),
            destinationsAdded: destinationsAdded,
            checklistsCompleted: checklistsCompleted,
            tripsCompleted: tripsCompleted,
            streakDays: streakDays,
            lastActivityDate: lastActivityDate,
            achievementsUnlocked: achievementsUnlocked.map(\.rawValue)
        )
        guard let data = try? JSONEncoder().encode(snapshot) else { return }
        UserDefaults.standard.set(data, forKey: defaultsKey)
    }

    private static func loadSnapshot() -> Snapshot {
        guard let data = UserDefaults.standard.data(forKey: "AppDataStore.v1"),
              let snapshot = try? JSONDecoder().decode(Snapshot.self, from: data) else {
            return Snapshot.empty
        }
        return snapshot
    }

    static func dayKey(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.calendar = Calendar.current
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: date)
    }

    static func date(from dayKey: String) -> Date? {
        let formatter = DateFormatter()
        formatter.calendar = Calendar.current
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.date(from: dayKey)
    }

    private struct Snapshot: Codable {
        var hasSeenOnboarding: Bool
        var destinations: [Destination]
        var tripLists: [TripList]
        var spendEntries: [SpendEntry]?
        var lastViewedListType: String
        var selectedLanguage: String?
        var favoritePhrases: [String]
        var destinationsAdded: Int
        var checklistsCompleted: Int
        var tripsCompleted: Int
        var streakDays: Int
        var lastActivityDate: String
        var achievementsUnlocked: [String]

        static let empty = Snapshot(
            hasSeenOnboarding: false,
            destinations: [],
            tripLists: [],
            spendEntries: [],
            lastViewedListType: TripListType.packing.rawValue,
            selectedLanguage: nil,
            favoritePhrases: [],
            destinationsAdded: 0,
            checklistsCompleted: 0,
            tripsCompleted: 0,
            streakDays: 0,
            lastActivityDate: "",
            achievementsUnlocked: []
        )
    }
}
