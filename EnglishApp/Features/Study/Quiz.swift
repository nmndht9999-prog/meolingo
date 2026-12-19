import Foundation

/// One multiple-choice question about a word.
struct QuizQuestion: Identifiable {
    enum Kind { case meaning, word, fill, listen }

    let id = UUID()
    let word: Word
    let kind: Kind
    let options: [String]
    let answer: String
    /// The word behind each option, to explain a wrong choice.
    var optionWords: [String: Word] = [:]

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
        var kind = kind
        if kind == .fill && word.blankedExample == nil { kind = .meaning }
        switch kind {
        case .meaning:
            return question(word, kind, text: \.vi, pool: pool)
        case .word, .fill, .listen:
            return question(word, kind, text: \.en, pool: pool)
        }
    }

    private static func question(_ word: Word, _ kind: QuizQuestion.Kind, text: KeyPath<Word, String>, pool: [Word]) -> QuizQuestion {
        let words = choices(for: word, text: text, pool: pool)
        var optionWords: [String: Word] = [:]
        for choice in words { optionWords[choice[keyPath: text]] = choice }
        return QuizQuestion(word: word, kind: kind, options: words.map { $0[keyPath: text] },
                            answer: word[keyPath: text], optionWords: optionWords)
    }

    /// The correct answer plus up to 3 wrong ones, shuffled. A wrong option never shares a meaning
    /// with the word (or sounds the same), so exactly one option is right.
    private static func choices(for word: Word, text: KeyPath<Word, String>, pool: [Word]) -> [Word] {
        var result = [word]
        for other in pool.shuffled() where other.id != word.id {
            let option = other[keyPath: text]
            if result.contains(where: { $0[keyPath: text].caseInsensitiveCompare(option) == .orderedSame }) { continue }
            if MeaningOverlap.overlaps(word, other) { continue }
            result.append(other)
            if result.count == 4 { break }
        }
        return result.shuffled()
    }
}

/// Decides whether two words could both be a right answer to one question.
///
/// They overlap when they are the same English word, sound the same (same IPA), sit in one
/// synonym group below, or one Vietnamese meaning is contained in the other's
/// ("chào" in "xin chào", "dưới" in "ở phía dưới").
enum MeaningOverlap {
    /// English synonyms whose Vietnamese meanings are worded differently.
    static let synonymGroups: [[String]] = [
        ["big", "large"], ["small", "little"], ["fast", "quick", "quickly"], ["start", "begin", "beginning"],
        ["end", "finish"], ["autumn", "fall"], ["film", "movie"], ["holiday", "vacation", "break"],
        ["toilet", "bathroom"], ["great", "fantastic", "amazing", "wonderful", "perfect", "nice", "good", "cool"],
        ["bad", "terrible"], ["speak", "talk", "say", "tell", "conversation", "dialogue"], ["house", "home"],
        ["street", "road"], ["usually", "often"], ["right", "correct", "true"], ["under", "below"],
        ["above", "over", "up"], ["hear", "listen"], ["take", "bring", "carry"], ["trip", "journey", "travel"],
        ["tourist", "visitor"], ["note", "message", "text"], ["action", "activity"], ["mum", "mother"],
        ["dad", "father"], ["picture", "photo", "photograph", "painting"], ["hard", "difficult"],
        ["maybe", "probably"], ["also", "too"], ["job", "work"], ["class", "lesson"], ["exam", "test"],
        ["lot", "many", "much"], ["see", "look", "watch"], ["pretty", "beautiful"], ["town", "city"],
        ["baby", "child"], ["get up", "wake up"],
        ["fall down", "fall over"], ["hang out", "hang around"], ["blow away", "blow down"],
        ["send back", "take back", "bring back", "give back"], ["put away", "put back"],
        ["give out", "give away", "hand out"], ["come along", "join in"], ["go away", "go out", "set off"],
        ["look out", "watch out", "look out for"], ["rely on", "count on", "depend on"], ["head for", "make for"],
        ["lead to", "result in"], ["note down", "take down", "write down"], ["stick to", "keep to", "stick with"],
        ["close down", "shut down"], ["think over", "think through"], ["date back", "date from"],
        ["keep away", "keep back", "stand back", "keep off", "keep out"], ["go down with", "come down with"],
        ["look through", "read over", "go over", "look at"], ["care for", "look after"], ["run away", "get away"],
        ["turn back", "go back", "come back", "get back"], ["live together", "live with"], ["work on", "work at"],
        ["burst into", "burst out"], ["come across", "run into"], ["pull down", "knock down"],
        ["sort out", "see to", "deal with"], ["figure out", "find out", "work out"], ["tidy up", "clear up"],
        ["stand by", "stand up for", "back up"], ["get on with", "carry on", "go on", "keep on"],
        ["get through", "go through"], ["take around", "show around"], ["get into", "get in"],
        ["hear of", "know of"], ["let down", "get down"], ["die out", "fade away"], ["go down", "come down"],
        ["show up", "turn up", "come along"], ["hand over", "hand in", "give in"],
        ["cater for", "cater to"], ["derive from", "stem from", "come from"], ["relate to", "refer to"],
        ["stay away from", "keep away", "keep off", "keep out"], ["clean up", "clear up", "tidy up", "clear away"],
        ["clear away", "put away"], ["bump into", "run into", "come across"], ["start out", "kick off", "set off"],
        ["fit in", "settle in", "settle down", "fit in with"], ["finish off", "eat up", "use up"],
        ["dispose of", "throw away", "do away with"], ["put forward", "lay out", "bring up"],
        ["draw up", "put together", "write up"], ["close off", "keep out"], ["cover up", "hold back"],
        ["come up against", "face up to"], ["come over", "come up"], ["call off", "do away with"],
        ["brush up on", "read up on"], ["set back", "hold back"], ["kick in", "come on"],
        ["stick up for", "stand up for", "stick by", "stand by", "back up"], ["cheer on", "urge on"],
        ["lean on", "fall back on", "rely on", "count on", "depend on"], ["jump at", "leap at", "grasp at"],
        ["hold onto", "cling to", "keep back"], ["resign yourself to", "reconcile yourself to", "put up with", "face up to"],
        ["be subjected to", "come in for", "put up with"], ["live through", "come through", "go through", "get through"],
        ["press on", "keep at", "keep on", "carry on", "go on", "keep up"], ["go without", "do without"],
        ["back out", "step down"], ["back off", "stand back", "keep back", "stay out of", "stay away from"],
        ["head off", "set off", "set out", "go away"], ["slip away", "get away", "go away"], ["kick out", "drive out"],
        ["flick through", "look through", "look over", "run through", "read over", "go over"],
        ["talk through", "talk over", "run through"], ["stumble across", "come across", "run into", "bump into"],
        ["track down", "figure out", "find out"], ["think back", "look back"], ["think ahead", "look ahead"],
        ["account for", "come down to", "attribute to"], ["muddle up", "mix up"], ["count up", "add up"],
        ["spring from", "stem from", "derive from", "come from", "come out of", "descend from"],
        ["come about", "come up", "go on"], ["lead up to", "lead to", "result in"],
        ["dole out", "hand out", "give out", "send out"], ["cut back", "cut down"], ["mount up", "pile up", "build up"],
        ["seal off", "close off"], ["run up against", "come up against", "reckon with", "face up to"],
        ["hold off", "put off"], ["plunge into", "dive into", "throw yourself into", "rush into"],
        ["tear down", "pull down", "knock down"], ["chop down", "cut down"], ["tear apart", "tear up", "fall apart"],
        ["wipe out", "die out"], ["die down", "fade away", "calm down"], ["loosen up", "chill out", "calm down"],
        ["crack up", "burst out"], ["cry out", "burst out"], ["engage in", "join in"], ["clean out", "clean up", "clear up"],
        ["slip out", "burst out"], ["keep to yourself", "hold back", "keep back", "cover up"], ["reckon on", "count on"],
        ["stand in", "take over"], ["call for", "cry out for", "call on"], ["hand down", "pass on"], ["top off", "finish off"],
    ]

