import SwiftUI

struct PhrasesView: View {
    @ObservedObject var store: AppDataStore

    var body: some View {
        VStack(spacing: 12) {
            PassportSectionHeader(title: "Language Gate")

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(PhraseLanguage.allCases) { language in
                        Button {
                            store.selectLanguage(language)
                        } label: {
                            Text(language.title.uppercased())
                                .font(.system(size: 11, weight: .bold, design: .serif))
                                .tracking(1.2)
                                .foregroundStyle(
                                    store.selectedLanguage == language
                                        ? Color("AppTextPrimary")
                                        : Color("AppTextSecondary")
                                )
                                .padding(.horizontal, 12)
                                .padding(.vertical, 9)
                                .background {
                                    RoundedRectangle(cornerRadius: 2, style: .continuous)
                                        .fill(
                                            store.selectedLanguage == language
                                                ? Color.appPrimary
                                                : Color("AppSurface")
                                        )
                                        .shadow(
                                            color: store.selectedLanguage == language
                                                ? Color.black.opacity(0.35)
                                                : Color.clear,
                                            radius: 0,
                                            x: 2,
                                            y: 3
                                        )
                                }
                                .overlay {
                                    RoundedRectangle(cornerRadius: 2, style: .continuous)
                                        .stroke(
                                            Color.appAccent.opacity(0.5),
                                            style: StrokeStyle(lineWidth: 1.2, dash: [4, 3])
                                        )
                                }
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 16)
            }

            if let language = store.selectedLanguage {
                let phrases = PhraseCatalog.phrases(for: language)
                List {
                    Section {
                        Text(language.displayName.uppercased())
                            .font(.system(size: 11, weight: .bold, design: .serif))
                            .tracking(1.4)
                            .foregroundStyle(Color.appAccent)
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                    }
                    ForEach(phrases) { phrase in
                        HStack(alignment: .top, spacing: 12) {
                            Rectangle()
                                .fill(Color.appAccent.opacity(0.7))
                                .frame(width: 2)
                                .padding(.vertical, 2)

                            VStack(alignment: .leading, spacing: 4) {
                                Text(phrase.english)
                                    .font(.system(size: 12, weight: .medium, design: .default))
                                    .foregroundStyle(Color("AppTextSecondary"))
                                Text(phrase.translation)
                                    .font(.system(size: 16, weight: .bold, design: .serif))
                                    .foregroundStyle(Color("AppTextPrimary"))
                            }
                            Spacer()
                            Button {
                                store.toggleFavoritePhrase(phrase.id)
                            } label: {
                                Image(systemName: store.favoritePhrases.contains(phrase.id) ? "star.fill" : "star")
                                    .foregroundStyle(
                                        store.favoritePhrases.contains(phrase.id)
                                            ? Color.appAccent
                                            : Color("AppTextSecondary")
                                    )
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.vertical, 4)
                        .listRowBackground(Color("AppSurface").opacity(0.8))
                    }
                }
                .listStyle(.insetGrouped)
                .scrollContentBackground(.hidden)
                .padding(.bottom, 88)
            } else {
                Spacer()
                EmptyStateView(
                    title: "Select a Language to Begin",
                    systemImage: "globe"
                )
                Spacer()
            }
        }
    }
}
