import Foundation

/// Demo mode for recording the intro video on the iOS Simulator.
///
/// Turned on only by the launch arguments `-demo -demoSeed <journey|harvest|leveltest>`, which the
/// UI tests pass; a normal launch from the home screen never has them. It starts the app from a
/// prepared learner's progress, and replaces the microphone (the cloud simulator has none) with a
/// spoken transcript that goes through the real pronunciation scoring.
enum Demo {
    static let arguments = ProcessInfo.processInfo.arguments
    static let isOn = arguments.contains("-demo")

    static var seed: String? {
        guard isOn, let i = arguments.firstIndex(of: "-demoSeed"), i + 1 < arguments.count else { return nil }
        return arguments[i + 1]
    }

    // MARK: - Simulated speech

    private static var speechCalls = 0

    /// What the "learner" says: in the journey the first try is slightly off, then every word is said right.
    static func spokenText(for target: String) -> String {
        defer { speechCalls += 1 }
        if speechCalls == 0 && seed == "journey" && target.count > 3 {
            return String(target.dropLast())
        }
        return target
    }

    // MARK: - Prepared progress

    static func makeProgress(seed: String, content: ContentBundle) -> UserProgress? {
        let topics = content.topics.filter { $0.level == "A1" }
        guard !topics.isEmpty else { return nil }
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        func day(_ offset: Int) -> Date { cal.date(byAdding: .day, value: offset, to: today) ?? today }

        var p = UserProgress()
        let full = LessonProgress(cardsDone: true, practiceBest: 100, dictationDone: true, speakingDone: true)

        func complete(_ lesson: Lesson, _ lp: LessonProgress = full) {
            p.lessons[lesson.id] = lp
        }

        switch seed {
        case "leveltest":
            topics.forEach { $0.lessons.forEach { complete($0) } }
        default:
            // Several topics done, Daily Routines in progress at lesson 4.
            let doneTopics = ["hello", "numbers", "colours"]
            for topic in topics where doneTopics.contains(topic.id) {
                topic.lessons.forEach { complete($0) }
            }
            if let routines = topics.first(where: { $0.id == "daily-routines" }) {
                for (i, lesson) in routines.lessons.prefix(3).enumerated() {
                    complete(lesson, LessonProgress(cardsDone: true, practiceBest: i == 2 ? 88 : 100,
                                                    dictationDone: i < 2, speakingDone: i == 0))
                }
            }
        }

        // A card for every word of a finished lesson: most scheduled later, some due today.
        var n = 0
        for topic in topics {
            for lesson in topic.lessons where p.lessons[lesson.id]?.cardsDone == true {
                for word in lesson.words where p.cards[word.id] == nil {
                    let box = [1, 2, 3, 4, 2, 5, 3, 1, 4][n % 9]
                    let due = (seed == "journey" && n % 5 == 0) ? day(0) : day(1 + n % 20)
                    p.cards[word.id] = CardState(box: box, due: due, reviews: 2 + n % 6, lapses: n % 7 == 0 ? 1 : 0,
                                                 favorite: n % 11 == 0)
                    n += 1
                }
            }
        }

        p.lastWateredDay = day(-1)
        p.games.trueFalseUnlocked = true
        p.games.best = ["match": 64, "unscramble": 50, "listen": 70]
        p.badges = ["Khởi đầu", "Chủ đề Hello!", "Chủ đề Numbers", "Chủ đề Colours"]

        switch seed {
        case "harvest":
            p.streak = 60
            p.bestStreak = 60
            p.tree.species = .tao
            p.tree.days = TreeStage.harvestDay
            p.tree.cans = 3
            p.tree.unlocked = [.cam, .anhdao, .tao]
            p.tree.harvested = [HarvestedTree(species: .cam, date: day(-130)), HarvestedTree(species: .anhdao, date: day(-65))]
            p.badges += ["Cây lớn", "Huy hiệu Vàng", "Cây cam", "Hoa anh đào", "Chuỗi 100 ngày"]
        case "leveltest":
            p.streak = 45
            p.bestStreak = 45
            p.tree.days = 45
            p.tree.cans = 2
            p.badges += ["Cây lớn"]
        default:
            // Day 15 is the next stage, so finishing today's first activity grows the tree.
            p.streak = 12
            p.bestStreak = 21
            p.tree.days = 14
            p.tree.cans = 1
        }
        let watered = min(p.streak, 60)
        p.wateredDays = (1...max(watered, 1)).reversed().map { day(-$0) }
        return p
    }
}