    private static let groupsByWord: [String: Set<Int>] = {
        var map: [String: Set<Int>] = [:]
        for (i, group) in synonymGroups.enumerated() {
            for word in group { map[word, default: []].insert(i) }
        }
        return map
    }()

    /// Classifiers and fillers that do not carry the meaning ("con chuột" means the same as "chuột").
    private static let fillers: Set<String> = ["sự", "con", "cái", "quả", "trái", "số", "dòng", "chiếc", "việc", "cuộc",
                                               "bức", "tờ", "ngôi", "căn", "buổi", "bữa", "món", "người", "ở"]

    static func overlaps(_ a: Word, _ b: Word) -> Bool {
        let enA = a.en.lowercased(), enB = b.en.lowercased()
        if enA == enB { return true }
        if let ga = groupsByWord[enA], let gb = groupsByWord[enB], !ga.isDisjoint(with: gb) { return true }
        let ipaA = soundKey(a.ipa)
        if !ipaA.isEmpty && ipaA == soundKey(b.ipa) { return true }
        let sensesB = senses(b.vi)
        return senses(a.vi).contains { x in sensesB.contains { y in x.isSubset(of: y) || y.isSubset(of: x) } }
    }

    /// Each meaning as a set of syllables: "con chuột; chuột máy tính" gives {chuột} and {chuột, máy, tính}.
    static func senses(_ vi: String) -> [Set<String>] {
        let plain = vi.lowercased()
            .replacingOccurrences(of: "\\([^)]*\\)", with: "", options: .regularExpression)
            .replacingOccurrences(of: " hoặc ", with: ";")
        return plain.components(separatedBy: CharacterSet(charactersIn: ";,/")).compactMap { part in
            let syllables = Set(part.split { !($0.isLetter || $0.isNumber || $0 == "-") }.map(String.init))
            let core = syllables.subtracting(fillers)
            let result = core.isEmpty ? syllables : core
            return result.isEmpty ? nil : result
        }
    }

    private static func soundKey(_ ipa: String) -> String {
        ipa.filter { !"/ˈˌ. ".contains($0) }
    }
}

extension QuizQuestion.Kind {
    /// Name saved with a mistake, so the same kind of question can be asked again.
    var key: String {
        switch self {
        case .meaning: return "meaning"
        case .word: return "word"
        case .fill: return "fill"
        case .listen: return "listen"
        }
    }

    init(key: String) {
        switch key {
        case "word": self = .word
        case "fill": self = .fill
        case "listen": self = .listen
        default: self = .meaning
        }
    }
}

extension QuizQuestion {
    /// The question as it was shown, for the mistake list.
    var promptText: String {
        switch kind {
        case .meaning: return word.en
        case .word: return "\(word.emoji) \(word.vi)"
        case .fill: return word.blankedExample ?? word.en
        case .listen: return "🔊 Nghe từ"
        }
    }

    func mistake(picked: String, source: Mistake.Source = .practice) -> Mistake {
        let explain = [optionWords[picked], word].compactMap { $0?.noteLine }.joined(separator: "\n")
        return Mistake(id: "\(source.rawValue)-\(word.id)", source: source, refID: word.id, quizKind: kind.key,
                question: instruction, prompt: promptText, yourAnswer: picked, rightAnswer: answer,
                explain: explain, date: Date())
    }
}
