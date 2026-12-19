import SwiftUI
import XCTest
@testable import EnglishApp

/// Checks the rules that grade answers, and the bundled content that every learner sees.
final class LogicTests: XCTestCase {

    private func word(_ en: String, _ vi: String, ipa: String = "") -> Word {
        Word(id: en.lowercased(), en: en, ipa: ipa, pos: "n.", vi: vi, example: "I like the \(en).", exampleVi: "", emoji: "🙂")
    }

    // MARK: - Writing

    func testWritingIgnoresCasePunctuationAndContractions() {
        let prompt = WritingPrompt(vi: "Tôi là học sinh.", answers: ["I am a student."], tip: "")
        XCTAssertTrue(prompt.accepts("I am a student."))
        XCTAssertTrue(prompt.accepts("i'm a student"))
        XCTAssertTrue(prompt.accepts("  I am   a student!  "))
        XCTAssertTrue(prompt.accepts("I’m a student."))
        XCTAssertFalse(prompt.accepts("I am student."))
        XCTAssertFalse(prompt.accepts("   "))
    }

    func testWritingNegativeContractions() {
        let prompt = WritingPrompt(vi: "", answers: ["You should not have told him."], tip: "")
        XCTAssertTrue(prompt.accepts("You shouldn't have told him"))
        let cannot = WritingPrompt(vi: "", answers: ["I cannot swim."], tip: "")
        XCTAssertTrue(cannot.accepts("I can't swim."))
        XCTAssertTrue(cannot.accepts("I can not swim."))
    }

    // MARK: - Grammar

    private func exercise(_ type: GrammarExerciseKind, answers: [String]) -> GrammarExercise {
        GrammarExercise(id: "t", type: type, prompt: "", cue: "", vi: "", options: answers, answers: answers,
                        tiles: [], explain: "", sentence: answers.first ?? "")
    }

    func testGrammarFillAcceptsContractionVariants() {
        let ex = exercise(.fill, answers: ["is not", "isn't"])
        XCTAssertTrue(ex.accepts("isn't"))
        XCTAssertTrue(ex.accepts(" Is  not "))
        XCTAssertFalse(ex.accepts("not is"))
    }

    func testGrammarOrderAcceptsListedAlternatives() {
        let ex = exercise(.order, answers: ["I went to the market yesterday.", "Yesterday I went to the market."])
        XCTAssertTrue(ex.accepts("yesterday I went to the market"))
        XCTAssertTrue(ex.accepts("I went to the market yesterday."))
        XCTAssertFalse(ex.accepts("market the to went I yesterday"))
    }

    // MARK: - Quiz options

    func testQuizHasExactlyOneRightOption() {
        let words = [word("big", "to"), word("large", "rộng lớn"), word("cat", "con mèo"), word("dog", "con chó"),
                     word("bird", "con chim"), word("fish", "con cá")]
        for _ in 0..<50 {
            let q = QuizBuilder.question(for: words[0], kind: .word, pool: words)
            XCTAssertEqual(q.options.filter { $0 == q.answer }.count, 1)
            // "large" is a synonym of "big", so it must never be offered as a wrong option.
            XCTAssertFalse(q.options.contains("large"))
        }
    }

    func testOverlapCatchesContainedMeanings() {
        XCTAssertTrue(MeaningOverlap.overlaps(word("hello", "xin chào"), word("hi", "chào")))
        XCTAssertFalse(MeaningOverlap.overlaps(word("cat", "con mèo"), word("dog", "con chó")))
        XCTAssertTrue(MeaningOverlap.overlaps(word("week", "tuần", ipa: "/wiːk/"), word("weak", "yếu", ipa: "/wiːk/")))
    }

    // MARK: - Bundled content

