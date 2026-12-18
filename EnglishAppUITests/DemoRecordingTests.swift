import XCTest

/// Walks through MeoLingo like a learner while the simulator screen is recorded for the intro video.
///
/// Every tap is logged as `DEMO|TAP|<unix time>|<x>|<y>|<name>` (x and y as fractions of the screen) and
/// every scene as `DEMO|MARK|<unix time>|<name>`, so the video can be cut and the taps drawn on it.
final class DemoRecordingTests: XCTestCase {
    private var app: XCUIApplication!

    override func setUp() {
        continueAfterFailure = true
    }

    // MARK: - Scenes

    func test1Journey() {
        launch("journey")
        mark("home")
        pause(3)
        swipe(up: true)
        pause(2.5)
        swipe(up: false)
        pause(1.5)

        tap(button("continue-lesson"), "continue")
        mark("lesson-sheet")
        pause(2.5)

        // 1. Thẻ từ
        tap(button("activity-cards"), "activity-cards")
        pause(0.8)
        tap(button("activity-start"), "start-cards")
        mark("cards")
        studyCards(limit: 12)
        finishSession()
        handleToast()

        // 2. Luyện tập
        tap(button("activity-practice"), "activity-practice")
        pause(1.2)
        tap(button("activity-start"), "start-practice")
        mark("practice")
        answerPractice(limit: 10)
        finishSession()
        handleToast()

        // 3. Nghe chép
        tap(button("activity-dictation"), "activity-dictation")
        pause(1.2)
        tap(button("activity-start"), "start-dictation")
        mark("dictation")
        dictation(limit: 10)
        finishSession()
        handleToast()

        // 4. Luyện nói
        tap(button("activity-speaking"), "activity-speaking")
        pause(1.2)
        tap(button("activity-start"), "start-speaking")
        mark("speaking")
        speaking(limit: 10)
        finishSession()
        handleToast()
        mark("lesson-done")
        pause(2)
        closeSheet()
        handleToast(wait: 2.5)
        pause(1.5)

        // Review tab: due cards, mistake book, card library, games
        tap(app.tabBars.buttons["Ôn tập"], "tab-review")
        mark("review-tab")
        pause(2.5)
        tap(button("review-start"), "review-start")
        mark("review")
        studyCards(limit: 3)
        tap(button("session-close"), "close")
        pause(1.5)
        tap(button("review-mistakes"), "review-mistakes")
        mark("mistakes")
        pause(3)
        goBack()
        pause(1.2)
        swipe(up: true)
        pause(1)
        tap(button("game-match"), "game-match")
        mark("match")
        playMatch(rounds: 1)
        pause(1)
        tap(button("game-close"), "close")
        pause(1.2)
        tap(button("game-unscramble"), "game-unscramble")
        mark("unscramble")
        playUnscramble(words: 3)
        tap(button("game-close"), "close")
        pause(1.2)
        tap(button("game-listen"), "game-listen")
        mark("listen")
        playListen(questions: 3)
        tap(button("game-close"), "close")
        pause(1.2)
        swipe(up: false)
        tap(button("review-library"), "review-library")
        mark("cards-tab")
        pause(2.5)
        tap(button("add-card"), "add-card")
        mark("add-card")
        pause(1)
        let english = app.textFields["Ví dụ: sunset"].firstMatch
        tap(english, "field-en")
        english.typeText("sunset")
        pause(0.6)
        let meaning = app.textFields["Ví dụ: hoàng hôn"].firstMatch
        tap(meaning, "field-vi")
        meaning.typeText("hoàng hôn")
        pause(1)
        let save = app.buttons["Lưu"].firstMatch
        if save.exists && save.isEnabled {
            tap(save, "save")
        } else {
            tap(app.buttons["Huỷ"].firstMatch, "cancel")
        }
        pause(1.2)
        tap(app.buttons["Thẻ của tôi"].firstMatch, "my-cards")
        mark("my-cards")
        pause(2.5)
        goBack()
        pause(1.2)

        // Courses tab: CEFR courses, one course and its topics
        tap(app.tabBars.buttons["Khóa học"], "tab-courses")
        mark("path")
        pause(2.5)
        tap(button("course-A1"), "course-A1")
        mark("levels")
        pause(2.5)
        tap(button("topic-daily-routines"), "topic")
        mark("topic-map")
        pause(2.5)
        swipe(up: true)
        pause(2)
        goBack()
        pause(1.2)

        // Profile tab: streak, results, badges
        tap(app.tabBars.buttons["Cá nhân"], "tab-profile")
        mark("streak")
        pause(3)
        swipe(up: true)
        pause(2)
        mark("end-journey")
    }

