import Foundation

enum PhraseLanguage: String, Codable, CaseIterable, Identifiable {
    case es
    case fr
    case de
    case it
    case jp

    var id: String { rawValue }

    var title: String {
        switch self {
        case .es: return "ES"
        case .fr: return "FR"
        case .de: return "DE"
        case .it: return "IT"
        case .jp: return "JP"
        }
    }

    var displayName: String {
        switch self {
        case .es: return "Spanish"
        case .fr: return "French"
        case .de: return "German"
        case .it: return "Italian"
        case .jp: return "Japanese"
        }
    }
}

struct TravelPhrase: Identifiable, Codable, Equatable, Hashable {
    var id: String
    var english: String
    var translation: String
    var language: PhraseLanguage

    init(id: String, english: String, translation: String, language: PhraseLanguage) {
        self.id = id
        self.english = english
        self.translation = translation
        self.language = language
    }
}
