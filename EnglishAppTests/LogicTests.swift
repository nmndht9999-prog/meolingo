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
