import SwiftUI
import Charts

struct StatsView: View {
    @ObservedObject var store: AppDataStore

    private var visitedCount: Int {
        store.destinations.filter(\.visited).count
    }

    private var plannedCount: Int {
        store.destinations.filter { !$0.visited }.count
    }

    private var tripStatusData: [NamedCount] {
        [
            NamedCount(name: "Visited", count: visitedCount),
            NamedCount(name: "Planned", count: plannedCount)
        ].filter { $0.count > 0 }
    }

    private var countryData: [NamedCount] {
        Dictionary(grouping: store.destinations, by: \.country)
            .map { NamedCount(name: $0.key, count: $0.value.count) }
            .sorted { $0.count > $1.count }
            .prefix(8)
            .map { $0 }
    }

    private var packingProgressData: [ListProgress] {
        store.lists(for: .packing).prefix(6).map { list in
            let total = max(list.items.count, 1)
            let checked = list.items.filter(\.isChecked).count
            return ListProgress(
                title: list.title,
                progress: Double(checked) / Double(total),
                checked: checked,
                total: list.items.count
            )
        }
    }

    private var categoryData: [NamedCount] {
        let items = store.tripLists.flatMap(\.items)
        return Dictionary(grouping: items, by: \.category)
            .map { NamedCount(name: $0.key.title, count: $0.value.count) }
            .sorted { $0.count > $1.count }
    }

