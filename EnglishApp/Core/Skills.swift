import Foundation

/// Reading passages and writing prompts from `skills.json` (built by data/tools/build_skills.py).
struct SkillsBundle: Codable {
    let version: Int
    let reading: [ReadingPassage]
    let writing: [WritingSet]

    static let empty = SkillsBundle(version: 0, reading: [], writing: [])
}

struct ReadingPassage: Codable, Identifiable, Hashable {
    let id: String
    let level: String
    let title: String
    let titleVi: String
    let text: String
    let questions: [ReadingQuestion]
}

struct ReadingQuestion: Codable, Hashable {
    let question: String
    let options: [String]
    /// Index of the right option.
    let answer: Int
    let explain: String
    /// Why each wrong option is wrong, in the order of `options` ("" for the right one).
    var optionNotes: [String]?

    var rightOption: String { options.indices.contains(answer) ? options[answer] : "" }
}

struct WritingSet: Codable, Identifiable, Hashable {
    let id: String
    let level: String
    let title: String
    let titleVi: String
    let prompts: [WritingPrompt]
}

struct WritingPrompt: Codable, Hashable {
    /// Vietnamese sentence to write in English.
    let vi: String
    /// Accepted English sentences; the first is shown as the model answer.
    let answers: [String]
    let tip: String

    var model: String { answers.first ?? "" }

    /// Right when the sentence matches an accepted answer, ignoring case, punctuation, extra spaces
    /// and contractions ("I'm" = "I am").
    func accepts(_ text: String) -> Bool {
        let typed = Self.normalize(text)
        guard !typed.isEmpty else { return false }
        return answers.contains { Self.normalize($0) == typed }
    }

    static func normalize(_ text: String) -> String {
        var t = text.lowercased()
            .replacingOccurrences(of: "’", with: "'")
            .replacingOccurrences(of: "‘", with: "'")
        for (short, long) in contractions {
            t = t.replacingOccurrences(of: short, with: long)
        }
        let kept = t.map { ch -> Character in
            (ch.isLetter || ch.isNumber || ch == "'") ? ch : " "
        }
        return String(kept).split(separator: " ").joined(separator: " ")
    }

    /// Longest forms first, so "can't" is replaced before "n't".
    private static let contractions: [(String, String)] = [
        ("won't", "will not"), ("can't", "cannot"), ("shan't", "shall not"),
        ("i'm", "i am"), ("'re", " are"), ("'ve", " have"), ("'ll", " will"), ("'d", " would"),
        ("n't", " not"), ("it's", "it is"), ("he's", "he is"), ("she's", "she is"), ("that's", "that is"),
        ("there's", "there is"), ("what's", "what is"), ("let's", "let us"), ("should've", "should have"),
        ("could've", "could have"), ("would've", "would have"), ("can not", "cannot"),
    ]
}
