import SwiftUI

/// One block of the panel shown after a wrong answer: what the learner chose, the right answer, or the rule.
struct FeedbackNote: Identifiable {
    enum Tone { case wrong, right, tip }

    var id: String { title }
    let tone: Tone
    let title: String
    let text: Text
    /// English read aloud by the small speaker button, if any.
    var speak: String?

    var color: Color {
        switch tone {
        case .wrong: return Theme.red500
        case .right: return Theme.green500
        case .tip: return Theme.gold
        }
    }

    var titleColor: Color {
        switch tone {
        case .wrong: return Theme.red500
        case .right: return Theme.green700
        case .tip: return Color(hex: "A87400")
        }
    }
}

struct FeedbackNoteCard: View {
    let note: FeedbackNote

    var body: some View {
        HStack(alignment: .center, spacing: 8) {
            VStack(alignment: .leading, spacing: 2) {
                Text(note.title)
                    .font(.app(11.5, weight: .heavy))
                    .foregroundColor(note.titleColor)
                note.text
                    .font(.app(14.5))
                    .foregroundColor(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
            if let speak = note.speak {
                SpeakButton(text: speak, size: 32)
            }
        }
        .padding(.vertical, 8)
        .padding(.leading, 14)
        .padding(.trailing, 10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white)
        .overlay(Rectangle().fill(note.color).frame(width: 4), alignment: .leading)
        .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
    }
}

// MARK: - Words

extension Word {
    /// "show off 🏎️ /ʃoʊ ˈɔːf/ = khoe khoang"
    var noteText: Text {
        let sound = ipa.isEmpty ? Text("") : Text(" \(ipa)").foregroundColor(Theme.muted)
        return Text(en).fontWeight(.heavy) + Text(" \(emoji)") + sound + Text(" = \(vi)")
    }

    /// The same without emoji, for the mistake list.
    var noteLine: String { ipa.isEmpty ? "\(en) = \(vi)" : "\(en) \(ipa) = \(vi)" }

    /// The example sentence with its translation, or nil when the card has none.
    func exampleNote(title: String) -> FeedbackNote? {
        guard !example.isEmpty else { return nil }
        let vietnamese = exampleVi.isEmpty ? Text("") : Text("\n\(exampleVi)").foregroundColor(Theme.muted)
        return FeedbackNote(tone: .tip, title: title, text: highlighted(example, en) + vietnamese, speak: example)
    }
}

extension QuizQuestion {
    /// Blocks shown when `picked` is wrong. Empty when it is right.
    func notes(picked: String?) -> [FeedbackNote] {
        guard let picked = picked, picked != answer else { return [] }
        var list: [FeedbackNote] = []
        if let other = optionWords[picked] {
            if kind == .meaning {
                let sound = other.ipa.isEmpty ? Text("") : Text(" \(other.ipa)").foregroundColor(Theme.muted)
                list.append(FeedbackNote(tone: .wrong, title: "BẠN CHỌN",
                                         text: Text("“\(picked)” là nghĩa của ") + Text(other.en).fontWeight(.heavy)
                                            + Text(" \(other.emoji)") + sound))
            } else {
                list.append(FeedbackNote(tone: .wrong, title: "BẠN CHỌN", text: other.noteText,
                                         speak: kind == .listen ? other.en : nil))
            }
        }
        list.append(FeedbackNote(tone: .right, title: "ĐÁP ÁN", text: word.noteText,
                                 speak: kind == .listen ? word.en : nil))
        if let example = word.exampleNote(title: kind == .fill ? "CÂU ĐẦY ĐỦ" : "VÍ DỤ") {
            list.append(example)
        }
        return list
    }
}

// MARK: - Differences

/// Longest common subsequence of two lists: which items of each list have no partner in the other.
enum AnswerDiff {
    static func unmatched<T: Equatable>(_ a: [T], _ b: [T]) -> (a: Set<Int>, b: Set<Int>) {
        var table = Array(repeating: Array(repeating: 0, count: b.count + 1), count: a.count + 1)
        for i in a.indices.reversed() {
            for j in b.indices.reversed() {
                table[i][j] = a[i] == b[j] ? table[i + 1][j + 1] + 1 : max(table[i + 1][j], table[i][j + 1])
            }
        }
        var extra = Set(a.indices), missing = Set(b.indices)
        var i = 0, j = 0
        while i < a.count && j < b.count {
            if a[i] == b[j] {
                extra.remove(i)
                missing.remove(j)
                i += 1
                j += 1
            } else if table[i + 1][j] >= table[i][j + 1] {
                i += 1
            } else {
                j += 1
            }
        }
        return (extra, missing)
    }

    /// Items of `a` left over after pairing equal items, whatever their place.
    static func surplus(_ a: [String], over b: [String]) -> [String] {
        var rest = b
        var result: [String] = []
        for item in a {
            if let i = rest.firstIndex(of: item) { rest.remove(at: i) } else { result.append(item) }
        }
        return result
    }

    /// The pieces joined, with the marked ones in colour.
    static func marked(_ pieces: [String], _ marks: Set<Int>, color: Color, separator: String = "") -> Text {
        var text = Text("")
        for (i, piece) in pieces.enumerated() {
            if i > 0 && !separator.isEmpty { text = text + Text(separator) }
            text = text + (marks.contains(i) ? Text(piece).foregroundColor(color).underline() : Text(piece))
        }
        return text
    }
}

/// What went wrong in a typed word: the two spellings with the differing letters marked, and a short summary.
struct SpellingDiff {
    let typed: Text
    let right: Text
    /// "Thừa chữ c, thiếu chữ s", or "" when the two words have too little in common.
    let summary: String

    init(typed: String, right: String) {
        let a = typed.map { String($0) }, b = right.map { String($0) }
        let diff = AnswerDiff.unmatched(a.map { $0.lowercased() }, b.map { $0.lowercased() })
        let shared = a.count - diff.a.count
        guard shared * 2 >= max(a.count, b.count) else {
            self.typed = Text(typed)
            self.right = Text(right)
            summary = ""
            return
        }
        self.typed = AnswerDiff.marked(a, diff.a, color: Theme.red500)
        self.right = AnswerDiff.marked(b, diff.b, color: Theme.green700)
        let extra = diff.a.sorted().map { a[$0] }, missing = diff.b.sorted().map { b[$0] }
        var parts: [String] = []
        if !extra.isEmpty { parts.append("thừa " + Self.letters(extra)) }
        if !missing.isEmpty { parts.append("thiếu " + Self.letters(missing)) }
        let joined = parts.joined(separator: ", ")
        summary = joined.prefix(1).uppercased() + String(joined.dropFirst())
    }

    private static func letters(_ list: [String]) -> String {
        let seen = list.map { $0 == " " ? "dấu cách" : ($0 == "-" ? "gạch nối" : "chữ \($0)") }
        return seen.joined(separator: ", ")
    }
}

extension GrammarExercise {
    /// Why this wrong option is wrong (choice only).
    func reason(for option: String) -> String? {
        guard let notes = optionNotes, let i = options.firstIndex(of: option), notes.indices.contains(i),
              !notes[i].isEmpty else { return nil }
        return notes[i]
    }

    /// Blocks shown after a wrong answer.
    func notes(given: String) -> [FeedbackNote] {
        var list: [FeedbackNote] = []
        var right = Text(sentence)
        switch type {
        case .choice:
            right = filledSentence(self)
            if let reason = reason(for: given) {
                list.append(FeedbackNote(tone: .wrong, title: "VÌ SAO “\(given)” SAI", text: Text(reason)))
            }
        case .fill:
            right = filledSentence(self)
            let parts = prompt.components(separatedBy: "___")
            let text = parts.count == 2
                ? Text(parts[0]) + Text(given).foregroundColor(Theme.red500).underline() + Text(parts[1])
                : Text(given)
            list.append(FeedbackNote(tone: .wrong, title: "CÂU CỦA BẠN", text: text))
        case .order:
            let typed = given.split(separator: " ").map(String.init)
            let typedKeys = typed.map { Self.loose($0) }
            // Compare with the accepted order that is closest to the learner's sentence.
            var answer = sentence.split(separator: " ").map(String.init)
            var diff = AnswerDiff.unmatched(typedKeys, answer.map { Self.loose($0) })
            for other in answers.dropFirst() {
                let words = other.split(separator: " ").map(String.init)
                let d = AnswerDiff.unmatched(typedKeys, words.map { Self.loose($0) })
                if d.a.count + d.b.count < diff.a.count + diff.b.count {
                    answer = words
                    diff = d
                }
            }
            let answerKeys = answer.map { Self.loose($0) }
            let extra = AnswerDiff.surplus(typedKeys, over: answerKeys)
            let missing = AnswerDiff.surplus(answerKeys, over: typedKeys)
            var parts: [String] = []
            if !extra.isEmpty { parts.append("Thừa từ: \(extra.joined(separator: ", ")).") }
            if !missing.isEmpty { parts.append("Thiếu từ: \(missing.joined(separator: ", ")).") }
            if parts.isEmpty { parts.append("Phần tô đỏ đang sai vị trí.") }
            let text = AnswerDiff.marked(typed, diff.a, color: Theme.red500, separator: " ")
                + Text("\n" + parts.joined(separator: " ")).foregroundColor(Theme.muted)
            list.append(FeedbackNote(tone: .wrong, title: "CÂU CỦA BẠN", text: text))
            right = AnswerDiff.marked(answer, diff.b, color: Theme.green700, separator: " ")
        }
        list.append(FeedbackNote(tone: .right, title: "ĐÁP ÁN", text: right, speak: sentence))
        list.append(FeedbackNote(tone: .tip, title: "QUY TẮC", text: Text(explain)))
        return list
    }

    /// The explanation saved in the mistake book.
    func mistakeExplain(given: String) -> String {
        guard let reason = reason(for: given) else { return explain }
        return "\(reason)\nQuy tắc: \(explain)"
    }
}

extension ReadingQuestion {
    /// Why this wrong option is wrong.
    func reason(for option: Int?) -> String? {
        guard let i = option, i != answer, let notes = optionNotes, notes.indices.contains(i), !notes[i].isEmpty else { return nil }
        return notes[i]
    }
}
