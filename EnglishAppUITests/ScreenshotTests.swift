import XCTest

/// Takes real screenshots of the learning screens (a lesson's four steps, grammar, reading, writing,
/// the mistake book) for the project owner. Run with: gh workflow run diag.yml -f test=ScreenshotTests
final class ScreenshotTests: XCTestCase {
    private var app: XCUIApplication!
    private var count = 0

    override func setUp() { continueAfterFailure = true }

    func testLearningScreens() {
        app = XCUIApplication()
        app.launchArguments = ["-demo", "-demoSeed", "journey"]
        app.launch()
        tap("continue-lesson")
        shot("bang-bai-hoc")

        // 1. Cards
        tap("activity-cards"); tap("activity-start")
        sleep(2); shot("the-tu-mat-truoc")
        let flip = app.buttons["Lật thẻ"].firstMatch
        if flip.waitForExistence(timeout: 4) { flip.tap(); sleep(2); shot("the-tu-mat-sau") }
        for _ in 0..<12 {
            let f = app.buttons["Lật thẻ"].firstMatch
            guard f.waitForExistence(timeout: 3) else { break }
            f.tap()
            tap("rate-good", wait: 3)
        }
        tapLabel("Hoàn thành"); sleep(2)
        dismissToast()

        // 2. Practice: answer the second question wrongly to show the mistake list
        tap("activity-practice"); tap("activity-start")
        sleep(2); shot("luyen-tap-cau-hoi")
        for i in 0..<12 {
            let answer = app.buttons["answer"].firstMatch
            guard answer.waitForExistence(timeout: 3) else { break }
            let wrong = app.buttons["option"].firstMatch
            if i == 1 && wrong.exists { wrong.tap() } else { answer.tap() }
            tapLabel("Kiểm tra")
            sleep(1)
            if i == 1 { shot("luyen-tap-tra-loi-sai") }
            tapLabel("Tiếp tục")
        }
        sleep(2); shot("ket-qua-xem-lai-cau-sai")
        tapLabel("Hoàn thành"); sleep(2)
        dismissToast()

        // 3. Dictation
        tap("activity-dictation"); tap("activity-start")
        sleep(2)
        let field = app.textFields.matching(NSPredicate(format: "identifier BEGINSWITH 'dictation|'")).firstMatch
        if field.waitForExistence(timeout: 4) {
            shot("nghe-chep")
            let word = String(field.identifier.dropFirst("dictation|".count))
            field.tap(); field.typeText(word)
            tapLabel("Kiểm tra"); sleep(1); shot("nghe-chep-dung")
        }
        app.buttons["session-close"].firstMatch.tap(); sleep(2)

        // 4. Speaking
        tap("activity-speaking"); tap("activity-start")
        sleep(3); shot("luyen-noi")
        app.buttons["session-close"].firstMatch.tap(); sleep(2)
        app.swipeDown(velocity: .fast); sleep(2)

        // 5. Courses tab: A1 grammar lesson and an exercise
        app.tabBars.buttons["Khóa học"].tap(); sleep(2); shot("tab-khoa-hoc")
        tap("course-A1"); sleep(2); shot("khoa-a1-tu-vung")
        let segment = app.segmentedControls["course-section"].firstMatch
        if segment.waitForExistence(timeout: 4) {
            segment.buttons["Ngữ pháp"].tap(); sleep(2); shot("khoa-a1-ngu-phap")
            let lesson = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH 'grammar-a1'")).firstMatch
            if lesson.waitForExistence(timeout: 4) {
                lesson.tap(); sleep(2); shot("bai-ngu-phap-giai-thich")
                app.swipeUp(); sleep(1); shot("bai-ngu-phap-vi-du")
                tap("grammar-start", wait: 4); sleep(2); shot("bai-tap-ngu-phap")
                app.buttons["session-close"].firstMatch.tap(); sleep(2)
                app.navigationBars.buttons.element(boundBy: 0).tap(); sleep(2)
            }
            // 6. Reading and writing
            segment.buttons["Đọc & Viết"].tap(); sleep(2); shot("doc-va-viet")
            let reading = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH 'reading-r-a1'")).firstMatch
            if reading.waitForExistence(timeout: 4) {
                reading.tap(); sleep(2); shot("bai-doc")
                app.swipeUp(); sleep(1); shot("bai-doc-cau-hoi")
                app.buttons["session-close"].firstMatch.tap(); sleep(2)
            }
            let writing = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH 'writing-w-a1'")).firstMatch
            if writing.waitForExistence(timeout: 4) {
                writing.tap(); sleep(2)
                let input = app.textFields["writing-field"].firstMatch
                if input.waitForExistence(timeout: 4) {
                    input.tap(); input.typeText("I is a student")
                    tap("writing-check"); sleep(1); shot("viet-cau-cham-diem")
                }
                app.buttons["session-close"].firstMatch.tap(); sleep(2)
            }
        }

        // 7. Mistake book
        app.tabBars.buttons["Ôn tập"].tap(); sleep(2)
        tap("review-mistakes"); sleep(2); shot("so-cau-sai")
    }

    // MARK: - Helpers

    private func tap(_ id: String, wait: TimeInterval = 6) {
        let e = app.buttons[id].firstMatch
        guard e.waitForExistence(timeout: wait) else { print("SHOT|missing \(id)"); return }
        if e.isHittable { e.tap() } else { e.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap() }
        sleep(1)
    }

    private func tapLabel(_ label: String) {
        let e = app.buttons[label].firstMatch
        if e.waitForExistence(timeout: 4) { e.tap() }
    }

    private func dismissToast() {
        let ok = app.buttons.matching(identifier: "toast-ok").allElementsBoundByIndex.first { $0.isHittable }
        ok?.tap()
        sleep(1)
    }

    private func shot(_ name: String) {
        count += 1
        let a = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        a.name = String(format: "%02d-%@", count, name)
        a.lifetime = .keepAlways
        add(a)
    }
}