    func test3LevelTest() {
        launch("leveltest")
        mark("test-home")
        pause(3)
        tap(button("home-level-test"), "home-level-test")
        mark("test-intro")
        pause(3)
        tap(button("test-start"), "test-start")
        mark("test")
        for _ in 0..<30 {
            let answer = button("answer")
            let mic = button("test-mic")
            var waited = 0.0
            while !answer.exists && !mic.exists && waited < 4 {
                pause(0.2)
                waited += 0.2
            }
            if answer.exists {
                pause(0.9)
                tap(answer, "answer")
                pause(0.5)
                tap(button("test-next"), "next")
            } else if mic.exists {
                pause(0.6)
                tap(mic, "mic")
                pause(2.4)
                tap(button("test-next"), "next")
            } else {
                break
            }
            pause(0.5)
        }
        mark("test-result")
        pause(4)
        swipe(up: true)
        pause(2)
        mark("end-test")
    }

    // MARK: - Activities

    private func studyCards(limit: Int) {
        for _ in 0..<limit {
            let flip = app.buttons["Lật thẻ"].firstMatch
            guard flip.waitForExistence(timeout: 3) else { return }
            pause(1.1)
            tap(flip, "flip")
            pause(1.7)
            tap(button("rate-good"), "rate-good")
            pause(0.5)
        }
    }

    private func answerPractice(limit: Int) {
        for i in 0..<limit {
            let answer = button("answer")
            guard answer.waitForExistence(timeout: 3) else { return }
            pause(1.2)
            // One wrong answer on purpose, so the result screen shows the mistake list.
            let wrongOption = button("option")
            if i == 1 && wrongOption.exists {
                tap(wrongOption, "wrong-option")
            } else {
                tap(answer, "answer")
            }
            pause(0.5)
            tap(app.buttons["Kiểm tra"].firstMatch, "check")
            pause(1.4)
            tap(app.buttons["Tiếp tục"].firstMatch, "next")
            pause(0.4)
        }
    }

    private func dictation(limit: Int) {
        for _ in 0..<limit {
            let field = app.textFields.matching(NSPredicate(format: "identifier BEGINSWITH 'dictation|'")).firstMatch
            guard field.waitForExistence(timeout: 3) else { return }
            let word = String(field.identifier.dropFirst("dictation|".count))
            pause(1.6)
            tap(field, "field")
            field.typeText(word)
            pause(0.6)
            let check = app.buttons["Kiểm tra"].firstMatch
            if check.isHittable {
                tap(check, "check")
            } else {
                field.typeText("\n")
            }
            pause(1.4)
            tap(app.buttons["Tiếp tục"].firstMatch, "next")
            pause(0.4)
        }
    }

    private func speaking(limit: Int) {
        for _ in 0..<limit {
            let mic = button("speak-mic")
            guard mic.waitForExistence(timeout: 3.5) else { return }
            pause(0.8)
            tap(button("speak-listen"), "speak-listen")
            pause(1.4)
            tap(mic, "mic")
            pause(2.4)
            if app.staticTexts["Gần đúng rồi, thử lại nhé"].exists {
                pause(2)
                tap(mic, "mic")
                pause(2.4)
            }
            pause(2.4)
        }
    }

    private func playMatch(rounds: Int) {
        for _ in 0..<rounds {
            let lefts = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH 'L|'"))
            guard lefts.firstMatch.waitForExistence(timeout: 3) else { return }
            pause(1.2)
            let ids = (0..<lefts.count).map { lefts.element(boundBy: $0).identifier }
            for id in ids {
                tap(app.buttons[id].firstMatch, "match-left")
                pause(0.35)
                tap(app.buttons["R|" + id.dropFirst(2)].firstMatch, "match-right")
                pause(0.45)
            }
            pause(1.2)
        }
    }

