import SwiftUI

struct AwardsView: View {
    @ObservedObject var store: AppDataStore

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    DiagonalBanner(
                        imageName: "bannerPassport",
                        title: "Awards",
                        subtitle: "Stamps earned on your journey"
                    )
                    .padding(.top, 8)

                    PassportSectionHeader(title: "Stamp Collection")

                    Picker("Sort", selection: $store.awardsSortMode) {
                        ForEach(AwardsSortMode.allCases) { mode in
                            Text(mode.title).tag(mode)
                        }
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal, 16)
                    .onChange(of: store.awardsSortMode) { _ in
                        HapticFeedback.light()
                    }

                    LazyVStack(spacing: 12) {
                        ForEach(store.sortedAchievements()) { achievement in
                            let unlocked = store.achievementsUnlocked.contains(achievement)
                            let progress = achievement.progress(in: store)
                            EmbossedCard {
                                HStack(spacing: 14) {
                                    ZStack {
                                        Circle()
                                            .strokeBorder(
                                                Color.appAccent.opacity(unlocked ? 0.9 : 0.3),
                                                lineWidth: 2
                                            )
                                            .frame(width: 50, height: 50)
                                        Circle()
                                            .strokeBorder(
                                                Color.appPrimary.opacity(unlocked ? 0.7 : 0.2),
                                                style: StrokeStyle(lineWidth: 1, dash: [3, 2])
                                            )
                                            .frame(width: 40, height: 40)
                                        Image(systemName: achievement.symbolName)
                                            .font(.system(size: 18, weight: .bold))
                                            .foregroundStyle(unlocked ? Color.appPrimary : Color("AppTextSecondary"))
                                    }
                                    .rotationEffect(.degrees(unlocked ? -10 : 0))
                                    .shadow(
                                        color: unlocked ? Color.black.opacity(0.35) : Color.clear,
                                        radius: 0,
                                        x: 2,
                                        y: 3
                                    )

                                    VStack(alignment: .leading, spacing: 6) {
                                        Text(achievement.title.uppercased())
                                            .font(.system(size: 14, weight: .bold, design: .serif))
                                            .tracking(0.9)
                                            .foregroundStyle(Color("AppTextPrimary"))
                                        Text(achievement.detail)
                                            .font(.system(size: 12, weight: .medium, design: .default))
                                            .foregroundStyle(Color("AppTextSecondary"))
                                        if !unlocked {
                                            ProgressView(value: progress)
                                                .tint(Color.appPrimary)
                                            Text("\(achievement.currentValue(in: store))/\(achievement.targetValue)")
                                                .font(.system(size: 10, weight: .medium, design: .monospaced))
                                                .foregroundStyle(Color("AppTextSecondary"))
                                        }
                                    }
                                    Spacer()
                                    Text(unlocked ? "STAMPED" : "LOCKED")
                                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                                        .tracking(0.8)
                                        .foregroundStyle(unlocked ? Color.appAccent : Color("AppTextSecondary"))
                                }
                                .opacity(unlocked ? 1 : 0.85)
                            }
                            .padding(.horizontal, 16)
                        }
                    }
                    .padding(.bottom, 110)
                }
            }
            .screenBackground()
            .navigationBarHidden(true)
        }
    }
}
