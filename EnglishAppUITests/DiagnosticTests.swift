import XCTest

/// Smoke test: finishes the cards of the first lesson, then checks the app is still on screen and usable,
/// with a real screenshot (screen recordings on GitHub's simulators can miss the app's layers).
final class DiagnosticTests: XCTestCase {
    override func setUp() { continueAfterFailure = true }

    func testCardsThenLessonSheet() { runCards(extra: [], name: "cards") }

    private func runCards(extra: [String], name: String) {
        let app = XCUIApplication()
        app.launchArguments = ["-demo", "-demoSeed", "journey"] + extra
        app.launch()
        func tapWhenReady(_ e: XCUIElement) {
            guard e.waitForExistence(timeout: 8) else { print("DIAG|\(name)|missing \(e)"); return }
            e.tap()
        }
        tapWhenReady(app.buttons["continue-lesson"].firstMatch)
        tapWhenReady(app.buttons["activity-cards"].firstMatch)
        tapWhenReady(app.buttons["activity-start"].firstMatch)
        for _ in 0..<12 {
            let flip = app.buttons["Lật thẻ"].firstMatch
            guard flip.waitForExistence(timeout: 3) else { break }
            flip.tap()
            let good = app.buttons["rate-good"].firstMatch
            if good.waitForExistence(timeout: 3) { good.tap() }
        }
        tapWhenReady(app.buttons["Hoàn thành"].firstMatch)
        sleep(4)
        attach(app, "\(name)-after-finish")
        let practice = app.buttons["activity-practice"].firstMatch
        let ok = app.buttons.matching(identifier: "toast-ok").firstMatch
        print("DIAG|\(name)|state=\(app.state.rawValue)|practiceExists=\(practice.exists)|practiceHittable=\(practice.exists && practice.isHittable)|toastExists=\(ok.exists)|toastHittable=\(ok.exists && ok.isHittable)")
        if ok.exists && ok.isHittable { ok.tap(); sleep(2); attach(app, "\(name)-after-toast") }
        print("DIAG|\(name)|afterToast practiceHittable=\(practice.exists && practice.isHittable)")
        XCTAssertEqual(app.state, .runningForeground)
        XCTAssertTrue(practice.exists && practice.isHittable, "lesson sheet not usable after finishing cards")
        print("DIAG|\(name)|tree\n\(app.debugDescription.prefix(3000))")
    }

    private func attach(_ app: XCUIApplication, _ name: String) {
        let a = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        a.name = name
        a.lifetime = .keepAlways
        add(a)
    }
}