    private func playUnscramble(words: Int) {
        for _ in 0..<words {
            guard button("letter-0").waitForExistence(timeout: 3) else { return }
            let count = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH 'letter-'")).count
            pause(1.4)
            for i in 0..<count {
                tap(button("letter-\(i)"), "letter")
                pause(0.3)
            }
            pause(1.4)
            tap(app.buttons["Tiếp tục"].firstMatch, "next")
            pause(0.4)
        }
    }

    private func playListen(questions: Int) {
        for _ in 0..<questions {
            let answer = button("answer")
            guard answer.waitForExistence(timeout: 3) else { return }
            pause(1.3)
            tap(answer, "answer")
            pause(1.3)
        }
    }

    private func finishSession() {
        let done = app.buttons["Hoàn thành"].firstMatch
        if done.waitForExistence(timeout: 5) {
            mark("result")
            pause(3.5)
            tap(done, "done")
            pause(1.2)
        }
    }

    // MARK: - Helpers

    private func launch(_ seed: String) {
        app = XCUIApplication()
        app.launchArguments = ["-demo", "-demoSeed", seed]
        app.launch()
        _ = app.buttons.firstMatch.waitForExistence(timeout: 10)
        pause(0.8)
    }

    private func button(_ id: String) -> XCUIElement {
        app.buttons[id].firstMatch
    }

    private var now: String { String(format: "%.3f", Date().timeIntervalSince1970) }

    private func mark(_ name: String) {
        log("DEMO|MARK|\(now)|\(name)")
    }

    private func tap(_ element: XCUIElement, _ name: String, timeout: TimeInterval = 6) {
        guard element.waitForExistence(timeout: timeout) else {
            log("DEMO|MISS|\(now)|\(name)")
            return
        }
        let f = element.frame
        let screen = app.frame
        let x = screen.width > 0 ? (f.midX - screen.minX) / screen.width : 0.5
        let y = screen.height > 0 ? (f.midY - screen.minY) / screen.height : 0.5
        log("DEMO|TAP|\(now)|\(String(format: "%.4f", x))|\(String(format: "%.4f", y))|\(name)")
        // A toast fading out can cover the element for a moment: wait, then tap by position if still covered.
        var waited = 0.0
        while !element.isHittable && waited < 3 {
            pause(0.3)
            waited += 0.3
        }
        if element.isHittable {
            element.tap()
        } else {
            element.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        }
    }

    private func swipe(up: Bool) {
        log("DEMO|SWIPE|\(now)|\(up ? "up" : "down")")
        let start = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: up ? 0.75 : 0.3))
        let end = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: up ? 0.3 : 0.75))
        start.press(forDuration: 0.05, thenDragTo: end, withVelocity: .slow, thenHoldForDuration: 0.1)
    }

    private func closeSheet() {
        log("DEMO|SWIPE|\(now)|sheet")
        let start = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.2))
        let end = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.98))
        start.press(forDuration: 0.05, thenDragTo: end, withVelocity: .fast, thenHoldForDuration: 0.05)
        pause(0.8)
    }

    private func goBack() {
        let back = app.navigationBars.buttons.element(boundBy: 0)
        tap(back, "back", timeout: 3)
    }

    private func handleToast(wait: TimeInterval = 1.2) {
        let ok = app.buttons["toast-ok"]
        guard ok.waitForExistence(timeout: wait) else { return }
        mark("toast")
        pause(3)
        tap(ok, "toast-ok")
        pause(0.8)
    }

    /// Prints the line and, when the workflow passes TEST_RUNNER_DEMO_LOG, appends it to that file on the Mac.
    private func log(_ line: String) {
        print(line)
        guard let path = ProcessInfo.processInfo.environment["DEMO_LOG"], !path.isEmpty else { return }
        let data = Data((line + "\n").utf8)
        if let handle = FileHandle(forWritingAtPath: path) {
            handle.seekToEndOfFile()
            handle.write(data)
            handle.closeFile()
        } else {
            FileManager.default.createFile(atPath: path, contents: data)
        }
    }

    private func pause(_ seconds: Double) {
        Thread.sleep(forTimeInterval: seconds)
    }
}
