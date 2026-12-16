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

/// Closes the line sheet the way a person does, down from its top edge; there is no Done (LINE-08).
/// In the regular width the line is a side panel with no grabber, closed by tapping the page.
@MainActor
func closeLineSheet(_ app: XCUIApplication) {
    let amount = app.descendants(matching: .any).matching(identifier: "line-amount").firstMatch
    XCTAssertTrue(amount.waitForExistence(timeout: 5), "No line sheet is open")
    for attempt in 0..<3 where amount.exists {
        if !lineIsASheet(app) {
            tapThePage(app)
            _ = amount.waitForNonExistence(timeout: 3)
            continue
        }
        if attempt > 0 { hideLineKeyboard(app) }
        // The header's top padding is part of the sheet; above it is the page. A full-height
        // sheet puts that padding at the screen's top edge, where a drag opens Notification
        // Center, so there the drag starts lower, on the Description label under the amount.
        let nearTopEdge = amount.frame.minY < 80
        let top = amount.coordinate(
            withNormalizedOffset: CGVector(dx: 0.5, dy: nearTopEdge ? 1.0 : -0.4)
        ).withOffset(CGVector(dx: 0, dy: nearTopEdge ? 24 : 0))
        top.press(forDuration: 0.1, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 1.0)))
        _ = amount.waitForNonExistence(timeout: 3)
    }
    XCTAssertFalse(amount.exists, "The line sheet did not close")
}

/// One close with no retry, for a check that has to follow it at once.
@MainActor
func closeLineSheetOnce(_ app: XCUIApplication) {
    let amount = app.descendants(matching: .any).matching(identifier: "line-amount").firstMatch
    guard lineIsASheet(app) else { return tapThePage(app) }
    amount.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: -0.4))
        .press(forDuration: 0.1, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 1.0)))
}

@MainActor
private func lineIsASheet(_ app: XCUIApplication) -> Bool {
    app.buttons["Sheet Grabber"].exists
}

/// The page's table header: part of the page that closes the line and does nothing else.
@MainActor
private func tapThePage(_ app: XCUIApplication) {
    app.descendants(matching: .any).matching(identifier: "table-header").firstMatch.tap()
}

/// On a small screen the full-height sheet with the keyboard up can miss the drag; with the
/// keyboard put away it is shorter. Hide Keyboard is on the bar in the last field (LINE-02).
@MainActor
private func hideLineKeyboard(_ app: XCUIApplication) {
    let next = app.descendants(matching: .any).matching(identifier: "keyboard-next").firstMatch
    let hide = app.descendants(matching: .any).matching(identifier: "keyboard-hide").firstMatch
    for _ in 0..<3 where !hide.exists && next.exists { next.tap() }
    guard hide.exists else { return }
    hide.tap()
    _ = app.keyboards.firstMatch.waitForNonExistence(timeout: 3)
}

final class LaunchTests: XCTestCase {
    @MainActor
    func testLaunchShowsDocuments() {
        let app = launchApp(fixture: "empty")
        XCTAssertTrue(app.navigationBars["Documents"].appears())
    }
}
