import Foundation
import SwiftUI

// MARK: - Content (bundled content.json, built by data/tools/build_content.py)

struct LevelInfo: Codable, Identifiable, Hashable {
    let code: String
    let name: String
    let oxfordWords: Int
    let color: String

    var id: String { code }
    var tint: Color { Color(hex: color) }
}

struct Word: Codable, Identifiable, Hashable {
    let id: String
    let en: String
    let ipa: String
    let pos: String
    let vi: String
    let example: String
    let exampleVi: String
    let emoji: String

    var isCustom: Bool { id.hasPrefix("custom-") }

    /// The example sentence with the word blanked out, or nil when the word is not written literally in it.
    /// Only whole words count, so "he" is not found inside "the".
    var blankedExample: String? {
        guard !example.isEmpty else { return nil }
        let pattern = "\\b" + NSRegularExpression.escapedPattern(for: en) + "\\b"
        guard let range = example.range(of: pattern, options: [.regularExpression, .caseInsensitive]) else { return nil }
        return example.replacingCharacters(in: range, with: "_____")
    }

    /// Only letters, upper-cased (used by the unscramble game).
    var letters: String { en.uppercased().filter { $0.isLetter } }
}

struct Lesson: Codable, Identifiable, Hashable {
    let id: String
    let title: String
    let titleVi: String
    let words: [Word]
}

struct Topic: Codable, Identifiable, Hashable {
    let id: String
    let level: String
    let title: String
    let titleVi: String
    let emoji: String
    let color: String
    let lessons: [Lesson]

    var tint: Color { Color(hex: color) }
    var allWords: [Word] { lessons.flatMap { $0.words } }
}

struct ContentBundle: Codable {
    let version: Int
    let levels: [LevelInfo]
    let topics: [Topic]
}

/// A lesson inside its topic (used to open the lesson sheet).
struct LessonRef: Identifiable, Hashable {
    let topic: Topic
    let index: Int

    var id: String { lesson.id }
    var lesson: Lesson { topic.lessons[index] }
}

// MARK: - Lesson activities

enum LessonActivity: String, Codable, CaseIterable, Identifiable {
    case cards, practice, dictation, speaking

    var id: String { rawValue }

    var title: String {
        switch self {
        case .cards: return "Thẻ từ"
        case .practice: return "Luyện tập"
        case .dictation: return "Nghe chép"
        case .speaking: return "Luyện nói"
        }
    }

    var subtitle: String {
        switch self {
        case .cards: return "Flashcards"
        case .practice: return "Practice"
        case .dictation: return "Dictation"
        case .speaking: return "Speaking"
        }
    }

    var icon: String {
        switch self {
        case .cards: return "rectangle.on.rectangle.angled"
        case .practice: return "square.and.pencil"
        case .dictation: return "headphones"
        case .speaking: return "mic.fill"
        }
    }

    var tint: Color {
        switch self {
        case .cards: return Theme.blue500
        case .practice: return Theme.orange500
        case .dictation: return Theme.purple500
        case .speaking: return Theme.green500
        }
    }

    var hint: String {
        switch self {
        case .cards: return "Lật thẻ rồi tự đánh giá mức nhớ. App sẽ nhắc ôn đúng lúc."
        case .practice: return "Đạt từ 80% để được ⭐⭐ và mở Nghe chép."
        case .dictation: return "Nghe rồi gõ lại từ. Đúng từ 70% để hoàn thành."
        case .speaking: return "Phát âm đạt 80% trở lên thì qua từ đó."
        }
    }
}

struct LessonProgress: Codable, Hashable {
    var cardsDone = false
    var practiceBest = 0
    var dictationDone = false
    var speakingDone = false

    /// ⭐ cards · ⭐⭐ practice ≥ 80% · ⭐⭐⭐ dictation + speaking.
    var stars: Int {
        var s = 0
        if cardsDone { s += 1 }
        if practiceBest >= 80 { s += 1 }
        if dictationDone && speakingDone { s += 1 }
        return s
    }

    /// A lesson counts as learned (and opens the next one) after cards + practice ≥ 80%.
    var isCompleted: Bool { cardsDone && practiceBest >= 80 }

    func isDone(_ activity: LessonActivity) -> Bool {
        switch activity {
        case .cards: return cardsDone
        case .practice: return practiceBest >= 80
        case .dictation: return dictationDone
        case .speaking: return speakingDone
        }
    }
}

// MARK: - Spaced repetition

enum CardRating { case again, hard, good }

struct CardState: Codable, Hashable {
    var box = 0
    var due: Date
    var reviews = 0
    var lapses = 0
    var favorite = false

