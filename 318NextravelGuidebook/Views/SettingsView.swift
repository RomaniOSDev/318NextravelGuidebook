import SwiftUI
import StoreKit
import UIKit

struct SettingsView: View {
    @ObservedObject var store: AppDataStore
    @State private var showResetConfirm = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    DiagonalBanner(
                        imageName: "bannerPack",
                        title: "Settings",
                        subtitle: "Look, reminders, and reset"
                    )
                    .padding(.top, 8)

                    PassportSectionHeader(title: "Appearance")

                    stampedCard(stripe: Color.appPrimary) {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("MODE")
                                .font(.system(size: 10, weight: .bold, design: .monospaced))
                                .foregroundStyle(Color("AppTextSecondary"))
                            Picker("Mode", selection: $store.appearanceMode) {
                                ForEach(AppearanceMode.allCases) { mode in
                                    Text(mode.title).tag(mode)
                                }
                            }
                            .pickerStyle(.segmented)
                            .onChange(of: store.appearanceMode) { _ in
                                HapticFeedback.light()
                            }

                            Text("ACCENT")
                                .font(.system(size: 10, weight: .bold, design: .monospaced))
                                .foregroundStyle(Color("AppTextSecondary"))
                                .padding(.top, 4)

                            HStack(spacing: 10) {
                                ForEach(AccentStyle.allCases) { style in
                                    Button {
                                        store.accentStyle = style
                                        HapticFeedback.light()
                                    } label: {
                                        Circle()
                                            .fill(style.primary)
                                            .frame(width: 28, height: 28)
                                            .overlay {
                                                Circle()
                                                    .strokeBorder(
                                                        store.accentStyle == style ? Color("AppTextPrimary") : Color.clear,
                                                        lineWidth: 2
                                                    )
                                            }
                                            .overlay {
                                                Circle()
                                                    .strokeBorder(style.accent, lineWidth: 1)
                                                    .padding(3)
                                            }
                                    }
                                    .buttonStyle(.plain)
                                }
                                Spacer()
                            }
                        }
                        .padding(14)
                    }

                    PassportSectionHeader(title: "Trip Reminders")

                    stampedCard(stripe: Color.appAccent) {
                        VStack(spacing: 0) {
                            stampedToggleRow(
                                title: "Local Reminders",
                                symbol: "bell.fill",
                                isOn: Binding(
                                    get: { store.remindersEnabled },
                                    set: { enabled in
                                        if enabled {
                                            store.enableRemindersWithPermission()
                                        } else {
                                            store.remindersEnabled = false
                                        }
                                    }
                                )
                            ) { _ in }

                            if store.remindersEnabled {
                                HStack {
                                    Image(systemName: "calendar")
                                        .foregroundStyle(Color.appPrimary)
                                        .frame(width: 24)
                                    Text("DAYS BEFORE")
                                        .font(.system(size: 12, weight: .bold, design: .serif))
                                        .tracking(1.0)
                                        .foregroundStyle(Color("AppTextPrimary"))
                                    Spacer()
                                    Picker("", selection: $store.reminderDaysBefore) {
                                        Text("1").tag(1)
                                        Text("3").tag(3)
                                        Text("7").tag(7)
                                        Text("14").tag(14)
                                    }
                                    .pickerStyle(.menu)
                                    .tint(Color.appPrimary)
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 8)
                            }
                        }
                    }

                    PassportSectionHeader(title: "Feedback")

                    stampedCard(stripe: Color.appPrimary) {
                        VStack(spacing: 0) {
                            stampedToggleRow(
                                title: "Sound Effects",
                                symbol: "speaker.wave.2.fill",
                                isOn: $store.soundEnabled
                            ) { enabled in
                                if enabled { HapticFeedback.playSuccessSound() }
                            }
                            stampedToggleRow(
                                title: "Haptic Feedback",
                                symbol: "iphone.radiowaves.left.and.right",
                                isOn: $store.hapticsEnabled,
                                isLast: true
                            ) { enabled in
                                if enabled { HapticFeedback.light() }
                            }
                        }
                    }

                    PassportSectionHeader(title: "Manifest Stats")

                    stampedCard(stripe: Color.appAccent) {
                        VStack(spacing: 0) {
                            stampedStatRow("Destinations added", "\(store.destinationsAdded)")
                            stampedStatRow("Trips completed", "\(store.tripsCompleted)")
                            stampedStatRow("Checklists completed", "\(store.checklistsCompleted)")
                            stampedStatRow("Current streak", "\(store.streakDays) days")
                            stampedStatRow("Awards unlocked", "\(store.achievementsUnlocked.count)")

                            NavigationLink {
                                StatsView(store: store)
                            } label: {
                                HStack {
                                    Image(systemName: "chart.bar.fill")
                                        .foregroundStyle(Color.appPrimary)
                                        .frame(width: 24)
                                    Text("OPEN CHARTS")
                                        .font(.system(size: 12, weight: .bold, design: .serif))
                                        .tracking(1.0)
                                        .foregroundStyle(Color("AppTextPrimary"))
                                    Spacer()
                                    Text("▸")
                                        .font(.system(size: 14, weight: .bold, design: .monospaced))
                                        .foregroundStyle(Color("AppTextSecondary"))
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 13)
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    PassportSectionHeader(title: "Document Actions")

                    stampedCard(stripe: Color.appPrimary) {
                        VStack(spacing: 0) {
                            stampedActionRow(title: "Rate Us", symbol: "star.fill") {
                                requestReview()
                            }
                            stampedActionRow(title: "Privacy Policy", symbol: "hand.raised.fill") {
                                openURL(AppLink.privacyPolicy)
                            }
                            stampedActionRow(title: "Terms of Use", symbol: "doc.text.fill") {
                                openURL(AppLink.termsOfUse)
                            }
                            stampedActionRow(
                                title: "Reset All Data",
                                symbol: "trash.fill",
                                destructive: true,
                                isLast: true
                            ) {
                                showResetConfirm = true
                            }
                        }
                    }
                    .padding(.bottom, 110)
                }
            }
            .screenBackground()
            .navigationBarHidden(true)
            .confirmationDialog(
                "Reset all travel data?",
                isPresented: $showResetConfirm,
                titleVisibility: .visible
            ) {
                Button("Reset", role: .destructive) {
                    store.resetAllData()
                    HapticFeedback.medium()
                }
                Button("Cancel", role: .cancel) {}
            }
        }
    }

    private func stampedCard<Content: View>(stripe: Color, @ViewBuilder content: () -> Content) -> some View {
        content()
            .padding(.leading, 4)
            .background(
                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .fill(Color("AppSurface"))
                    .shadow(color: Color.black.opacity(0.35), radius: 0, x: 2, y: 3)
            )
            .overlay(alignment: .leading) {
                Rectangle()
                    .fill(stripe)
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

    private func stampedToggleRow(
        title: String,
        symbol: String,
        isOn: Binding<Bool>,
        isLast: Bool = false,
        onChange: @escaping (Bool) -> Void
    ) -> some View {
        VStack(spacing: 0) {
            HStack {
                Image(systemName: symbol)
                    .foregroundStyle(Color.appPrimary)
                    .frame(width: 24)
                Text(title.uppercased())
                    .font(.system(size: 12, weight: .bold, design: .serif))
                    .tracking(1.0)
                    .foregroundStyle(Color("AppTextPrimary"))
                Spacer()
                Toggle(
                    "",
                    isOn: Binding(
                        get: { isOn.wrappedValue },
                        set: { newValue in
                            isOn.wrappedValue = newValue
                            onChange(newValue)
                        }
                    )
                )
                .labelsHidden()
                .tint(Color.appPrimary)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)

            if !isLast {
                Rectangle()
                    .fill(Color.appAccent.opacity(0.25))
                    .frame(height: 1)
                    .padding(.leading, 16)
            }
        }
    }

    private func stampedStatRow(_ title: String, _ value: String, isLast: Bool = false) -> some View {
        VStack(spacing: 0) {
            HStack {
                Text(title.uppercased())
                    .font(.system(size: 11, weight: .bold, design: .serif))
                    .tracking(0.8)
                    .foregroundStyle(Color("AppTextSecondary"))
                Spacer()
                Text(value)
                    .font(.system(size: 14, weight: .bold, design: .monospaced))
                    .foregroundStyle(Color("AppTextPrimary"))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)

            if !isLast {
                Rectangle()
                    .fill(Color.appAccent.opacity(0.25))
                    .frame(height: 1)
                    .padding(.leading, 16)
            }
        }
    }

    private func stampedActionRow(
        title: String,
        symbol: String,
        destructive: Bool = false,
        isLast: Bool = false,
        action: @escaping () -> Void
    ) -> some View {
        VStack(spacing: 0) {
            Button(action: action) {
                HStack {
                    Image(systemName: symbol)
                        .foregroundStyle(destructive ? Color.appAccent : Color.appPrimary)
                        .frame(width: 24)
                    Text(title.uppercased())
                        .font(.system(size: 12, weight: .bold, design: .serif))
                        .tracking(1.0)
                        .foregroundStyle(destructive ? Color.appAccent : Color("AppTextPrimary"))
                    Spacer()
                    Text("▸")
                        .font(.system(size: 14, weight: .bold, design: .monospaced))
                        .foregroundStyle(Color("AppTextSecondary"))
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 13)
            }
            .buttonStyle(.plain)

            if !isLast {
                Rectangle()
                    .fill(Color.appAccent.opacity(0.25))
                    .frame(height: 1)
                    .padding(.leading, 16)
            }
        }
    }

    private func openURL(_ string: String) {
        guard let url = URL(string: string) else { return }
        UIApplication.shared.open(url)
    }

    private func requestReview() {
        guard let scene = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .first(where: { $0.activationState == .foregroundActive })
                ?? UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first
        else { return }
        SKStoreReviewController.requestReview(in: scene)
    }
}