    func testContentLoadsWithEveryLevel() {
        let store = AppStore()
        XCTAssertEqual(store.levels.map(\.code), ["A1", "A2", "B1", "B2", "C1", "C2"])
        for level in store.levels {
            XCTAssertFalse(store.topics(level: level.code).isEmpty, "no topics for \(level.code)")
            XCTAssertFalse(store.grammarLessons(level: level.code).isEmpty, "no grammar for \(level.code)")
            XCTAssertFalse(store.readingPassages(level: level.code).isEmpty, "no reading for \(level.code)")
            XCTAssertFalse(store.writingSets(level: level.code).isEmpty, "no writing for \(level.code)")
        }
    }

    func testEveryPracticeQuestionHasOneRightOption() {
        let store = AppStore()
        for topic in store.content.topics {
            for lesson in topic.lessons {
                let pool = store.distractorPool(for: lesson)
                let questions = QuizBuilder.make(words: lesson.words, pool: pool, kinds: [.meaning, .word, .fill, .listen])
                for q in questions {
                    XCTAssertEqual(q.options.filter { $0 == q.answer }.count, 1, "\(lesson.id): \(q.word.en)")
                    for option in q.options where option != q.answer {
                        if let other = pool.first(where: { $0.en == option || $0.vi == option }) {
                            XCTAssertFalse(MeaningOverlap.overlaps(q.word, other), "\(q.word.en) / \(other.en)")
                        }
                    }
                }
            }
        }
    }

    func testGrammarAnswersAreAccepted() {
        let store = AppStore()
        for lesson in store.grammar.lessons {
            for ex in lesson.exercises {
                for answer in ex.answers {
                    XCTAssertTrue(ex.accepts(answer), "\(ex.id): \(answer)")
                }
                if ex.type == .choice {
                    XCTAssertTrue(ex.options.contains(ex.answers.first ?? ""), "\(ex.id): answer not among options")
                }
            }
        }
    }

    func testWritingModelsAndReadingAnswersAreValid() {
        let store = AppStore()
        for writingSet in store.skills.writing {
            for prompt in writingSet.prompts {
                XCTAssertTrue(prompt.accepts(prompt.model), "\(writingSet.id): \(prompt.model)")
            }
        }
        for passage in store.skills.reading {
            for q in passage.questions {
                XCTAssertTrue(q.options.indices.contains(q.answer), "\(passage.id): \(q.question)")
            }
        }
    }

    // MARK: - Explanations of wrong answers

    func testEveryWrongOptionHasAReason() {
        let store = AppStore()
        for ex in store.grammar.lessons.flatMap(\.exercises) where ex.type == .choice {
            for option in ex.options where option != ex.answers.first {
                XCTAssertNotNil(ex.reason(for: option), "\(ex.id): \(option)")
            }
            XCTAssertNil(ex.reason(for: ex.answers[0]))
        }
        for q in store.skills.reading.flatMap(\.questions) {
            for i in q.options.indices { XCTAssertEqual(q.reason(for: i) == nil, i == q.answer, q.question) }
        }
    }

    func testQuizExplainsThePickedWord() {
        let words = [word("cat", "con mèo"), word("dog", "con chó"), word("bird", "con chim"), word("fish", "con cá")]
        let q = QuizBuilder.question(for: words[0], kind: .meaning, pool: words)
        XCTAssertEqual(q.mistake(picked: "con chó").explain, "dog = con chó\ncat = con mèo")
        XCTAssertEqual(q.notes(picked: "con chó").map(\.title), ["BẠN CHỌN", "ĐÁP ÁN", "VÍ DỤ"])
        XCTAssertTrue(q.notes(picked: q.answer).isEmpty)
    }

    func testSpellingSummary() {
        XCTAssertEqual(SpellingDiff(typed: "neccesary", right: "necessary").summary, "Thừa chữ c, thiếu chữ s")
        XCTAssertEqual(SpellingDiff(typed: "dog", right: "necessary").summary, "")
    }