    /// Days until the next review after pressing "Đã nhớ".
    static func goodInterval(forBox box: Int) -> Int {
        let table = [4, 10, 25, 60, 120, 240]
        return table[max(0, min(box, table.count - 1))]
    }
}

// MARK: - Learning tree

enum TreeSpecies: String, Codable, CaseIterable, Identifiable {
    case cam, anhdao, tao, phong, dua, cothu

    var id: String { rawValue }

    var name: String {
        switch self {
        case .cam: return "Cây cam"
        case .anhdao: return "Hoa anh đào"
        case .tao: return "Cây táo"
        case .phong: return "Cây phong"
        case .dua: return "Cây dừa"
        case .cothu: return "Cây cổ thụ"
        }
    }

    var fruit: String {
        switch self {
        case .cam: return "🍊"
        case .anhdao: return "🌸"
        case .tao: return "🍎"
        case .phong: return "🍁"
        case .dua: return "🥥"
        case .cothu: return "🌳"
        }
    }

    /// Order in which species unlock: one more after each harvest. The ancient tree needs a 365-day streak.
    static let harvestOrder: [TreeSpecies] = [.cam, .anhdao, .tao, .phong, .dua]
}

enum TreeStage {
    static let dayThresholds = [1, 7, 15, 30, 60]
    static let names = ["Hạt giống", "Hạt mầm", "Cây non", "Cây nhỏ", "Cây lớn", "Cây ra quả"]
    static let rewards = ["", "Huy hiệu Khởi đầu", "Mở trò chơi Đúng hay Sai", "+1 Bình tưới", "Huy hiệu Cây lớn", "Huy hiệu Vàng"]
    static let harvestDay = 60

    static func stage(forDays days: Int) -> Int {
        dayThresholds.filter { days >= $0 }.count
    }
}

struct HarvestedTree: Codable, Identifiable, Hashable {
    var id = UUID()
    let species: TreeSpecies
    let date: Date
}

struct TreeState: Codable {
    var species: TreeSpecies = .cam
    var days = 0
    var wilted = false
    var cans = 1
    var unlocked: [TreeSpecies] = [.cam]
    var harvested: [HarvestedTree] = []

    enum CodingKeys: String, CodingKey { case species, days, wilted, cans, unlocked, harvested }
}

extension TreeState {
    init(from decoder: Decoder) throws {
        self.init()
        let c = try decoder.container(keyedBy: CodingKeys.self)
        species = c.value(.species, default: species)
        days = c.value(.days, default: days)
        wilted = c.value(.wilted, default: wilted)
        cans = c.value(.cans, default: cans)
        unlocked = c.value(.unlocked, default: unlocked)
        harvested = c.value(.harvested, default: harvested)
    }
}

// MARK: - Games, settings, overall progress

enum GameKind: String, Codable, CaseIterable, Identifiable {
    case match, unscramble, listen, trueFalse

    var id: String { rawValue }

    var title: String {
        switch self {
        case .match: return "Ghép đôi"
        case .unscramble: return "Xếp chữ"
        case .listen: return "Nghe & chọn"
        case .trueFalse: return "Đúng hay Sai"
        }
    }

    var emoji: String {
        switch self {
        case .match: return "🧩"
        case .unscramble: return "🔤"
        case .listen: return "🎧"
        case .trueFalse: return "⚡"
        }
    }

    var subtitle: String {
        switch self {
        case .match: return "Nối từ với nghĩa"
        case .unscramble: return "Sắp chữ thành từ"
        case .listen: return "Nghe rồi chọn từ"
        case .trueFalse: return "60 giây thần tốc"
        }
    }

    var tint: Color {
        switch self {
        case .match: return Theme.purple500
        case .unscramble: return Theme.orange500
        case .listen: return Theme.blue500
        case .trueFalse: return Theme.green500
        }
    }
}

struct GameRecords: Codable {
    var best: [String: Int] = [:]
    var trueFalseUnlocked = false
    var dailyDoneOn: Date?

    enum CodingKeys: String, CodingKey { case best, trueFalseUnlocked, dailyDoneOn }
}

extension GameRecords {
    init(from decoder: Decoder) throws {
        self.init()
        let c = try decoder.container(keyedBy: CodingKeys.self)
        best = c.value(.best, default: best)
        trueFalseUnlocked = c.value(.trueFalseUnlocked, default: trueFalseUnlocked)
        dailyDoneOn = c.value(.dailyDoneOn, default: dailyDoneOn)
    }
}

struct AppSettings: Codable {
    var accent = "en-US"
    var slowSpeech = false
    var cardsEnglishFirst = true

    enum CodingKeys: String, CodingKey { case accent, slowSpeech, cardsEnglishFirst }
}

