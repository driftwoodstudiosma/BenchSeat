import XCTest

/// The editor's requirement scenarios (section 6) on the fixtures dated December 12, 2026.
@MainActor
final class EditorTests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    private func element(_ app: XCUIApplication, _ identifier: String) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: identifier).firstMatch
    }

    private func shows(_ app: XCUIApplication, _ label: String) -> Bool {
        app.descendants(matching: .any).matching(NSPredicate(format: "label == %@", label)).firstMatch.appears()
    }

    private func startNew(_ app: XCUIApplication, _ choice: String) {
        app.buttons["New"].firstMatch.tap()
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", choice)).firstMatch.tap()
        XCTAssertTrue(element(app, "customer-name").appears())
    }

    private func type(_ app: XCUIApplication, _ identifier: String, _ text: String) {
        let field = element(app, identifier)
        XCTAssertTrue(field.appears(), "\(identifier) is missing")
        field.tap()
        // A tap during a layout change can miss; typing needs the cursor in the field.
        if (field.value(forKey: "hasKeyboardFocus") as? Bool) != true { field.tap() }
        field.typeText(text)
    }

    private func openDraft(_ app: XCUIApplication, _ customer: String) {
        let row = element(app, "row-draft-\(customer)")
        XCTAssertTrue(row.appears())
        row.tap()
        XCTAssertTrue(element(app, "customer-name").appears())
    }

    // EDIT-12: a tap anywhere in the Notes block starts typing, not only on its first line.
    func testTappingTheNotesLabelStartsTyping() {
        let app = launchApp(fixture: "documents")
        openDraft(app, "José Ortega")
        let notes = element(app, "notes")
        app.swipeUp()
        XCTAssertTrue(notes.appears())
        let label = notes.frame.minY - 14
        app.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: notes.frame.maxX - 20, dy: label)).tap()
        XCTAssertTrue(app.keyboards.firstMatch.appears())
        notes.typeText("Use the side entrance.")
        XCTAssertEqual(notes.value as? String, "Use the side entrance.")
    }

    // Scenario A, up to Preview: EDIT-03, EDIT-04, EDIT-08, EDIT-09, EDIT-11, EDIT-12, EDIT-15, LINE-07, VAL-01
    func testWriteAnEstimateUpToPreview() {
        let app = launchApp(fixture: "empty")
        startNew(app, "New Estimate")
        XCTAssertTrue(app.navigationBars["New Estimate"].exists)
        XCTAssertFalse(element(app, "preview-button").isEnabled)

        type(app, "customer-name", "Rosa Kettering")
        element(app, "job-details").tap()
        type(app, "field-jobName", "Kitchen remodel")
        type(app, "field-address", "803 Sorrel Ct")
        element(app, "keyboard-done").tap()

        element(app, "add-line").tap()
        XCTAssertTrue(app.navigationBars["New Line Item"].appears())
        type(app, "line-description", "Cabinet install")
        type(app, "line-quantity", "3.5")
        type(app, "line-price", "80")
        element(app, "keyboard-done").tap()
        XCTAssertTrue(element(app, "new-line-amount").hasLabel("This Line, $280.00"))
        XCTAssertTrue(element(app, "new-line-total").hasLabel("New estimate total, $280.00"))
        app.buttons["Add + Another"].tap()

        // LINE-07: the sheet stays open, and the summary keeps the user's place.
        XCTAssertTrue(element(app, "new-line-summary").hasLabel("Estimate for Rosa Kettering · 1 line, $280.00"))
        app.buttons["Materials"].tap()
        app.buttons["Flat"].tap()
        type(app, "line-description", "Lumber")
        type(app, "line-price", "500")
        element(app, "keyboard-done").tap()
        app.buttons["Add Line"].tap()

        XCTAssertTrue(element(app, "document-total").hasLabel("Estimate total, $780.00"))
        XCTAssertTrue(element(app, "line-1").hasLabel("Cabinet install, Labor · 3.5 hr × $80.00, $280.00"))
        XCTAssertTrue(element(app, "line-2").hasLabel("Lumber, Materials · Flat rate, $500.00"))

        // EDIT-08: Lumber goes above Cabinet install.
        element(app, "line-2").press(forDuration: 1.0, thenDragTo: element(app, "table-header"))
        XCTAssertTrue(element(app, "line-1").hasLabel("Lumber, Materials · Flat rate, $500.00"))

        type(app, "notes", "Use the side entrance.")
        element(app, "keyboard-done").tap()

        element(app, "preview-button").tap()
        XCTAssertTrue(app.navigationBars["Preview"].appears())
        XCTAssertTrue(element(app, "preview-page").appears())

        // EDIT-03, EDIT-13: the list row follows what was typed.
        app.navigationBars["Preview"].buttons.firstMatch.tap()
        app.navigationBars["Estimate"].buttons.firstMatch.tap()
        XCTAssertTrue(
            element(app, "row-draft-Rosa Kettering").hasLabel(
                "Estimate draft, Rosa Kettering, Kitchen remodel, $780.00, Draft, edited Today"))
    }

    // NEW-03
    func testNewDocumentLeftUntouchedCreatesNothing() {
        let app = launchApp(fixture: "empty")
        startNew(app, "New Invoice")
        app.navigationBars["New Invoice"].buttons.firstMatch.tap()
        XCTAssertTrue(app.buttons["View Sample Invoice"].appears())
        XCTAssertFalse(element(app, "row-draft-No customer yet").exists)
    }

    // EDIT-03
    func testCustomerSuggestionFillsTheName() {
        let app = launchApp(fixture: "documents")
        startNew(app, "New Estimate")
        type(app, "customer-name", "Ros")
        XCTAssertTrue(app.buttons["Choose from Contacts"].appears())
        let suggestion = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Rosa Kettering")).firstMatch
        XCTAssertTrue(suggestion.appears())
        suggestion.tap()
        XCTAssertEqual(element(app, "customer-name").value as? String, "Rosa Kettering")
        XCTAssertFalse(app.buttons["Choose from Contacts"].exists)
    }

    // EDIT-04
    func testPhoneIsShapedAndADoubtfulEmailIsFlagged() {
        let app = launchApp(fixture: "empty")
        startNew(app, "New Estimate")
        element(app, "job-details").tap()
        type(app, "field-phone", "5155550163")
        XCTAssertEqual(element(app, "field-phone").value as? String, "(515) 555-0163")
        type(app, "field-email", "rosa")
        XCTAssertTrue(shows(app, "Check this email"))
        element(app, "field-email").typeText("@kettering.example")
        XCTAssertFalse(app.staticTexts["Check this email"].exists)
        element(app, "keyboard-done").tap()
        element(app, "job-details").tap()
        XCTAssertTrue(shows(app, "(515) 555-0163 · rosa@kettering.example"))
    }

    // EDIT-15, LINE-08
    // VAL-04: a line with neither hours nor price says both.
    func testUnfinishedLineIsNoted() {
        let app = launchApp(fixture: "empty")
        startNew(app, "New Estimate")
        element(app, "add-line").tap()
        type(app, "line-description", "Grout sealing")
        element(app, "keyboard-done").tap()
        app.buttons["Add Line"].tap()
        XCTAssertTrue(
            element(app, "line-1").hasLabel("Grout sealing, Labor · 0 hr × $0.00, $0.00, Needs hours and a price"))
    }

    func testEmptyNewLineIsNotAdded() {
        let app = launchApp(fixture: "empty")
        startNew(app, "New Estimate")
        element(app, "add-line").tap()
        element(app, "keyboard-done").tap()
        app.buttons["Add Line"].tap()
        XCTAssertTrue(shows(app, "Enter a description"))
        app.buttons["Cancel"].tap()
        XCTAssertTrue(shows(app, "No line items yet"))
    }

    // EDIT-15: the keypad bar
    func testQuickAmounts() {
        let app = launchApp(fixture: "empty")
        startNew(app, "New Estimate")
        element(app, "add-line").tap()
        type(app, "line-quantity", "2")
        app.buttons["Add a half"].tap()
        XCTAssertEqual(element(app, "line-quantity").value as? String, "2.5")
        app.buttons["Flat"].tap()
        XCTAssertFalse(element(app, "line-quantity").exists)
    }

    // VAL-01, VAL-02, VAL-04
    func testPreviewMarksProblemLines() {
        let app = launchApp(fixture: "empty")
        startNew(app, "New Estimate")
        element(app, "add-line").tap()
        type(app, "line-description", "Cabinet install")
        type(app, "line-price", "80")
        element(app, "keyboard-done").tap()
        app.buttons["Add Line"].tap()
        // VAL-04: noted at once in ochre, before Preview is tried.
        XCTAssertTrue(
            element(app, "line-1").hasLabel("Cabinet install, Labor · 0 hr × $80.00, $0.00, Needs hours"))

        element(app, "preview-button").tap()
        XCTAssertTrue(shows(app, "Line 1"))
        XCTAssertTrue(
            element(app, "line-1").hasLabel(
                "Cabinet install, Labor · 0 hr × $80.00, $0.00, Enter hours greater than 0"))
        element(app, "line-quantity").typeText("3.5")
        XCTAssertTrue(element(app, "line-amount").hasLabel("$280.00"))
        element(app, "keyboard-done").tap()
        element(app, "line-done").tap()

        element(app, "preview-button").tap()
        XCTAssertTrue(app.navigationBars["Preview"].appears())
    }

    // EDIT-08, LINE-05, LINE-09, LINE-13
    func testDuplicateAndDeleteWithUndo() {
        let app = launchApp(fixture: "documents")
        openDraft(app, "José Ortega")
        XCTAssertTrue(element(app, "document-total").hasLabel("Estimate total, $2,950.00"))

        element(app, "line-1").tap()
        XCTAssertTrue(element(app, "line-amount").hasLabel("$2,950.00"))
        app.buttons["Duplicate"].tap()
        XCTAssertTrue(shows(app, "Line 2"))
        XCTAssertTrue(element(app, "document-total").hasLabel("Estimate total, $5,900.00"))

        app.buttons["Delete Line Item"].tap()
        XCTAssertTrue(shows(app, "Line deleted"))
        XCTAssertTrue(element(app, "document-total").hasLabel("Estimate total, $2,950.00"))
        app.buttons["Undo"].tap()
        XCTAssertTrue(element(app, "document-total").hasLabel("Estimate total, $5,900.00"))
        XCTAssertTrue(element(app, "line-2").exists)
    }

    // DATE-04
    func testValidUntilCanBeChangedAndReset() {
        let app = launchApp(fixture: "empty")
        startNew(app, "New Estimate")
        let date = element(app, "end-date")
        XCTAssertTrue(date.hasLabel("Jan 11, 2027"))
        date.tap()
        XCTAssertTrue(shows(app, "30 days (your default)"))
        app.buttons["No End Date"].tap()
        XCTAssertTrue(date.hasLabel("No end date"))
        date.tap()
        app.buttons["Reset to 30 Days"].tap()
        XCTAssertTrue(date.hasLabel("Jan 11, 2027"))
    }

    // EDIT-02, LIFE-07: no question; the draft goes at once and Undo puts it back in the list.
    func testDeleteDraftFromTheMoreMenu() {
        let app = launchApp(fixture: "documents")
        openDraft(app, "José Ortega")
        app.buttons["More"].tap()
        app.buttons["Delete Draft"].tap()
        XCTAssertTrue(app.navigationBars["Documents"].appears())
        XCTAssertTrue(shows(app, "Draft deleted"))
        XCTAssertFalse(element(app, "row-draft-José Ortega").exists)
        app.buttons["Undo"].tap()
        XCTAssertTrue(element(app, "row-draft-José Ortega").appears())
        XCTAssertTrue(app.navigationBars["Documents"].exists)
    }
}