    func testOrderNotesNameExtraAndMissingWords() {
        XCTAssertEqual(AnswerDiff.surplus(["i", "am", "not"], over: ["i", "not"]), ["am"])
        let moved = AnswerDiff.unmatched(["a", "x", "b", "c"], ["a", "b", "c", "x"])
        XCTAssertEqual(moved.a, [1])
        XCTAssertEqual(moved.b, [3])
    }

    /// Draws the explanation on a normal and a small iPhone. The pictures go to /tmp/meolingo-shots on the Mac.
    @MainActor
    func testExplanationScreens() throws {
        let store = AppStore()
        let folder = URL(fileURLWithPath: "/tmp/meolingo-shots")
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let lesson = try XCTUnwrap(store.topics(level: "B2").first { $0.id == "b2-phrasal-feelings" }?.lessons.first)
        let pool = store.distractorPool(for: lesson)
        var screens: [(String, AnyView)] = []
        let kinds: [(String, QuizQuestion.Kind)] = [("meaning", .meaning), ("fill", .fill), ("listen", .listen)]
        for (name, kind) in kinds {
            let q = QuizBuilder.question(for: lesson.words[1], kind: kind, pool: pool)
            let picked = q.options.first { $0 != q.answer }
            screens.append((name, AnyView(VStack(spacing: 18) {
                SessionTopBar(progress: 0.4, label: "4/8") {}
                QuizBoard(question: q, picked: .constant(picked), checked: true)
                FeedbackPanel(correct: false, notes: q.notes(picked: picked)) {}
            })))
        }
        let exercises = store.grammar.lessons.flatMap(\.exercises)
        let choice = try XCTUnwrap(exercises.first { $0.id == "b1-g05-01" })
        let order = try XCTUnwrap(exercises.first { $0.type == .order })
        let mixed = order.sentence.split(separator: " ").map(String.init)
        let mixedText = ([mixed[0], mixed[mixed.count - 1]] + mixed[1..<(mixed.count - 1)]).joined(separator: " ")
        let grammarCases: [(String, GrammarExercise, String)] = [("grammar-choice", choice, "would have"), ("grammar-order", order, mixedText)]
        for (name, ex, given) in grammarCases {
            screens.append((name, AnyView(VStack {
                Spacer()
                FeedbackPanel(correct: false, notes: ex.notes(given: given)) {}
            })))
        }
        for (name, view) in screens {
            for size in [CGSize(width: 393, height: 852), CGSize(width: 375, height: 667)] {
                let host = UIHostingController(rootView: ZStack { Theme.bg.ignoresSafeArea(); view }.environmentObject(store))
                let window = UIWindow(frame: CGRect(origin: .zero, size: size))
                window.windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene
                window.frame = CGRect(origin: .zero, size: size)
                window.rootViewController = host
                window.makeKeyAndVisible()
                host.view.layoutIfNeeded()
                RunLoop.main.run(until: Date().addingTimeInterval(0.4))
                let image = UIGraphicsImageRenderer(size: size).image { _ in
                    _ = host.view.drawHierarchy(in: CGRect(origin: .zero, size: size), afterScreenUpdates: true)
                }
                try image.pngData()?.write(to: folder.appendingPathComponent("\(name)-\(Int(size.height)).png"))
                window.isHidden = true
            }
        }
    }

    // MARK: - Mistake book

    func testMistakeBookKeepsOneEntryPerItem() {
        let store = AppStore()
        store.clearMistakes()
        let m = Mistake(id: "practice-cat", source: .practice, refID: "cat", quizKind: "meaning", question: "",
                        prompt: "cat", yourAnswer: "chó", rightAnswer: "mèo", explain: "", date: Date())
        store.recordMistake(m)
        store.recordMistake(m)
        XCTAssertEqual(store.mistakes.filter { $0.id == m.id }.count, 1)
        store.resolveMistake(m.id)
        XCTAssertTrue(store.mistakes.filter { $0.id == m.id }.isEmpty)
    }
}
