import Foundation
import SwiftUI

struct Toast: Identifiable {
    let id = UUID()
    let title: String
    let message: String
}

/// Holds the bundled content and the learner's progress, and owns every rule that changes progress.
final class AppStore: ObservableObject {
    let content: ContentBundle
    let grammar: GrammarBundle
    @Published private(set) var progress: UserProgress {
        didSet { save() }
    }
    @Published var toast: Toast?

    private let fileURL: URL
    private var wordIndex: [String: Word] = [:]
    private var topicIdOfWord: [String: String] = [:]

    init() {
        content = AppStore.loadContent()
        grammar = AppStore.loadGrammar()
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        fileURL = dir.appendingPathComponent("progress.json")
        if let data = try? Data(contentsOf: fileURL), let saved = try? JSONDecoder().decode(UserProgress.self, from: data) {
            progress = saved
        } else {
            progress = UserProgress()
        }
        if let seed = Demo.seed, let demo = Demo.makeProgress(seed: seed, content: content) {
            progress = demo
        }
        for topic in content.topics {
            for lesson in topic.lessons {
                for word in lesson.words {
                    wordIndex[word.id] = word
                    topicIdOfWord[word.id] = topic.id
                }
            }
        }
        checkDayRollover()
    }

    private static func loadContent() -> ContentBundle {
        guard let url = Bundle.main.url(forResource: "content", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let bundle = try? JSONDecoder().decode(ContentBundle.self, from: data) else {
            return ContentBundle(version: 0, levels: [], topics: [])
        }
        return bundle
    }

    private static func loadGrammar() -> GrammarBundle {
        guard let url = Bundle.main.url(forResource: "grammar", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let bundle = try? JSONDecoder().decode(GrammarBundle.self, from: data) else {
            return .empty
        }
        return bundle
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(progress) else { return }
        try? data.write(to: fileURL, options: .atomic)
    }

    // MARK: - Content queries

    var levels: [LevelInfo] { content.levels }

    func level(_ code: String) -> LevelInfo? { levels.first { $0.code == code } }

    func topics(level code: String) -> [Topic] { content.topics.filter { $0.level == code } }

    func words(level code: String) -> [Word] { topics(level: code).flatMap { $0.allWords } }

    func word(_ id: String) -> Word? {
        wordIndex[id] ?? progress.customWords.first { $0.id == id }
    }

    func topic(ofWord id: String) -> Topic? {
        guard let topicId = topicIdOfWord[id] else { return nil }
        return content.topics.first { $0.id == topicId }
    }

    /// Words to pick wrong answers from: the lesson, its topic, then its level.
    func distractorPool(for lesson: Lesson) -> [Word] {
        guard let first = lesson.words.first, let topic = topic(ofWord: first.id) else { return lesson.words }
        return lesson.words + topic.allWords + words(level: topic.level)
    }

    /// IPA without slashes and stress marks. Homophones such as "week" and "weak" share one key.
    static func soundKey(_ ipa: String) -> String { ipa.filter { !"/ˈˌ. ".contains($0) } }

    /// Sound key -> the different spellings that share it.
    private lazy var spellingsBySound: [String: Set<String>] = {
        var spellings: [String: Set<String>] = [:]
        for topic in content.topics {
            for word in topic.allWords {
                let key = Self.soundKey(word.ipa)
                if !key.isEmpty { spellings[key, default: []].insert(word.en.lowercased()) }
            }
        }
        return spellings
    }()

    /// Other words that sound exactly the same ("weak" for "week").
    func homophones(of word: Word) -> [String] {
        let key = Self.soundKey(word.ipa)
        guard !key.isEmpty, let all = spellingsBySound[key] else { return [] }
        return all.filter { $0 != word.en.lowercased() }.sorted()
    }

    /// True when another word sounds exactly the same, so listening alone cannot tell them apart.
    func hasHomophone(_ word: Word) -> Bool { !homophones(of: word).isEmpty }

    func speak(_ text: String, slow: Bool? = nil) {
        Speaker.shared.speak(text, slow: slow ?? progress.settings.slowSpeech)
    }

    func updateSettings(_ change: (inout AppSettings) -> Void) {
        change(&progress.settings)
    }

    // MARK: - Lessons

    func lessonProgress(_ id: String) -> LessonProgress { progress.lessons[id] ?? LessonProgress() }

    /// Trial build: every level, lesson, lesson step, level test and game is open so anyone can try
    /// the whole app. Set to false to bring back the learning order (finish each step, 80% to move on).
    static let unlockAll = true

    func isLessonUnlocked(_ topic: Topic, _ index: Int) -> Bool {
        guard isLevelUnlocked(topic.level), index < topic.lessons.count else { return false }
        if Self.unlockAll || index == 0 { return true }
        return lessonProgress(topic.lessons[index - 1].id).isCompleted
    }

    func isActivityUnlocked(_ activity: LessonActivity, in lesson: Lesson) -> Bool {
        if Self.unlockAll { return true }
        let p = lessonProgress(lesson.id)
        switch activity {
        case .cards: return true
        case .practice: return p.cardsDone
        case .dictation: return p.practiceBest >= 80
        case .speaking: return p.dictationDone
        }
    }

    func stars(_ topic: Topic) -> Int { topic.lessons.reduce(0) { $0 + lessonProgress($1.id).stars } }

    func completedLessons(_ topic: Topic) -> Int { topic.lessons.filter { lessonProgress($0.id).isCompleted }.count }

    func topicFraction(_ topic: Topic) -> Double {
        guard !topic.lessons.isEmpty else { return 0 }
        return Double(stars(topic)) / Double(topic.lessons.count * 3)
    }

    func isTopicStarted(_ topic: Topic) -> Bool { topic.lessons.contains { lessonProgress($0.id).cardsDone } }

    func isTopicCompleted(_ topic: Topic) -> Bool { completedLessons(topic) == topic.lessons.count }

    /// Lesson to continue: first unfinished lesson of a topic already started, otherwise of the first unfinished topic.
    func continueLesson() -> LessonRef? {
        let all = topics(level: progress.currentLevel)
        let started = all.filter { isTopicStarted($0) && !isTopicCompleted($0) }
        for topic in started + all where !isTopicCompleted(topic) {
            if let i = topic.lessons.firstIndex(where: { !lessonProgress($0.id).isCompleted }) {
                return LessonRef(topic: topic, index: i)
            }
        }
        return nil
    }

    func finishActivity(_ activity: LessonActivity, lesson: Lesson, score: Int = 100) {
        var p = lessonProgress(lesson.id)
        let wasCompleted = p.isCompleted
        switch activity {
        case .cards: p.cardsDone = true
        case .practice: p.practiceBest = max(p.practiceBest, score)
        case .dictation: if score >= 70 { p.dictationDone = true }
        case .speaking: p.speakingDone = true
        }
        progress.lessons[lesson.id] = p
        if activity == .cards {
            for word in lesson.words where progress.cards[word.id] == nil {
                progress.cards[word.id] = CardState(due: Date())
            }
        }
        rollToday()
        progress.todayActivities += 1
        if p.isCompleted && !wasCompleted, let ref = topic(ofWord: lesson.words.first?.id ?? ""),
           isTopicCompleted(ref) {
            addBadge("Chủ đề \(ref.title)")
        }
        registerStudy()
    }

    // MARK: - Grammar

    func grammarLessons(level code: String) -> [GrammarLesson] {
        grammar.lessons.filter { $0.level == code }.sorted { $0.order < $1.order }
    }

    func grammarLesson(_ id: String) -> GrammarLesson? { grammar.lessons.first { $0.id == id } }

    func plannedGrammar(level code: String) -> [String] {
        grammar.planned.first { $0.level == code }?.items ?? []
    }

    /// Best exercise score, or nil if the lesson was never finished.
    func grammarScore(_ lesson: GrammarLesson) -> Int? { progress.grammar[lesson.id] }

    func isGrammarCompleted(_ lesson: GrammarLesson) -> Bool { (progress.grammar[lesson.id] ?? 0) >= 80 }

    func isGrammarStarted(_ lesson: GrammarLesson) -> Bool { progress.grammar[lesson.id] != nil }

    /// Same rule as vocabulary lessons: in order, unless the trial build opens everything.
    func isGrammarUnlocked(_ lesson: GrammarLesson) -> Bool {
        let list = grammarLessons(level: lesson.level)
        guard let i = list.firstIndex(of: lesson) else { return false }
        return Self.unlockAll || i == 0 || isGrammarCompleted(list[i - 1])
    }

    func grammarCompletedCount(level code: String) -> Int {
        grammarLessons(level: code).filter { isGrammarCompleted($0) }.count
    }

    func finishGrammar(_ lesson: GrammarLesson, score: Int) {
        let wasCompleted = isGrammarCompleted(lesson)
        progress.grammar[lesson.id] = max(progress.grammar[lesson.id] ?? 0, score)
        rollToday()
        progress.todayActivities += 1
        let all = grammarLessons(level: lesson.level)
        if !wasCompleted, isGrammarCompleted(lesson), all.allSatisfy({ isGrammarCompleted($0) }) {
            addBadge("Ngữ pháp \(lesson.level)")
        }
        registerStudy()
    }

    // MARK: - Levels

    func levelIndex(_ code: String) -> Int { levels.firstIndex { $0.code == code } ?? 0 }

    func isLevelPassed(_ code: String) -> Bool { progress.passedLevels.contains(code) }

    func isLevelUnlocked(_ code: String) -> Bool {
        let i = levelIndex(code)
        if Self.unlockAll || i == 0 { return true }
        return isLevelPassed(levels[i - 1].code)
    }

    var isTrueFalseUnlocked: Bool { Self.unlockAll || progress.games.trueFalseUnlocked }

    func levelLessonCounts(_ code: String) -> (done: Int, total: Int) {
        let all = topics(level: code)
        let total = all.reduce(0) { $0 + $1.lessons.count }
        let done = all.reduce(0) { $0 + completedLessons($1) }
        return (done, total)
    }

    /// The level test opens only after every lesson of the level is learned.
    func canTakeLevelTest(_ code: String) -> Bool {
        let c = levelLessonCounts(code)
        if Self.unlockAll { return !isLevelPassed(code) && c.total > 0 }
        return isLevelUnlocked(code) && !isLevelPassed(code) && c.total > 0 && c.done == c.total
    }

    func nextLevel(after code: String) -> LevelInfo? {
        let i = levelIndex(code) + 1
        return i < levels.count ? levels[i] : nil
    }

    func setCurrentLevel(_ code: String) {
        if isLevelUnlocked(code) { progress.currentLevel = code }
    }

    func recordLevelTest(_ code: String, passed: Bool) {
        progress.levelTestAttempts[code, default: 0] += 1
        guard passed, !isLevelPassed(code) else { return }
        progress.passedLevels.append(code)
        if let next = nextLevel(after: code) { progress.currentLevel = next.code }
        addBadge("Trình độ \(code)")
    }

    // MARK: - Cards (spaced repetition)

    func cardState(_ id: String) -> CardState? { progress.cards[id] }

    var learnedWords: [Word] { progress.cards.keys.sorted().compactMap { word($0) } }

    var dueWords: [Word] {
        let now = Date()
        return progress.cards
            .filter { $0.value.due <= now }
            .sorted { $0.value.due < $1.value.due }
            .compactMap { word($0.key) }
    }

    var masteredCount: Int { progress.cards.values.filter { $0.box >= 3 }.count }

    func rate(_ id: String, _ rating: CardRating) {
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        var c = progress.cards[id] ?? CardState(due: Date())
        switch rating {
        case .again:
            c.box = 0
            c.lapses += 1
            c.due = Date()
        case .hard:
            c.box = max(1, min(c.box, 2))
            c.due = cal.date(byAdding: .day, value: 1, to: today) ?? Date()
        case .good:
            let days = CardState.goodInterval(forBox: c.box)
            c.box = min(c.box + 1, 6)
            c.due = cal.date(byAdding: .day, value: days, to: today) ?? Date()
        }
        c.reviews += 1
        progress.cards[id] = c
    }

    func goodIntervalText(_ id: String) -> String {
        "\(CardState.goodInterval(forBox: progress.cards[id]?.box ?? 0)) ngày"
    }

    /// A word answered wrongly comes back in today's review.
    func markForReview(_ id: String) {
        var c = progress.cards[id] ?? CardState(due: Date())
        c.box = 0
        c.due = Date()
        progress.cards[id] = c
    }

    func toggleFavorite(_ id: String) {
        guard var c = progress.cards[id] else { return }
        c.favorite.toggle()
        progress.cards[id] = c
    }

    func addCustomWord(en: String, vi: String) {
        let english = en.trimmingCharacters(in: .whitespacesAndNewlines)
        let meaning = vi.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !english.isEmpty, !meaning.isEmpty else { return }
        let word = Word(id: "custom-\(UUID().uuidString)", en: english, ipa: "", pos: "", vi: meaning,
                        example: "", exampleVi: "", emoji: "📝")
        progress.customWords.append(word)
        progress.cards[word.id] = CardState(due: Date())
    }

    func removeCustomWord(_ id: String) {
        progress.customWords.removeAll { $0.id == id }
        progress.cards[id] = nil
    }

    func cardsReviewed(_ count: Int) {
        guard count > 0 else { return }
        rollToday()
        progress.todayCards += count
        registerStudy()
    }

    // MARK: - Streak and learning tree

    private var today: Date { Calendar.current.startOfDay(for: Date()) }

    var wateredToday: Bool {
        guard let last = progress.lastWateredDay else { return false }
        return Calendar.current.isDateInToday(last)
    }

    var todayCardsCount: Int {
        guard let d = progress.todayDate, Calendar.current.isDateInToday(d) else { return 0 }
        return progress.todayCards
    }

    var treeStage: Int { TreeStage.stage(forDays: progress.tree.days) }

    var canHarvest: Bool { progress.tree.days >= TreeStage.harvestDay }

    func wasWatered(_ day: Date) -> Bool {
        progress.wateredDays.contains { Calendar.current.isDate($0, inSameDayAs: day) }
    }

    private func rollToday() {
        if let d = progress.todayDate, Calendar.current.isDateInToday(d) { return }
        progress.todayDate = today
        progress.todayActivities = 0
        progress.todayCards = 0
    }

    /// The tree is watered once a day after 1 finished activity or 10 reviewed cards.
    private func registerStudy() {
        rollToday()
        guard !wateredToday, progress.todayActivities >= 1 || progress.todayCards >= 10 else { return }
        water()
    }

    private func water() {
        let cal = Calendar.current
        if let last = progress.lastWateredDay, cal.isDateInYesterday(last) {
            progress.streak += 1
        } else {
            progress.streak = 1
        }
        progress.bestStreak = max(progress.bestStreak, progress.streak)
        progress.lastWateredDay = today
        progress.wateredDays.append(today)
        if progress.wateredDays.count > 90 { progress.wateredDays.removeFirst(progress.wateredDays.count - 90) }

        let before = treeStage
        progress.tree.days = min(progress.tree.days + 1, TreeStage.harvestDay)
        progress.tree.wilted = false
        let after = treeStage

        for milestone in [100, 200, 365] where progress.streak == milestone {
            addBadge("Chuỗi \(milestone) ngày")
        }
        if progress.streak >= 365 && !progress.tree.unlocked.contains(.cothu) {
            progress.tree.unlocked.append(.cothu)
        }

        if after > before {
            reachStage(after)
        } else {
            toast = Toast(title: "Đã tưới cây 💧", message: "Chuỗi \(progress.streak) ngày liên tiếp. Hẹn gặp lại ngày mai!")
        }
    }

    private func reachStage(_ stage: Int) {
        switch stage {
        case 1: addBadge("Khởi đầu")
        case 2: progress.games.trueFalseUnlocked = true
        case 3: progress.tree.cans += 1
        case 4: addBadge("Cây lớn")
        case 5: addBadge("Huy hiệu Vàng")
        default: break
        }
        let name = progress.tree.species.name
        if stage == 5 {
            toast = Toast(title: "\(name) ra quả! \(progress.tree.species.fruit)", message: "Vào Learning Tree để thu hoạch.")
        } else {
            toast = Toast(title: "Cây đã lớn! 🌱", message: "\(name) lên \(TreeStage.names[stage]). Phần thưởng: \(TreeStage.rewards[stage]).")
        }
    }

    /// Called at launch and whenever the app becomes active: uses spare cans for missed days or resets the streak.
    func checkDayRollover() {
        rollToday()
        guard progress.streak > 0, let last = progress.lastWateredDay else { return }
        let cal = Calendar.current
        let gap = cal.dateComponents([.day], from: cal.startOfDay(for: last), to: today).day ?? 0
        let missed = gap - 1
        guard missed > 0 else { return }
        if progress.tree.cans >= missed {
            progress.tree.cans -= missed
            progress.lastWateredDay = cal.date(byAdding: .day, value: -1, to: today)
            toast = Toast(title: "Bình tưới đã cứu chuỗi 🪣", message: "Bạn lỡ \(missed) ngày, đã dùng \(missed) bình tưới dự phòng.")
        } else {
            progress.streak = 0
            progress.tree.wilted = true
            toast = Toast(title: "Cây bị héo 🥀", message: "Chuỗi đã về 0, nhưng cây vẫn giữ giai đoạn. Học hôm nay để cây tươi lại nhé!")
        }
    }

    /// The species unlocked by the next harvest, if any.
    var speciesUnlockedByNextHarvest: TreeSpecies? {
        let n = progress.tree.harvested.count + 1
        guard n < TreeSpecies.harvestOrder.count else { return nil }
        let s = TreeSpecies.harvestOrder[n]
        return progress.tree.unlocked.contains(s) ? nil : s
    }

    func harvest(plant next: TreeSpecies) {
        guard canHarvest else { return }
        let species = progress.tree.species
        let unlockNow = speciesUnlockedByNextHarvest
        progress.tree.harvested.append(HarvestedTree(species: species, date: Date()))
        progress.tree.cans += 2
        addBadge(species.name)
        if let s = unlockNow { progress.tree.unlocked.append(s) }
        progress.tree.species = progress.tree.unlocked.contains(next) ? next : species
        progress.tree.days = 0
        progress.tree.wilted = false
    }

    // MARK: - Games and badges

    func best(_ game: GameKind) -> Int { progress.games.best[game.rawValue] ?? 0 }

    func recordGame(_ game: GameKind, score: Int) {
        if score > best(game) { progress.games.best[game.rawValue] = score }
        rollToday()
        progress.todayActivities += 1
        registerStudy()
    }

    var dailyChallengeDone: Bool {
        guard let d = progress.games.dailyDoneOn else { return false }
        return Calendar.current.isDateInToday(d)
    }

    func completeDailyChallenge() {
        progress.games.dailyDoneOn = Date()
    }

    private func addBadge(_ name: String) {
        if !progress.badges.contains(name) { progress.badges.append(name) }
    }
}