    private var overviewBars: [NamedCount] {
        [
            NamedCount(name: "Destinations", count: store.destinationsAdded),
            NamedCount(name: "Trips done", count: store.tripsCompleted),
            NamedCount(name: "Checklists", count: store.checklistsCompleted),
            NamedCount(name: "Streak", count: store.streakDays),
            NamedCount(name: "Awards", count: store.achievementsUnlocked.count)
        ]
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                DiagonalBanner(
                    imageName: "bannerPassport",
                    title: "Statistics",
                    subtitle: "Charts from your travel data"
                )
                .padding(.top, 8)

                chartCard(title: "Activity Overview") {
                    if overviewBars.allSatisfy({ $0.count == 0 }) {
                        emptyChartNote("Add trips and checklists to see overview bars.")
                    } else {
                        Chart(overviewBars) { item in
                            BarMark(
                                x: .value("Metric", item.name),
                                y: .value("Count", item.count)
                            )
                            .foregroundStyle(Color.appPrimary)
                            .cornerRadius(3)
                        }
                        .chartYAxis {
                            AxisMarks(position: .leading)
                        }
                        .frame(height: 180)
                    }
                }

                chartCard(title: "Trip Status") {
                    if tripStatusData.isEmpty {
                        emptyChartNote("No destinations yet.")
                    } else {
                        Chart(tripStatusData) { item in
                            BarMark(
                                x: .value("Count", item.count),
                                y: .value("Status", item.name)
                            )
                            .foregroundStyle(
                                item.name == "Visited" ? Color.appPrimary : Color.appAccent
                            )
                            .cornerRadius(3)
                        }
                        .frame(height: 120)

                        HStack(spacing: 20) {
                            legendStat(label: "Visited", value: "\(visitedCount)")
                            legendStat(label: "Planned", value: "\(plannedCount)")
                            legendStat(label: "Total", value: "\(store.destinations.count)")
                        }
                        .padding(.top, 4)
                    }
                }

                chartCard(title: "Top Countries") {
                    if countryData.isEmpty {
                        emptyChartNote("Countries appear after you add destinations.")
                    } else {
                        Chart(countryData) { item in
                            BarMark(
                                x: .value("Count", item.count),
                                y: .value("Country", item.name)
                            )
                            .foregroundStyle(Color.appAccent)
                            .cornerRadius(3)
                        }
                        .frame(height: CGFloat(max(140, countryData.count * 28)))
                    }
                }

                chartCard(title: "Packing Progress") {
                    if packingProgressData.isEmpty {
                        emptyChartNote("Create packing lists to track readiness.")
                    } else {
                        Chart(packingProgressData) { item in
                            BarMark(
                                x: .value("Progress", item.progress),
                                y: .value("List", item.title)
                            )
                            .foregroundStyle(Color.appPrimary)
                            .cornerRadius(3)
                            .annotation(position: .trailing, alignment: .leading) {
                                Text("\(item.checked)/\(item.total)")
                                    .font(.system(size: 10, weight: .medium, design: .monospaced))
                                    .foregroundStyle(Color("AppTextSecondary"))
                            }
                        }
                        .chartXScale(domain: 0...1)
                        .chartXAxis {
                            AxisMarks(values: [0, 0.5, 1]) { value in
                                AxisGridLine()
                                AxisValueLabel {
                                    if let d = value.as(Double.self) {
                                        Text("\(Int(d * 100))%")
                                            .font(.system(size: 9, design: .monospaced))
                                    }
                                }
                            }
                        }
                        .frame(height: CGFloat(max(140, packingProgressData.count * 32)))
                    }
                }

                chartCard(title: "Items by Category") {
                    if categoryData.isEmpty {
                        emptyChartNote("Packing items will group by category here.")
                    } else {
                        Chart(categoryData) { item in
                            BarMark(
                                x: .value("Category", item.name),
                                y: .value("Items", item.count)
                            )
                            .foregroundStyle(Color.appPrimary.opacity(0.85))
                            .cornerRadius(3)
                        }
                        .chartXAxis {
                            AxisMarks { value in
                                AxisValueLabel {
                                    if let name = value.as(String.self) {
                                        Text(name)
                                            .font(.system(size: 9, weight: .medium))
                                            .lineLimit(1)
                                    }
                                }
                            }
                        }
                        .frame(height: 180)
                    }
                }

                chartCard(title: "Awards Progress") {
                    let unlocked = store.achievementsUnlocked.count
                    let total = AchievementID.allCases.count
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text("\(unlocked) / \(total) UNLOCKED")
                                .font(.system(size: 12, weight: .bold, design: .monospaced))
                                .foregroundStyle(Color("AppTextPrimary"))
                            Spacer()
                            Text("\(Int((Double(unlocked) / Double(max(total, 1))) * 100))%")
                                .font(.system(size: 12, weight: .bold, design: .monospaced))
                                .foregroundStyle(Color.appAccent)
                        }
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 2, style: .continuous)
                                    .fill(Color("AppBackground").opacity(0.8))
                                RoundedRectangle(cornerRadius: 2, style: .continuous)
                                    .fill(Color.appAccent)
                                    .frame(width: geo.size.width * CGFloat(unlocked) / CGFloat(max(total, 1)))
                            }
                        }
                        .frame(height: 10)
                    }
                }
                .padding(.bottom, 110)
            }
        }
        .screenBackground()
        .navigationTitle("Statistics")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Color("AppBackground"), for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
    }

    private func chartCard<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title.uppercased())
                .font(.system(size: 11, weight: .bold, design: .serif))
                .tracking(1.0)
                .foregroundStyle(Color("AppTextSecondary"))

            content()
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 4, style: .continuous)
                .fill(Color("AppSurface"))
                .shadow(color: Color.black.opacity(0.35), radius: 0, x: 2, y: 3)
        )
        .overlay(alignment: .leading) {
            Rectangle()
                .fill(Color.appAccent)
                .frame(width: 3)
                .padding(.vertical, 8)
        }
        .overlay {
            RoundedRectangle(cornerRadius: 4, style: .continuous)
                .strokeBorder(
                    Color.appAccent.opacity(0.4),
                    style: StrokeStyle(lineWidth: 1.2, dash: [5, 3])
                )
        }
        .padding(.horizontal, 16)
    }

    private func emptyChartNote(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 13, weight: .medium, design: .default))
            .foregroundStyle(Color("AppTextSecondary"))
            .frame(maxWidth: .infinity, minHeight: 80, alignment: .center)
            .multilineTextAlignment(.center)
    }

    private func legendStat(label: String, value: String) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.system(size: 16, weight: .bold, design: .monospaced))
                .foregroundStyle(Color("AppTextPrimary"))
            Text(label.uppercased())
                .font(.system(size: 9, weight: .bold, design: .serif))
                .tracking(0.6)
                .foregroundStyle(Color("AppTextSecondary"))
        }
    }
}

private struct NamedCount: Identifiable {
    let id = UUID()
    let name: String
    let count: Int
}

private struct ListProgress: Identifiable {
    let id = UUID()
    let title: String
    let progress: Double
    let checked: Int
    let total: Int
}