extension AppSettings {
    init(from decoder: Decoder) throws {
        self.init()
        let c = try decoder.container(keyedBy: CodingKeys.self)
        accent = c.value(.accent, default: accent)
        slowSpeech = c.value(.slowSpeech, default: slowSpeech)
        cardsEnglishFirst = c.value(.cardsEnglishFirst, default: cardsEnglishFirst)
    }
}

/// Everything the learner has done; saved as JSON in Application Support.
struct UserProgress: Codable {
    var lessons: [String: LessonProgress] = [:]
    var cards: [String: CardState] = [:]
    var customWords: [Word] = []
    var streak = 0
    var bestStreak = 0
    var lastWateredDay: Date?
    var wateredDays: [Date] = []
    var todayDate: Date?
    var todayActivities = 0
    var todayCards = 0
    var tree = TreeState()
    var currentLevel = "A1"
    var passedLevels: [String] = []
    var levelTestAttempts: [String: Int] = [:]
    var badges: [String] = []
    var games = GameRecords()
    var settings = AppSettings()
    /// Grammar lesson id -> best exercise score (0–100).
    var grammar: [String: Int] = [:]
    /// Answers given wrongly, kept until the learner gets them right.
    var mistakes: [Mistake] = []
    /// Reading passage id / writing set id -> best score (0–100).
    var reading: [String: Int] = [:]
    var writing: [String: Int] = [:]

    enum CodingKeys: String, CodingKey {
        case lessons, cards, customWords, streak, bestStreak, lastWateredDay, wateredDays, todayDate, todayActivities,
             todayCards, tree, currentLevel, passedLevels, levelTestAttempts, badges, games, settings, grammar, mistakes,
             reading, writing
    }
}

extension UserProgress {
    /// Tolerant decoding: a field missing from an older save keeps its default instead of failing.
    init(from decoder: Decoder) throws {
        self.init()
        let c = try decoder.container(keyedBy: CodingKeys.self)
        lessons = c.value(.lessons, default: lessons)
        cards = c.value(.cards, default: cards)
        customWords = c.value(.customWords, default: customWords)
        streak = c.value(.streak, default: streak)
        bestStreak = c.value(.bestStreak, default: bestStreak)
        lastWateredDay = c.value(.lastWateredDay, default: lastWateredDay)
        wateredDays = c.value(.wateredDays, default: wateredDays)
        todayDate = c.value(.todayDate, default: todayDate)
        todayActivities = c.value(.todayActivities, default: todayActivities)
        todayCards = c.value(.todayCards, default: todayCards)
        tree = c.value(.tree, default: tree)
        currentLevel = c.value(.currentLevel, default: currentLevel)
        passedLevels = c.value(.passedLevels, default: passedLevels)
        levelTestAttempts = c.value(.levelTestAttempts, default: levelTestAttempts)
        badges = c.value(.badges, default: badges)
        games = c.value(.games, default: games)
        grammar = c.value(.grammar, default: grammar)
        settings = c.value(.settings, default: settings)
        mistakes = c.value(.mistakes, default: mistakes)
        reading = c.value(.reading, default: reading)
        writing = c.value(.writing, default: writing)
    }
}

// MARK: - Mistakes

/// One wrong answer: what was asked, what the learner gave and the right answer.
struct Mistake: Codable, Identifiable, Hashable {
    enum Source: String, Codable { case practice, dictation, grammar, reading, writing, test }

    /// "practice-<word id>", "dictation-<word id>" or "grammar-<exercise id>", so one item is kept once.
    let id: String
    let source: Source
    /// Word id or grammar exercise id.
    let refID: String
    /// Practice question type: "meaning", "word", "fill" or "listen"; empty otherwise.
    let quizKind: String
    let question: String
    let prompt: String
    let yourAnswer: String
    let rightAnswer: String
    let explain: String
    var date: Date

    var sourceTitle: String {
        switch source {
        case .practice: return "Luyện tập"
        case .dictation: return "Nghe chép"
        case .grammar: return "Ngữ pháp"
        case .reading: return "Đọc hiểu"
        case .writing: return "Viết câu"
        case .test: return "Kiểm tra"
        }
    }

    /// A speaking question of the level test: the answer is a score, not a text.
    var isSpeaking: Bool { quizKind == "speak" }

    /// The English word or sentence to hear again, if any.
    var spokenText: String? {
        switch source {
        case .reading, .writing: return nil
        case .grammar, .dictation: return rightAnswer
        case .practice, .test:
            switch quizKind {
            case "meaning", "speak": return prompt
            case "word", "fill", "listen": return rightAnswer
            default: return nil
            }
        }
    }
}

extension KeyedDecodingContainer {
    func value<T: Decodable>(_ key: Key, default fallback: T) -> T {
        guard let decoded = try? decodeIfPresent(T.self, forKey: key) else { return fallback }
        return decoded
    }
}
