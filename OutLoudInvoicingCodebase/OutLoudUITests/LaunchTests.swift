import XCTest

/// Launches the app on an in-memory fixture, so no test reads or changes real documents.
@MainActor
func launchApp(fixture: String) -> XCUIApplication {
    let app = XCUIApplication()
    app.launchArguments = ["-fixture", fixture]
    app.launch()
    return app
}

extension XCUIElement {
    @MainActor
    func appears(_ timeout: TimeInterval = 10) -> Bool { waitForExistence(timeout: timeout) }

    /// Waits for the cursor to be in this field.
    @MainActor
    func hasFocus(timeout: TimeInterval = 5) -> Bool {
        let focused = XCTNSPredicateExpectation(
            predicate: NSPredicate(format: "hasKeyboardFocus == true"), object: self)
        return XCTWaiter().wait(for: [focused], timeout: timeout) == .completed
    }

    /// Waits for the element to read exactly this to VoiceOver.
    @MainActor
    func hasLabel(_ text: String, timeout: TimeInterval = 10) -> Bool {
        guard waitForExistence(timeout: timeout) else { return false }
        let matches = NSPredicate(format: "label == %@", text)
        if XCTWaiter().wait(for: [XCTNSPredicateExpectation(predicate: matches, object: self)], timeout: timeout)
            == .completed
        {
            return true
        }
        XCTContext.runActivity(named: "Expected \"\(text)\" but read \"\(label)\"") { _ in }
        print("LABEL MISMATCH expected: \(text) | read: \(label)")
        return false
    }
}

final class LaunchTests: XCTestCase {
    @MainActor
    func testLaunchShowsDocuments() {
        let app = launchApp(fixture: "empty")
        XCTAssertTrue(app.navigationBars["Documents"].appears())
    }
}
