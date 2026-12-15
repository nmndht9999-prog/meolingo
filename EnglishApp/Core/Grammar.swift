import Foundation

/// Grammar content from `grammar.json` (built by data/tools/build_grammar.py).
struct GrammarBundle: Codable {
    let version: Int
    let lessons: [GrammarLesson]
    let tenses: [TenseInfo]
    let planned: [PlannedGrammar]

    static let empty = GrammarBundle(version: 0, lessons: [], tenses: [], planned: [])
}

struct GrammarLesson: Codable, Identifiable, Hashable {
    let id: String
    let level: String
    let order: Int
    let title: String
    let subtitle: String
    let intro: String
    let sections: [GrammarSection]
    let mistakes: [GrammarMistake]
    let exercises: [GrammarExercise]
}

struct GrammarSection: Codable, Hashable {
    let heading: String
    let text: String
    let formula: [String]
    let examples: [GrammarExample]
}

struct GrammarExample: Codable, Hashable {
    let en: String
    let vi: String
    let highlight: String
}

struct GrammarMistake: Codable, Hashable {
    let wrong: String
    let right: String
    let note: String
}

enum GrammarExerciseKind: String, Codable {
    case choice, fill, order
}

struct GrammarExercise: Codable, Identifiable, Hashable {
    let id: String
    let type: GrammarExerciseKind
    /// Sentence with `___` for choice and fill; empty for order.
    let prompt: String
    /// Word(s) in brackets for fill, e.g. "not / be".
    let cue: String
    let vi: String
    let options: [String]
    /// Accepted answers. Choice and order have one; fill may accept contractions too.
    let answers: [String]
    /// Order: the words of the answer followed by extra wrong tiles.
    let tiles: [String]
    let explain: String
    /// The complete correct sentence, read aloud after answering.
    let sentence: String

    var instruction: String {
        switch type {
        case .choice: return "Chọn từ đúng"
        case .fill: return "Điền vào chỗ trống"
        case .order: return "Xếp thành câu đúng"
        }
    }

    var kicker: String {
        switch type {
        case .choice: return "CHỌN ĐÁP ÁN"
        case .fill: return "ĐIỀN TỪ"
        case .order: return "XẾP CÂU"
        }
    }

    /// Whether a typed answer (fill) or a built sentence (order) is right.
    func accepts(_ text: String) -> Bool {
        switch type {
        case .choice:
            return text == answers.first
        case .fill:
            let typed = Self.normalize(text)
            return answers.contains { Self.normalize($0) == typed }
        case .order:
            return text == answers.first
        }
    }

    /// Lowercase, straight apostrophes, single spaces, no trailing punctuation.
    static func normalize(_ text: String) -> String {
        var t = text.lowercased()
            .replacingOccurrences(of: "’", with: "'")
            .replacingOccurrences(of: "‘", with: "'")
        t = t.components(separatedBy: .whitespacesAndNewlines).filter { !$0.isEmpty }.joined(separator: " ")
        while let last = t.last, ".,!?".contains(last) { t.removeLast() }
        return t
    }
}

struct TenseInfo: Codable, Identifiable, Hashable {
    let id: String
    /// "Hiện tại", "Quá khứ" or "Tương lai".
    let time: String
    let name: String
    let en: String
    let level: String
    /// Grammar lesson that teaches it, or "" when it comes at a later level.
    let lessonId: String
    let formula: String
    let use: String
    let example: String
    let exampleVi: String
}

struct PlannedGrammar: Codable, Hashable {
    let level: String
    let items: [String]
}
