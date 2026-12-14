import Foundation

/// One multiple-choice question about a word.
struct QuizQuestion: Identifiable {
    enum Kind { case meaning, word, fill, listen }

    let id = UUID()
    let word: Word
    let kind: Kind
    let options: [String]
    let answer: String

    var instruction: String {
        switch kind {
        case .meaning: return "Nghĩa của từ này là gì?"
        case .word: return "Chọn từ tiếng Anh đúng"
        case .fill: return "Điền từ còn thiếu"
        case .listen: return "Bạn nghe được từ nào?"
        }
    }
}

enum QuizBuilder {
    /// One question per word, cycling through `kinds`.
    static func make(words: [Word], pool: [Word], kinds: [QuizQuestion.Kind]) -> [QuizQuestion] {
        guard !kinds.isEmpty else { return [] }
        return words.enumerated().map { i, word in
            question(for: word, kind: kinds[i % kinds.count], pool: pool)
        }
    }

    static func question(for word: Word, kind: QuizQuestion.Kind, pool: [Word]) -> QuizQuestion {
        let others = pool.filter { $0.id != word.id }.shuffled()
        var kind = kind
        if kind == .fill && word.blankedExample == nil { kind = .meaning }
        switch kind {
        case .meaning:
            return QuizQuestion(word: word, kind: kind,
                                options: options(correct: word.vi, others: others.map { $0.vi }), answer: word.vi)
        case .word, .fill, .listen:
            return QuizQuestion(word: word, kind: kind,
                                options: options(correct: word.en, others: others.map { $0.en }), answer: word.en)
        }
    }

    /// The correct answer plus up to 3 different wrong ones, shuffled.
    static func options(correct: String, others: [String]) -> [String] {
        var result = [correct]
        for other in others where !result.contains(where: { $0.caseInsensitiveCompare(other) == .orderedSame }) {
            result.append(other)
            if result.count == 4 { break }
        }
        return result.shuffled()
    }
}
