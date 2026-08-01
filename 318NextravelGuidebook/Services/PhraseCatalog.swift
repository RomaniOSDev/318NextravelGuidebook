import Foundation

enum PhraseCatalog {
    static let all: [TravelPhrase] = {
        var phrases: [TravelPhrase] = []
        phrases.append(contentsOf: spanish)
        phrases.append(contentsOf: french)
        phrases.append(contentsOf: german)
        phrases.append(contentsOf: italian)
        phrases.append(contentsOf: japanese)
        return phrases
    }()

    static func phrases(for language: PhraseLanguage) -> [TravelPhrase] {
        all.filter { $0.language == language }
    }

    private static let spanish: [TravelPhrase] = [
        TravelPhrase(id: "es-1", english: "Hello", translation: "Hola", language: .es),
        TravelPhrase(id: "es-2", english: "Thank you", translation: "Gracias", language: .es),
        TravelPhrase(id: "es-3", english: "Please", translation: "Por favor", language: .es),
        TravelPhrase(id: "es-4", english: "Where is the station?", translation: "¿Dónde está la estación?", language: .es),
        TravelPhrase(id: "es-5", english: "How much does it cost?", translation: "¿Cuánto cuesta?", language: .es),
        TravelPhrase(id: "es-6", english: "I need help", translation: "Necesito ayuda", language: .es),
        TravelPhrase(id: "es-7", english: "Good morning", translation: "Buenos días", language: .es),
        TravelPhrase(id: "es-8", english: "Excuse me", translation: "Perdón", language: .es)
    ]

    private static let french: [TravelPhrase] = [
        TravelPhrase(id: "fr-1", english: "Hello", translation: "Bonjour", language: .fr),
        TravelPhrase(id: "fr-2", english: "Thank you", translation: "Merci", language: .fr),
        TravelPhrase(id: "fr-3", english: "Please", translation: "S'il vous plaît", language: .fr),
        TravelPhrase(id: "fr-4", english: "Where is the station?", translation: "Où est la gare ?", language: .fr),
        TravelPhrase(id: "fr-5", english: "How much does it cost?", translation: "Combien ça coûte ?", language: .fr),
        TravelPhrase(id: "fr-6", english: "I need help", translation: "J'ai besoin d'aide", language: .fr),
        TravelPhrase(id: "fr-7", english: "Good morning", translation: "Bonjour", language: .fr),
        TravelPhrase(id: "fr-8", english: "Excuse me", translation: "Excusez-moi", language: .fr)
    ]

    private static let german: [TravelPhrase] = [
        TravelPhrase(id: "de-1", english: "Hello", translation: "Hallo", language: .de),
        TravelPhrase(id: "de-2", english: "Thank you", translation: "Danke", language: .de),
        TravelPhrase(id: "de-3", english: "Please", translation: "Bitte", language: .de),
        TravelPhrase(id: "de-4", english: "Where is the station?", translation: "Wo ist der Bahnhof?", language: .de),
        TravelPhrase(id: "de-5", english: "How much does it cost?", translation: "Wie viel kostet das?", language: .de),
        TravelPhrase(id: "de-6", english: "I need help", translation: "Ich brauche Hilfe", language: .de),
        TravelPhrase(id: "de-7", english: "Good morning", translation: "Guten Morgen", language: .de),
        TravelPhrase(id: "de-8", english: "Excuse me", translation: "Entschuldigung", language: .de)
    ]

    private static let italian: [TravelPhrase] = [
        TravelPhrase(id: "it-1", english: "Hello", translation: "Ciao", language: .it),
        TravelPhrase(id: "it-2", english: "Thank you", translation: "Grazie", language: .it),
        TravelPhrase(id: "it-3", english: "Please", translation: "Per favore", language: .it),
        TravelPhrase(id: "it-4", english: "Where is the station?", translation: "Dov'è la stazione?", language: .it),
        TravelPhrase(id: "it-5", english: "How much does it cost?", translation: "Quanto costa?", language: .it),
        TravelPhrase(id: "it-6", english: "I need help", translation: "Ho bisogno di aiuto", language: .it),
        TravelPhrase(id: "it-7", english: "Good morning", translation: "Buongiorno", language: .it),
        TravelPhrase(id: "it-8", english: "Excuse me", translation: "Mi scusi", language: .it)
    ]

    private static let japanese: [TravelPhrase] = [
        TravelPhrase(id: "jp-1", english: "Hello", translation: "こんにちは", language: .jp),
        TravelPhrase(id: "jp-2", english: "Thank you", translation: "ありがとう", language: .jp),
        TravelPhrase(id: "jp-3", english: "Please", translation: "お願いします", language: .jp),
        TravelPhrase(id: "jp-4", english: "Where is the station?", translation: "駅はどこですか？", language: .jp),
        TravelPhrase(id: "jp-5", english: "How much does it cost?", translation: "いくらですか？", language: .jp),
        TravelPhrase(id: "jp-6", english: "I need help", translation: "助けてください", language: .jp),
        TravelPhrase(id: "jp-7", english: "Good morning", translation: "おはようございます", language: .jp),
        TravelPhrase(id: "jp-8", english: "Excuse me", translation: "すみません", language: .jp)
    ]
}
