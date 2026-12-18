import XCTest

@MainActor
final class OchreShotProbe: XCTestCase {
    func testShot() throws {
        let app = launchApp(fixture: "documents")
        let row = app.descendants(matching: .any).matching(identifier: "row-draft-José Ortega").firstMatch
        XCTAssertTrue(row.appears())
        row.tap()
        let add = app.descendants(matching: .any).matching(identifier: "add-line").firstMatch
        XCTAssertTrue(add.appears())
        add.tap()
        let field = app.descendants(matching: .any).matching(identifier: "line-description").firstMatch
        XCTAssertTrue(field.appears())
        field.typeText("Grout sealing")
        closeLineSheet(app)
        let line = app.descendants(matching: .any).matching(NSPredicate(format: "label BEGINSWITH 'Grout sealing'"))
            .firstMatch
        XCTAssertTrue(line.appears())
        sleep(4)
        let name = ProcessInfo.processInfo.environment["SHOT"] ?? "shot"
        let data = XCUIScreen.main.screenshot().pngRepresentation
        try data.write(to: URL(fileURLWithPath: "/private/tmp/claude-501/s/779089943715/scratchpad/shots/\(name).png"))
    }
}
