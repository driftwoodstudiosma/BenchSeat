import XCTest

@MainActor
final class PolishShotProbe: XCTestCase {
    private func shot(_ name: String) {
        let data = XCUIScreen.main.screenshot().pngRepresentation
        try? data.write(to: URL(fileURLWithPath: "/private/tmp/claude-501/s/779089943715/scratchpad/polish/\(name).png"))
    }
    private func el(_ app: XCUIApplication, _ id: String) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: id).firstMatch
    }

    func testShots() throws {
        let app = launchApp(fixture: "documents")
        sleep(2)
        shot("01-list-top")
        app.swipeUp(velocity: .slow)
        sleep(1)
        shot("02-list-scrolled")
        app.swipeDown(velocity: .slow)
        sleep(1)
        el(app, "row-draft-José Ortega").tap()
        XCTAssertTrue(el(app, "add-line").appears())
        el(app, "add-line").tap()
        let desc = el(app, "line-description")
        XCTAssertTrue(desc.appears())
        desc.typeText("Grout sealing")
        sleep(1)
        shot("03-sheet-incomplete")
        el(app, "keyboard-next").tap()
        el(app, "line-quantity").typeText("2")
        el(app, "keyboard-next").tap()
        el(app, "line-price").typeText("85")
        sleep(1)
        shot("04-sheet-complete-keyboard")
        el(app, "line-done").tap()
        usleep(400_000)
        shot("05-just-added-tint")
        sleep(3)
        shot("06-after-tint")
        el(app, "add-line").tap()
        XCTAssertTrue(el(app, "line-description").appears())
        el(app, "line-description").typeText("Caulk")
        el(app, "line-done").tap()
        usleep(400_000)
        shot("07-unfinished-just-added")
        usleep(2_300_000)
        shot("08-unfinished-mid-fade")
        sleep(2)
        shot("09-unfinished-settled")
    }
}
