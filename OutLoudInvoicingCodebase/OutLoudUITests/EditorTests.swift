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

    /// EDIT-08 by long press and drag. Right after the sheet closes the page is still
    /// scrolling the line into view and can drop the drag, so it is tried again, but only
    /// while the line is still second: a second drag after a late success would undo it.
    private func dragSecondLineToTop(_ app: XCUIApplication, moving label: String) {
        let second = element(app, "line-2")
        XCTAssertTrue(second.hasLabel(label))
        // The page has settled once the new line's tint is gone (EDIT-10).
        let plain = XCTNSPredicateExpectation(
            predicate: NSPredicate(format: "value == nil OR value == ''"), object: second)
        _ = XCTWaiter().wait(for: [plain], timeout: 6)
        for _ in 0..<3 where second.label == label {
            second.press(forDuration: 1.2, thenDragTo: element(app, "table-header"))
            if element(app, "line-1").hasLabel(label, timeout: 3) { break }
        }
        XCTAssertTrue(element(app, "line-1").hasLabel(label))
    }

    private func type(_ app: XCUIApplication, _ identifier: String, _ text: String) {
        let field = element(app, identifier)
        XCTAssertTrue(field.appears(), "\(identifier) is missing")
        field.tap()
        // A tap during a layout change (a sheet rising, Job Details opening) can miss, and so can
        // the first tap after typeText, which hides and restores the keyboard (Technical Design
        // 18.5); typing needs the cursor in the field.
        let focused = NSPredicate(format: "hasKeyboardFocus == true")
        for _ in 0..<3 {
            let wait = XCTNSPredicateExpectation(predicate: focused, object: field)
            if XCTWaiter().wait(for: [wait], timeout: 2) == .completed { break }
            // The page keyboard's bar spans the width just above the keyboard and can cover
            // the lower half of a field there; its upper part is still the field.
            field.coordinate(withNormalizedOffset: CGVector(dx: 0.3, dy: 0.2)).tap()
        }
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

    // Scenario A, up to Preview: EDIT-03, EDIT-04, EDIT-08, EDIT-09, EDIT-11, EDIT-12, LINE-02, LINE-07, LINE-08, VAL-01
    func testWriteAnEstimateUpToPreview() {
        let app = launchApp(fixture: "empty")
        startNew(app, "New Estimate")
        XCTAssertTrue(app.navigationBars["New Estimate"].exists)
        XCTAssertFalse(element(app, "preview-button").isEnabled)

        type(app, "customer-name", "Rosa Kettering")
        element(app, "job-details").tap()
        type(app, "field-jobName", "Kitchen remodel")
        // The keyboard's bar covers the lower half of the Address field just above it.
        element(app, "keyboard-done").tap()
        type(app, "field-address", "803 Sorrel Ct")
        element(app, "keyboard-done").tap()

        element(app, "add-line").tap()
        type(app, "line-description", "Cabinet install")
        type(app, "line-quantity", "3.5")
        type(app, "line-price", "80")
        XCTAssertTrue(element(app, "line-amount").hasLabel("$280.00"))
        app.buttons["Add Another Line"].firstMatch.tap()

        // LINE-07: the sheet stays open on the next row.
        XCTAssertTrue(shows(app, "Line 2"))
        app.buttons["Materials"].tap()
        app.buttons["Flat"].tap()
        type(app, "line-description", "Lumber")
        type(app, "line-price", "500")
        closeLineSheet(app)

        XCTAssertTrue(element(app, "document-total").hasLabel("Estimate total, $780.00"))
        XCTAssertTrue(element(app, "line-1").hasLabel("Cabinet install, Labor · 3.5 hr × $80.00, $280.00"))
        XCTAssertTrue(element(app, "line-2").hasLabel("Lumber, Materials · Flat rate, $500.00"))

        // EDIT-08: Lumber goes above Cabinet install.
        dragSecondLineToTop(app, moving: "Lumber, Materials · Flat rate, $500.00")

        type(app, "notes", "Use the side entrance.")
        element(app, "keyboard-done").tap()

        element(app, "preview-button").tap()
        XCTAssertTrue(app.navigationBars["Preview"].appears())
        XCTAssertTrue(element(app, "preview-page").appears())
        XCTAssertFalse(element(app, "unfinished-strip").exists)

        // EDIT-03, EDIT-13: the list row follows what was typed.
        app.navigationBars["Preview"].buttons.firstMatch.tap()
        app.navigationBars["Estimate"].buttons.firstMatch.tap()
        XCTAssertTrue(
            element(app, "row-draft-Rosa Kettering").hasLabel(
                "Estimate draft, Rosa Kettering, Kitchen remodel, $780.00, Draft, edited Today"))
    }

    // EDIT-09: Add Line Item puts the row on the page at once, and it follows the typing.
    func testNewRowAppearsAtOnceAndFollowsTyping() {
        let app = launchApp(fixture: "empty")
        startNew(app, "New Estimate")
        element(app, "add-line").tap()
        XCTAssertTrue(element(app, "line-1").hasLabel("Labor"))
        XCTAssertTrue(element(app, "line-description").hasFocus())
        app.typeText("Cabinet install")
        XCTAssertTrue(element(app, "line-1").hasLabel("Cabinet install, Labor"))
        type(app, "line-quantity", "3.5")
        type(app, "line-price", "80")
        XCTAssertTrue(element(app, "line-1").hasLabel("Cabinet install, Labor · 3.5 hr × $80.00, $280.00"))
        XCTAssertTrue(element(app, "document-total").hasLabel("Estimate total, $280.00"))
    }

    // LINE-02, LINE-07, LINE-08: Next goes to the next empty field; Add Another Line once the line
    // is complete; the checkmark puts the keyboard away, then closes the sheet and keeps the line.
    func testLineSheetBar() {
        let app = launchApp(fixture: "empty")
        startNew(app, "New Estimate")
        element(app, "add-line").tap()
        XCTAssertTrue(element(app, "line-description").hasFocus())
        XCTAssertTrue(element(app, "bar-next").exists)
        XCTAssertFalse(element(app, "keyboard-hide").exists)
        XCTAssertFalse(element(app, "keyboard-another-line").exists)
        XCTAssertTrue(element(app, "line-done").hasLabel("Done"))
        app.typeText("Stair treads")
        // Description filled: Next skips to the hours, then the rate. The first tap after typeText
        // can be dropped (Technical Design 18.5), so Next is tapped again only while it is still there.
        for _ in 0..<3 where !element(app, "line-quantity").hasFocus(timeout: 2) {
            element(app, "bar-next").tap()
        }
        XCTAssertTrue(element(app, "line-quantity").hasFocus())
        app.typeText("3")
        element(app, "bar-next").tap()
        XCTAssertTrue(element(app, "line-price").hasFocus())
        // The only gap has the cursor: no Next, and nothing to add yet.
        XCTAssertFalse(element(app, "bar-next").exists)
        XCTAssertFalse(element(app, "keyboard-another-line").exists)
        app.typeText("85")
        XCTAssertTrue(element(app, "keyboard-another-line").appears())
        XCTAssertTrue(element(app, "keyboard-another-line").hasLabel("Add Another Line"))
        XCTAssertFalse(element(app, "bar-next").exists)
        // In every field once complete, not only the last.
        element(app, "line-description").tap()
        XCTAssertTrue(element(app, "line-description").hasFocus())
        XCTAssertTrue(element(app, "keyboard-another-line").appears())
        // One tap of the checkmark closes the line, keyboard and all, as a swipe does, and the
        // line stays on the page. Tapped again only while the sheet is still there: the first tap
        // after typing can be dropped (Technical Design 18.5).
        for _ in 0..<3 where element(app, "line-amount").exists {
            element(app, "line-done").tap()
            _ = element(app, "line-amount").waitForNonExistence(timeout: 3)
        }
        XCTAssertFalse(element(app, "line-amount").exists)
        XCTAssertFalse(app.keyboards.firstMatch.exists)
        XCTAssertTrue(element(app, "line-1").hasLabel("Stair treads, Labor · 3 hr × $85.00, $255.00"))
    }

    // LINE-02: rate first. Next wraps round to the empty description, then the hours; the line
    // and total come out the same as typing in order.
    func testRateFirst() {
        let app = launchApp(fixture: "empty")
        startNew(app, "New Estimate")
        element(app, "add-line").tap()
        XCTAssertTrue(element(app, "line-description").hasFocus())
        type(app, "line-price", "85")
        element(app, "bar-next").tap()
        XCTAssertTrue(element(app, "line-description").hasFocus())
        app.typeText("Stair treads")
        element(app, "bar-next").tap()
        XCTAssertTrue(element(app, "line-quantity").hasFocus())
        app.typeText("3")
        XCTAssertTrue(element(app, "line-amount").hasLabel("$255.00"))
        closeLineSheet(app)
        XCTAssertTrue(element(app, "line-1").hasLabel("Stair treads, Labor · 3 hr × $85.00, $255.00"))
        XCTAssertTrue(element(app, "document-total").hasLabel("Estimate total, $255.00"))
    }

    // LINE-02, LINE-05: the status under the label, in the document's own word.
    func testLineStatus() {
        let app = launchApp(fixture: "empty")
        startNew(app, "New Estimate")
        element(app, "add-line").tap()
        XCTAssertTrue(element(app, "line-status").hasLabel("Updates the estimate as you type"))
        type(app, "line-description", "Stair treads")
        type(app, "line-quantity", "3")
        XCTAssertTrue(element(app, "line-status").hasLabel("Updates the estimate as you type"))
        type(app, "line-price", "85")
        XCTAssertTrue(element(app, "line-status").hasLabel("On the estimate"))
        closeLineSheet(app)
        app.navigationBars.buttons.firstMatch.tap()

        startNew(app, "New Invoice")
        element(app, "add-line").tap()
        XCTAssertTrue(element(app, "line-status").hasLabel("Updates the invoice as you type"))
    }

    // LINE-02: the status shows for the first three lines completed, stays on the third until it
    // closes, and is gone from the fourth on, until the next fresh install.
    func testLineStatusOnlyForTheFirstLines() {
        let app = launchApp(fixture: "empty")
        startNew(app, "New Estimate")
        element(app, "add-line").tap()
        for (index, name) in ["Sanding", "Staining", "Sealing"].enumerated() {
            XCTAssertTrue(element(app, "line-status").appears(), "no status on line \(index + 1)")
            app.buttons["Flat"].tap()
            type(app, "line-description", name)
            type(app, "line-price", "40")
            XCTAssertTrue(element(app, "line-status").hasLabel("On the estimate"))
            XCTAssertTrue(app.buttons["Add Another Line"].firstMatch.appears())
            app.buttons["Add Another Line"].firstMatch.tap()
            XCTAssertTrue(shows(app, "Line \(index + 2)"))
        }
        XCTAssertTrue(element(app, "line-description").hasFocus())
        XCTAssertFalse(element(app, "line-status").exists)
        // The total outlasts the status (LINE-02).
        XCTAssertTrue(element(app, "line-document-total").hasLabel("Estimate total $120.00"))
    }

    // LINE-02, LINE-05: the document total under the line amount, live as the line is typed, with
    // the keyboard up; hidden while the open line is the only line, shown once the new row is there.
    func testLineSheetShowsTheDocumentTotal() {
        let app = launchApp(fixture: "empty")
        startNew(app, "New Estimate")
        element(app, "add-line").tap()
        type(app, "line-description", "Stair treads")
        type(app, "line-quantity", "6")
        type(app, "line-price", "85")
        XCTAssertTrue(element(app, "line-amount").hasLabel("$510.00"))
        XCTAssertFalse(element(app, "line-document-total").exists)
        XCTAssertTrue(app.buttons["Add Another Line"].firstMatch.appears())
        app.buttons["Add Another Line"].firstMatch.tap()
        XCTAssertTrue(shows(app, "Line 2"))
        XCTAssertTrue(app.keyboards.firstMatch.appears())
        XCTAssertTrue(element(app, "line-document-total").hasLabel("Estimate total $510.00"))
        type(app, "line-description", "Handrail")
        type(app, "line-quantity", "2")
        type(app, "line-price", "8")
        XCTAssertTrue(element(app, "line-document-total").hasLabel("Estimate total $526.00"))
        app.typeText("5")
        XCTAssertTrue(element(app, "line-amount").hasLabel("$170.00"))
        XCTAssertTrue(element(app, "line-document-total").hasLabel("Estimate total $680.00"))
        XCTAssertTrue(app.keyboards.firstMatch.exists)
        // The same figure as the page's band behind the sheet.
        XCTAssertTrue(element(app, "document-total").hasLabel("Estimate total, $680.00"))
    }

    // LINE-02: the total takes the document's own word.
    func testLineSheetTotalSaysQuoteAndInvoice() {
        let app = launchApp(fixture: "emptyQuotes")
        for (choice, label) in [("New Quote", "Quote total $40.00"), ("New Invoice", "Invoice total $40.00")] {
            startNew(app, choice)
            element(app, "add-line").tap()
            app.buttons["Flat"].tap()
            type(app, "line-description", "Haul away")
            type(app, "line-price", "40")
            XCTAssertTrue(app.buttons["Add Another Line"].firstMatch.appears())
            app.buttons["Add Another Line"].firstMatch.tap()
            XCTAssertTrue(shows(app, "Line 2"))
            XCTAssertTrue(element(app, "line-document-total").hasLabel(label))
            closeLineSheet(app)
            app.navigationBars.buttons.firstMatch.tap()
        }
    }

    func testLineStatusSaysQuote() {
        let app = launchApp(fixture: "emptyQuotes")
        startNew(app, "New Quote")
        element(app, "add-line").tap()
        XCTAssertTrue(element(app, "line-status").hasLabel("Updates the quote as you type"))
        app.buttons["Flat"].tap()
        type(app, "line-description", "Haul away")
        type(app, "line-price", "40")
        XCTAssertTrue(element(app, "line-status").hasLabel("On the quote"))
    }

    // LINE-07: the bottom row's Add Another Line is there either way, and adds a row when tapped.
    func testAddAnotherLineFromTheBottomRow() {
        let app = launchApp(fixture: "empty")
        startNew(app, "New Estimate")
        element(app, "add-line").tap()
        type(app, "line-description", "Stair treads")
        type(app, "line-quantity", "3")
        type(app, "line-price", "85")
        closeLineSheet(app)
        // A complete line opens with the keyboard down, so the bottom row shows.
        element(app, "line-1").tap()
        XCTAssertTrue(element(app, "another-line").appears())
        XCTAssertTrue(app.buttons["Delete Line Item"].exists)
        XCTAssertTrue(app.buttons["Duplicate"].exists)
        XCTAssertFalse(app.buttons["Cancel"].exists)
        // Measured once the sheet has settled.
        sleep(1)
        XCTAssertGreaterThanOrEqual(element(app, "another-line").frame.height, 44)
        let done = element(app, "line-done").frame
        XCTAssertTrue(done.width >= 44 && done.height >= 44, "the checkmark is \(done)")
        element(app, "another-line").tap()
        XCTAssertTrue(shows(app, "Line 2"))
        XCTAssertTrue(element(app, "line-description").hasFocus())
    }

    // LINE-01: the sheet rests at the height of its content. Dragging it up does not lift it
    // away from its bottom row, and leaves no blank space under the fields.
    func testLineSheetRestsAtItsContentHeight() {
        let app = launchApp(fixture: "empty")
        startNew(app, "New Estimate")
        element(app, "add-line").tap()
        app.buttons["Flat"].tap()
        type(app, "line-description", "Call-out")
        type(app, "line-price", "90")
        closeLineSheet(app)
        // A complete line opens with the keyboard down, at its resting height.
        element(app, "line-1").tap()
        let bottomRow = element(app, "another-line")
        XCTAssertTrue(bottomRow.appears())
        sleep(1)
        let amountTop = element(app, "line-amount").frame.minY
        let rowBottom = bottomRow.frame.maxY
        let window = app.windows.firstMatch.frame
        XCTAssertGreaterThan(window.maxY - rowBottom, 0, "the bottom row is off screen")
        XCTAssertLessThan(window.maxY - rowBottom, 80, "blank space under the bottom row")
        element(app, "line-amount").coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: -0.4))
            .press(forDuration: 0.1, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.1)))
        sleep(1)
        XCTAssertEqual(element(app, "line-amount").frame.minY, amountTop, accuracy: 4, "the sheet grew")
        XCTAssertEqual(bottomRow.frame.maxY, rowBottom, accuracy: 4, "the bottom row moved")
    }

    // LINE-02: every field and the bar fit above the keyboard; run on the smallest iPhone too.
    func testLineSheetFitsAboveTheKeyboard() {
        let app = launchApp(fixture: "empty")
        startNew(app, "New Estimate")
        element(app, "add-line").tap()
        XCTAssertTrue(element(app, "line-description").hasFocus())
        let keyboard = app.keyboards.firstMatch
        XCTAssertTrue(keyboard.appears())
        let window = app.windows.firstMatch.frame
        let bar = element(app, "bar-next").frame
        XCTAssertLessThanOrEqual(bar.maxY, keyboard.frame.minY + 1, "the bar is under the keyboard")
        for id in ["line-amount", "line-description", "line-done", "line-status"] {
            let frame = element(app, id).frame
            XCTAssertTrue(window.contains(frame), "\(id) is off screen: \(frame)")
            XCTAssertLessThanOrEqual(frame.maxY, bar.minY + 1, "\(id) is under the keyboard bar")
        }
        app.typeText("Stair treads")
        // Next brings each number field into view above the bar, with its own bar.
        for (id, text) in [("line-quantity", "3"), ("line-price", "85")] {
            let field = element(app, id)
            // The first tap after typeText can be dropped (Technical Design 18.5).
            for _ in 0..<3 where !field.hasFocus(timeout: 2) {
                element(app, "bar-next").tap()
            }
            XCTAssertTrue(field.hasFocus())
            app.typeText(text)
            let next = app.descendants(matching: .any).matching(identifier: "bar-next").firstMatch
            let top = (next.exists ? next : element(app, "keyboard-another-line")).frame.minY
            XCTAssertLessThanOrEqual(field.frame.maxY, top - 4, "\(id) is under the keyboard bar")
        }
        XCTAssertTrue(element(app, "keyboard-another-line").exists)
        XCTAssertLessThanOrEqual(element(app, "keyboard-another-line").frame.maxY, keyboard.frame.minY + 1)
        let another = element(app, "keyboard-another-line").frame
        XCTAssertTrue(window.contains(another), "Add Another Line \(another) is outside \(window)")
        // With the keyboard down, the bottom row fits too.
        closeLineSheet(app)
        element(app, "line-1").tap()
        XCTAssertTrue(element(app, "another-line").appears())
        XCTAssertTrue(window.contains(element(app, "another-line").frame))
        XCTAssertGreaterThanOrEqual(element(app, "another-line").frame.height, 44)
    }

    // LINE-07: Add Another Line keeps the sheet open and the category and charge-by.
    func testAnotherLineKeepsCategoryAndChargeBy() {
        let app = launchApp(fixture: "empty")
        startNew(app, "New Estimate")
        element(app, "add-line").tap()
        app.buttons["Materials"].tap()
        app.buttons["Sq Ft"].tap()
        for (index, name) in ["Floor tile", "Wall tile", "Backsplash"].enumerated() {
            type(app, "line-description", name)
            // Fill the line in, then Add Another Line is on the bar whichever field has focus.
            type(app, "line-quantity", "10")
            type(app, "line-price", "6")
            element(app, "line-description").tap()
            XCTAssertTrue(element(app, "keyboard-another-line").appears())
            element(app, "keyboard-another-line").tap()
            XCTAssertTrue(shows(app, "Line \(index + 2)"))
        }
        type(app, "line-description", "Trim")
        type(app, "line-quantity", "12")
        type(app, "line-price", "4")
        closeLineSheet(app)
        XCTAssertTrue(element(app, "line-4").hasLabel("Trim, Materials · 12 sq ft × $4.00, $48.00"))
        XCTAssertTrue(element(app, "line-1").hasLabel("Floor tile, Materials · 10 sq ft × $6.00, $60.00"))
    }

    // NEW-03
    func testNewDocumentLeftUntouchedCreatesNothing() {
        let app = launchApp(fixture: "empty")
        startNew(app, "New Invoice")
        app.navigationBars["New Invoice"].buttons.firstMatch.tap()
        XCTAssertTrue(app.buttons["View Sample Invoice"].appears())
        XCTAssertFalse(element(app, "row-draft-No customer yet").exists)
    }

    // EDIT-03: past customers only, with Choose from Contacts as a button in the field.
    func testCustomerSuggestionFillsTheName() {
        let app = launchApp(fixture: "documents")
        startNew(app, "New Estimate")
        type(app, "customer-name", "Ros")
        XCTAssertTrue(element(app, "choose-contact").hasLabel("Choose from Contacts"))
        let suggestion = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Rosa Kettering")).firstMatch
        XCTAssertTrue(suggestion.appears())
        // Each past customer is its own bubble.
        XCTAssertEqual(suggestion.identifier, "customer-suggestion")
        suggestion.tap()
        XCTAssertEqual(element(app, "customer-name").value as? String, "Rosa Kettering")
        XCTAssertFalse(element(app, "choose-contact").exists)
    }

    // EDIT-03: the Contacts button shows only while the name has focus.
    func testContactsButtonOnlyWhileTyping() {
        let app = launchApp(fixture: "empty")
        startNew(app, "New Estimate")
        XCTAssertFalse(element(app, "choose-contact").exists)
        element(app, "customer-name").tap()
        XCTAssertTrue(element(app, "choose-contact").appears())
        element(app, "keyboard-done").tap()
        XCTAssertTrue(element(app, "choose-contact").waitForNonExistence(timeout: 5))
    }

    // EDIT-02, EDIT-03: no bar over the keyboard; the top bar's checkmark shows while a page field
    // has the cursor, and return on the customer name ends editing and keeps the name.
    func testCustomerNameReturnEndsEditing() {
        let app = launchApp(fixture: "empty")
        startNew(app, "New Estimate")
        XCTAssertFalse(element(app, "keyboard-done").exists)
        type(app, "customer-name", "Rosa Kettering")
        XCTAssertTrue(element(app, "keyboard-done").appears())
        XCTAssertTrue(app.navigationBars.buttons["keyboard-done"].exists, "the checkmark is not in the top bar")
        XCTAssertFalse(app.toolbars.buttons["Done"].exists, "a Done bar sits over the keyboard")
        app.typeText("\n")
        XCTAssertTrue(element(app, "keyboard-done").waitForNonExistence(timeout: 5))
        XCTAssertEqual(element(app, "customer-name").value as? String, "Rosa Kettering")
    }

    // EDIT-12: return in Notes starts a new line; the checkmark or a tap on the page ends editing.
    func testNotesKeepTheirLinesAndEndWithTheCheckmarkOrAPageTap() {
        let app = launchApp(fixture: "empty")
        startNew(app, "New Estimate")
        let notes = element(app, "notes")
        type(app, "notes", "Use the side entrance.\nGate code is on the invoice.")
        XCTAssertTrue(notes.hasFocus())
        element(app, "keyboard-done").tap()
        XCTAssertTrue(element(app, "keyboard-done").waitForNonExistence(timeout: 5))
        XCTAssertEqual(notes.value as? String, "Use the side entrance.\nGate code is on the invoice.")

        // Ending with a tap on the page instead. The tap that focuses the field may put the cursor
        // anywhere in the text, so only the lines themselves are checked.
        type(app, "notes", "Park on the street.\n")
        XCTAssertTrue(element(app, "keyboard-done").appears())
        element(app, "table-header").tap()
        XCTAssertTrue(element(app, "keyboard-done").waitForNonExistence(timeout: 5))
        let lines = (notes.value as? String ?? "").split(separator: "\n").map(String.init)
        XCTAssertEqual(
            Set(lines), ["Use the side entrance.", "Gate code is on the invoice.", "Park on the street."], "\(lines)")
    }

    // EDIT-04: the phone pad has no return key; the checkmark ends editing.
    func testPhoneEndsWithTheCheckmark() {
        let app = launchApp(fixture: "empty")
        startNew(app, "New Estimate")
        element(app, "job-details").tap()
        type(app, "field-phone", "5155550142")
        XCTAssertTrue(element(app, "keyboard-done").appears())
        element(app, "keyboard-done").tap()
        XCTAssertTrue(element(app, "keyboard-done").waitForNonExistence(timeout: 5))
        XCTAssertFalse(element(app, "field-phone").hasFocus(timeout: 1))
        XCTAssertEqual(element(app, "field-phone").value as? String, "(515) 555-0142")
    }

    // EDIT-06: the company name and details run the full width of the page under the logo row.
    func testLongCompanyDetailsUseTheFullWidth() {
        let app = XCUIApplication()
        app.launchArguments = ["-fixture", "empty", "-profile", "long"]
        app.launch()
        startNew(app, "New Estimate")
        let header = element(app, "company-header")
        XCTAssertTrue(header.appears())
        let page = element(app, "table-header").frame
        XCTAssertGreaterThan(header.frame.width, page.width * 0.8)
        XCTAssertTrue(header.label.contains("Brindle Falls Woodworks and Stair Restoration"))
        // The document block still sits beside the logo, not under the name.
        XCTAssertTrue(app.staticTexts["Estimate"].firstMatch.frame.minY < header.frame.minY + 40)
    }

    // EDIT-07, EDIT-08: each line is a rounded row that still opens, swipes to Delete and drags.
    func testRoundedRowsOpenSwipeAndDrag() {
        let app = launchApp(fixture: "documents")
        openDraft(app, "José Ortega")
        let row = element(app, "line-1")
        XCTAssertTrue(row.appears())
        row.tap()
        XCTAssertTrue(element(app, "line-amount").appears())
        closeLineSheet(app)
        row.swipeLeft()
        XCTAssertTrue(app.buttons["Delete"].firstMatch.appears())
        element(app, "table-header").tap()
        XCTAssertTrue(element(app, "line-1").appears())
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
        XCTAssertTrue(element(app, "job-details").hasLabel("Job Details"))
        XCTAssertEqual(element(app, "job-details").value as? String, "Collapsed")
        element(app, "job-details").tap()
        XCTAssertEqual(element(app, "field-phone").value as? String, "(515) 555-0163")
    }

    // EDIT-04: Add Job Details opens the box; Hide closes it.
    func testAddJobDetailsAndHide() {
        let app = launchApp(fixture: "empty")
        startNew(app, "New Estimate")
        let row = element(app, "job-details")
        XCTAssertTrue(row.hasLabel("Job Details"))
        XCTAssertEqual(row.value as? String, "Collapsed")
        XCTAssertFalse(element(app, "field-jobName").exists)
        row.tap()
        XCTAssertTrue(element(app, "field-jobName").appears())
        XCTAssertEqual(element(app, "job-details").value as? String, "Expanded")
        element(app, "job-details").tap()
        XCTAssertTrue(element(app, "field-jobName").waitForNonExistence(timeout: 5))
        XCTAssertEqual(element(app, "job-details").value as? String, "Collapsed")
    }

    // LINE-08, VAL-04: swiping down keeps what was typed; the note says what is missing.
    func testUnfinishedLineIsNoted() {
        let app = launchApp(fixture: "empty")
        startNew(app, "New Estimate")
        element(app, "add-line").tap()
        type(app, "line-description", "Grout sealing")
        closeLineSheet(app)
        XCTAssertTrue(element(app, "line-1").hasLabel("Grout sealing, Labor, Needs hours and a price"))
        XCTAssertTrue(element(app, "document-total").hasLabel("Estimate total, $0.00"))
    }

    // LINE-08: a new row with nothing typed is gone when the sheet closes.
    func testEmptyNewLineIsNotAdded() {
        let app = launchApp(fixture: "empty")
        startNew(app, "New Estimate")
        element(app, "add-line").tap()
        XCTAssertTrue(element(app, "line-1").appears())
        closeLineSheet(app)
        XCTAssertTrue(shows(app, "No line items yet"))
        XCTAssertFalse(element(app, "line-1").exists)
    }

    // LINE-03: the keypad bar
    func testQuickAmounts() {
        let app = launchApp(fixture: "empty")
        startNew(app, "New Estimate")
        element(app, "add-line").tap()
        // Next, as a person would: on the smallest iPhone the bar covers Hours until then.
        XCTAssertTrue(element(app, "line-description").hasFocus())
        element(app, "bar-next").tap()
        XCTAssertTrue(element(app, "line-quantity").hasFocus())
        element(app, "line-quantity").typeText("2")
        app.buttons["Add half an hour"].tap()
        XCTAssertEqual(element(app, "line-quantity").value as? String, "2.5")
        // Only in the quantity field. Under a loaded full run a tap can be dropped; a person
        // would tap Next again.
        for _ in 0..<3 where !element(app, "line-price").hasFocus(timeout: 2) {
            element(app, "bar-next").tap()
        }
        // The price field's bar: Next back to the empty description, and no quick amount to tap.
        XCTAssertTrue(element(app, "bar-next").appears())
        XCTAssertFalse(element(app, "keyboard-another-line").exists)
        XCTAssertFalse(app.buttons["Add half an hour"].exists && app.buttons["Add half an hour"].isHittable)
        app.buttons["Flat"].tap()
        XCTAssertFalse(element(app, "line-quantity").exists)
    }

    // LINE-02, A11Y-03: the whole 52 pt box is the target, not only its line of text.
    func testTappingTheEdgeOfAFieldStartsTyping() {
        let app = launchApp(fixture: "empty")
        startNew(app, "New Estimate")
        element(app, "add-line").tap()
        XCTAssertTrue(element(app, "line-description").hasFocus())
        // The top corner of the box, in the padding above and beside the text.
        let price = element(app, "line-price")
        for _ in 0..<3 where !price.hasFocus(timeout: 2) {
            price.coordinate(withNormalizedOffset: CGVector(dx: 0.95, dy: 0.08)).tap()
        }
        XCTAssertTrue(price.hasFocus())
    }

    // VAL-01, SEND-01, SEND-10: unfinished lines do not stop Preview; the strip's Show and
    // Fix Them First open the line, with Job Details closed even if it was left open (EDIT-04);
    // Finalize asks once, before anything else.
    func testUnfinishedLinesPreviewAndFinalize() {
        let app = launchApp(fixture: "empty")
        startNew(app, "New Estimate")
        type(app, "customer-name", "Rosa Kettering")
        element(app, "keyboard-done").tap()
        element(app, "add-line").tap()
        type(app, "line-description", "Cabinet install")
        type(app, "line-price", "80")
        closeLineSheet(app)
        XCTAssertTrue(element(app, "line-1").hasLabel("Cabinet install, Labor · $80.00 per hr, Needs hours"))

        let jobDetails = element(app, "job-details")
        jobDetails.tap()
        XCTAssertEqual(jobDetails.value as? String, "Expanded")
        element(app, "preview-button").tap()
        XCTAssertTrue(app.navigationBars["Preview"].appears())
        XCTAssertTrue(element(app, "unfinished-strip").hasLabel("1 line is unfinished"))
        element(app, "unfinished-show").tap()
        XCTAssertTrue(shows(app, "Line 1"))
        XCTAssertTrue(element(app, "line-amount").exists)
        closeLineSheet(app)
        XCTAssertEqual(jobDetails.value as? String, "Collapsed")

        jobDetails.tap()
        XCTAssertEqual(jobDetails.value as? String, "Expanded")
        element(app, "preview-button").tap()
        element(app, "finalize-button").tap()
        XCTAssertTrue(element(app, "unfinished-question").hasLabel("Finalize EST-0001 with 1 unfinished line?"))
        XCTAssertTrue(element(app, "unfinished-finalize").hasLabel("Finalize"))
        element(app, "unfinished-fix").tap()
        XCTAssertTrue(shows(app, "Line 1"))
        closeLineSheet(app)
        XCTAssertEqual(jobDetails.value as? String, "Collapsed")

        element(app, "preview-button").tap()
        element(app, "finalize-button").tap()
        element(app, "unfinished-finalize").tap()
        XCTAssertTrue(element(app, "finalized-card").appears())
        XCTAssertTrue(element(app, "finalized-card").label.hasPrefix("Finalized as EST-0001."))
    }

    // EDIT-08: a note never stops a row from moving.
    func testRowWithANoteDrags() {
        let app = launchApp(fixture: "empty")
        startNew(app, "New Estimate")
        element(app, "add-line").tap()
        app.buttons["Flat"].tap()
        type(app, "line-description", "Call-out")
        type(app, "line-price", "90")
        XCTAssertTrue(app.buttons["Add Another Line"].firstMatch.appears())
        app.buttons["Add Another Line"].firstMatch.tap()
        type(app, "line-description", "Grout sealing")
        closeLineSheet(app)
        XCTAssertTrue(element(app, "line-2").hasLabel("Grout sealing, Labor · Flat rate, Needs a price"))
        dragSecondLineToTop(app, moving: "Grout sealing, Labor · Flat rate, Needs a price")
    }

    /// Seconds until the row's new-line marker is gone, or nil if it is still there after `limit`.
    private func secondsUntilPlain(_ row: XCUIElement, limit: TimeInterval) -> TimeInterval? {
        let start = Date()
        while Date().timeIntervalSince(start) < limit {
            if (row.value as? String ?? "").isEmpty { return Date().timeIntervalSince(start) }
        }
        return nil
    }

    // EDIT-10: a complete new line starts to fade as the sheet closes, with no hold: it is plain
    // about a second later, not three. The marker lasts a second and a query waits for the app to
    // rest, so the test can't catch it mid-fade; NewLineTintTests holds the timing.
    func testAddedLineFadesAsTheSheetCloses() {
        let app = launchApp(fixture: "empty")
        startNew(app, "New Estimate")
        element(app, "add-line").tap()
        type(app, "line-description", "Cabinet install")
        type(app, "line-quantity", "2")
        type(app, "line-price", "80")
        let amount = element(app, "line-amount")
        let row = element(app, "line-1")
        XCTAssertTrue(amount.hasLabel("$160.00"))
        // A first tap dropped after typing (Technical Design 18.5) is tapped again.
        for _ in 0..<3 where amount.exists {
            element(app, "line-done").tap()
            _ = amount.waitForNonExistence(timeout: 2)
        }
        let plain = secondsUntilPlain(row, limit: 2.5)
        XCTAssertNotNil(plain, "the new line was still marked 2.5 s after the sheet closed")
        XCTAssertTrue(row.hasLabel("Cabinet install, Labor · 2 hr × $80.00, $160.00"))
    }

    // EDIT-10, VAL-04: a line that closes unfinished shows what it needs at once and is never
    // marked as new.
    func testUnfinishedLineIsNeverMarkedNew() {
        let app = launchApp(fixture: "empty")
        startNew(app, "New Estimate")
        element(app, "add-line").tap()
        type(app, "line-description", "Cabinet install")
        let amount = element(app, "line-amount")
        let row = element(app, "line-1")
        for _ in 0..<3 where amount.exists {
            element(app, "line-done").tap()
            _ = amount.waitForNonExistence(timeout: 2)
        }
        for _ in 0..<4 {
            XCTAssertNotEqual(row.value as? String, "Just added", "an unfinished line was marked as new")
        }
        XCTAssertTrue(row.label.contains("Needs hours and a price"), "read: \(row.label)")
    }

    // LINE-14: Done is on the keyboard's bar only once the line is complete: after the quick
    // amounts where there are some, at the far left where there are none. It does what the
    // sheet's checkmark does.
    func testDoneOnTheKeyboardBar() {
        let app = launchApp(fixture: "documents")
        openDraft(app, "José Ortega")
        element(app, "add-line").tap()
        type(app, "line-description", "Stair treads")
        XCTAssertTrue(element(app, "bar-next").appears())
        XCTAssertFalse(element(app, "bar-done").exists, "Done on an unfinished line")
        type(app, "line-price", "80")
        type(app, "line-quantity", "2")
        let done = element(app, "bar-done")
        XCTAssertTrue(done.appears(), "no Done on a complete line")
        XCTAssertEqual(done.label, "Done")
        XCTAssertTrue(element(app, "keyboard-another-line").isHittable)
        // With Hours focused the quick amounts lead, then Done.
        XCTAssertGreaterThan(done.frame.minX, element(app, "quick-one").frame.maxX)
        // In another field the bar holds only Done and Add Another Line: Done at the far left,
        // Add Another Line at the far right.
        element(app, "line-description").tap()
        XCTAssertTrue(done.appears())
        XCTAssertTrue(done.isHittable)
        let another = element(app, "keyboard-another-line")
        XCTAssertLessThan(done.frame.minX, 40)
        XCTAssertGreaterThan(another.frame.minX - done.frame.maxX, 40)
        XCTAssertGreaterThan(another.frame.maxX, app.frame.width - 40)
        XCTAssertGreaterThanOrEqual(done.frame.height, 44)
        let amount = element(app, "line-amount")
        for _ in 0..<3 where amount.exists {
            done.tap()
            _ = amount.waitForNonExistence(timeout: 2)
        }
        XCTAssertFalse(amount.exists, "Done did not close the line")
        XCTAssertFalse(app.keyboards.firstMatch.exists, "Done left the keyboard up")
        XCTAssertTrue(shows(app, "Stair treads, Labor · 2 hr × $80.00, $160.00"), "the line was not kept")
    }

    // LINE-03: Materials and Other lines charged by a count get +½ and +1, never +¼; Flat gets none.
    func testQuickAmountsOnMaterialsAndOther() {
        let app = launchApp(fixture: "empty")
        startNew(app, "New Estimate")
        element(app, "add-line").tap()
        for category in ["Materials", "Other"] {
            app.buttons[category].tap()
            app.buttons["Each"].tap()
            type(app, "line-quantity", "2")
            for (id, spoken) in [("quick-half", "Add a half"), ("quick-one", "Add one")] {
                let button = element(app, id)
                XCTAssertTrue(button.appears(), "\(id) is missing on \(category)")
                XCTAssertEqual(button.label, spoken)
                XCTAssertGreaterThanOrEqual(button.frame.height, 44)
            }
            XCTAssertFalse(element(app, "quick-quarter").exists, "+¼ on \(category)")
            element(app, "quick-half").tap()
            element(app, "quick-one").tap()
            XCTAssertEqual(element(app, "line-quantity").value as? String, "3.5")
            element(app, "line-quantity").typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: 3))
        }
        app.buttons["Flat"].tap()
        type(app, "line-description", "Delivery")
        XCTAssertFalse(element(app, "quick-half").exists, "a quick amount on a Flat line")
        XCTAssertFalse(element(app, "quick-one").exists, "a quick amount on a Flat line")
    }

    // LINE-08: one swipe down closes the sheet with the keyboard up, wherever it starts on the sheet.
    func testOneSwipeClosesTheLineSheetWithTheKeyboardUp() {
        for start in ["Sheet Grabber", "line-amount", "Labor"] {
            let app = launchApp(fixture: "empty")
            startNew(app, "New Estimate")
            element(app, "add-line").tap()
            type(app, "line-description", "Cabinet install")
            XCTAssertTrue(app.keyboards.firstMatch.exists)
            let amount = element(app, "line-amount")
            let from = start == "line-amount" ? CGVector(dx: 0.5, dy: -0.4) : CGVector(dx: 0.5, dy: 0.5)
            // Two tries: under the load of the full run a synthesized swipe is now and then read as a
            // tap. A start that cannot close the sheet (as a pinned header could not) fails both.
            for _ in 0..<2 where amount.exists {
                element(app, start).coordinate(withNormalizedOffset: from)
                    .press(
                        forDuration: 0.05,
                        thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 1.0)),
                        withVelocity: .fast, thenHoldForDuration: 0)
                _ = amount.waitForNonExistence(timeout: 3)
            }
            XCTAssertFalse(amount.exists, "A swipe from \(start) did not close the sheet")
            app.terminate()
        }
    }

    // EDIT-08, LINE-05, LINE-09, LINE-13
    func testDuplicateAndDeleteWithUndo() {
        let app = launchApp(fixture: "documents")
        openDraft(app, "José Ortega")
        XCTAssertTrue(element(app, "document-total").hasLabel("Estimate total, $2,950.00"))

        element(app, "line-1").tap()
        XCTAssertTrue(element(app, "line-amount").hasLabel("$2,950.00"))
        // The only line: the total would repeat the amount (LINE-02).
        XCTAssertFalse(element(app, "line-document-total").exists)
        app.buttons["Duplicate"].tap()
        XCTAssertTrue(shows(app, "Line 2"))
        XCTAssertTrue(element(app, "document-total").hasLabel("Estimate total, $5,900.00"))
        XCTAssertTrue(element(app, "line-document-total").hasLabel("Estimate total $5,900.00"))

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
        XCTAssertTrue(documentsBar(app).appears())
        XCTAssertTrue(shows(app, "Draft deleted"))
        XCTAssertFalse(element(app, "row-draft-José Ortega").exists)
        app.buttons["Undo"].tap()
        XCTAssertTrue(element(app, "row-draft-José Ortega").appears())
        XCTAssertTrue(documentsBar(app).exists)
    }

    // EDIT-02: Preview, then Delete Draft in a section of its own, and nothing else.
    func testPreviewFromTheMoreMenu() {
        let app = launchApp(fixture: "documents")
        openDraft(app, "José Ortega")
        app.navigationBars["Estimate"].buttons["More"].tap()
        let preview = menuPreview(app)
        XCTAssertTrue(app.buttons["Delete Draft"].appears())
        XCTAssertLessThan(preview.frame.maxY, app.buttons["Delete Draft"].frame.minY)
        for other in ["Finalize", "Duplicate as New Estimate", "Print", "Save to Files", "Share"] {
            XCTAssertFalse(app.buttons[other].exists, "\(other) is offered")
        }
        preview.tap()
        XCTAssertTrue(app.navigationBars["Preview"].appears())
        element(app, "preview-more").tap()
        XCTAssertTrue(app.buttons["Delete Draft"].appears())
        XCTAssertFalse(app.buttons["Save to Files"].exists)
    }

    // VAL-01, VAL-02: the menu's Preview does what the button does, with no line and with one too large.
    func testPreviewFromTheMoreMenuFollowsTheButton() {
        let app = launchApp(fixture: "empty")
        startNew(app, "New Estimate")
        app.navigationBars["New Estimate"].buttons["More"].tap()
        XCTAssertFalse(menuPreview(app).isEnabled)
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.6)).tap()
        XCTAssertTrue(app.buttons["Delete Draft"].waitForNonExistence(timeout: 5))

        element(app, "add-line").tap()
        type(app, "line-description", "Call-out")
        type(app, "line-quantity", "999999")
        type(app, "line-price", "99999")
        closeLineSheet(app)
        app.navigationBars.firstMatch.buttons["More"].tap()
        menuPreview(app).tap()
        XCTAssertTrue(element(app, "line-amount").appears(), "The line too large was not opened")
        XCTAssertFalse(app.navigationBars["Preview"].exists)
    }

    private func menuPreview(_ app: XCUIApplication) -> XCUIElement {
        let matches = app.buttons.matching(
            NSPredicate(format: "label == %@ AND identifier != %@", "Preview", "preview-button"))
        XCTAssertTrue(matches.firstMatch.appears())
        return matches.firstMatch
    }

    // SEND-12: no words about zooming; a double-tap goes to actual size and back to fit.
    func testDoubleTapZoomsThePreview() {
        let app = launchApp(fixture: "documents")
        openDraft(app, "José Ortega")
        element(app, "preview-button").tap()
        let page = element(app, "preview-page")
        XCTAssertTrue(page.appears())
        XCTAssertFalse(
            app.descendants(matching: .any).matching(NSPredicate(format: "label == %@", "Pinch to zoom")).firstMatch
                .exists)
        let fit = page.value as? String
        XCTAssertNotEqual(fit, "100%")
        let line = app.coordinate(withNormalizedOffset: CGVector(dx: 0.3, dy: 0.45))
        line.doubleTap()
        XCTAssertTrue(hasValue(page, "100%"), "It reads \(page.value ?? "nothing")")
        line.doubleTap()
        XCTAssertTrue(hasValue(page, fit ?? ""), "It reads \(page.value ?? "nothing")")
        page.pinch(withScale: 12, velocity: 8)
        let percent = Int((page.value as? String ?? "").filter(\.isNumber)) ?? 0
        XCTAssertGreaterThan(percent, 100)
        XCTAssertLessThanOrEqual(percent, 400)
    }

    // SEND-12: on its side the page fits at actual size and is taller than the screen: a drag on it
    // moves the screen, and a double-tap goes to twice actual size and back.
    func testPreviewOnItsSideScrollsAndZooms() {
        XCUIDevice.shared.orientation = .landscapeLeft
        // A failed check stops the test without running a defer, and would leave the next one sideways.
        addTeardownBlock { @MainActor in XCUIDevice.shared.orientation = .portrait }
        let app = launchApp(fixture: "documents")
        openDraft(app, "José Ortega")
        element(app, "preview-button").tap()
        let page = element(app, "preview-page")
        XCTAssertTrue(hasValue(page, "100%"), "It reads \(page.value ?? "nothing")")
        // A swipe while Preview is still sliding in is lost.
        XCTAssertTrue(element(app, "preview-button").waitForNonExistence(timeout: 5))
        let paper = app.staticTexts["Classic · Letter"]
        let top = paper.frame.minY
        // On so short a screen a swipe of the whole app starts on the Finalize bar, not the page.
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.7)).press(
            forDuration: 0.05, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.35)))
        XCTAssertTrue(!paper.exists || paper.frame.minY < top, "Dragging the page did not move the screen")
        let middle = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
        middle.doubleTap()
        XCTAssertTrue(hasValue(page, "200%"), "It reads \(page.value ?? "nothing")")
        middle.doubleTap()
        XCTAssertTrue(hasValue(page, "100%"), "It reads \(page.value ?? "nothing")")
    }

    private func hasValue(_ element: XCUIElement, _ value: String) -> Bool {
        let reads = XCTNSPredicateExpectation(predicate: NSPredicate(format: "value == %@", value), object: element)
        return XCTWaiter().wait(for: [reads], timeout: 5) == .completed
    }

    // EDIT-16: domain buttons over the keyboard on Customer Email until an @ is typed, and the
    // domain of a customer email on another document comes first.
    func testEmailDomainButtons() {
        let app = launchApp(fixture: "empty")
        startNew(app, "New Estimate")
        element(app, "job-details").tap()
        type(app, "field-email", "rosa.k")
        let bar = element(app, "email-domains")
        XCTAssertTrue(bar.appears(), "no domain buttons over the keyboard")
        let buttons = ["gmail.com", "icloud.com", "yahoo.com", "outlook.com"].map { element(app, "domain-\($0)") }
        XCTAssertTrue(buttons.allSatisfy(\.exists))
        XCTAssertEqual(buttons.map(\.frame.minX), buttons.map(\.frame.minX).sorted(), "not in order")
        XCTAssertEqual(
            app.descendants(matching: .any).matching(NSPredicate(format: "identifier BEGINSWITH 'domain-'"))
                .count, 4)
        XCTAssertEqual(buttons[0].label, "Add at gmail.com")
        buttons[0].tap()
        XCTAssertEqual(element(app, "field-email").value as? String, "rosa.k@gmail.com")
        XCTAssertTrue(bar.waitForNonExistence(timeout: 3), "the bar stayed after the @")
        XCTAssertTrue(element(app, "field-email").hasFocus(), "the cursor left the field")

        // Typing the @ by hand hides it too. Then this address's domain is offered on the next document.
        element(app, "keyboard-done").tap()
        app.navigationBars.buttons.firstMatch.tap()
        XCTAssertTrue(documentsBar(app).appears())
        startNew(app, "New Invoice")
        element(app, "job-details").tap()
        type(app, "field-email", "pat")
        XCTAssertTrue(element(app, "domain-gmail.com").appears())
        XCTAssertLessThan(
            element(app, "domain-gmail.com").frame.minX, element(app, "domain-icloud.com").frame.minX)
        element(app, "field-email").typeText("@")
        XCTAssertTrue(bar.waitForNonExistence(timeout: 3), "the bar stayed after typing @")
    }

    // EDIT-16: a domain used on another document is the first button.
    func testEmailDomainFromAnEarlierDocumentComesFirst() {
        let app = launchApp(fixture: "empty")
        startNew(app, "New Estimate")
        type(app, "customer-name", "Rosa Kettering")
        element(app, "job-details").tap()
        type(app, "field-email", "rosa@brindlefalls.example")
        element(app, "keyboard-done").tap()
        app.navigationBars.buttons.firstMatch.tap()
        XCTAssertTrue(documentsBar(app).appears())
        startNew(app, "New Invoice")
        element(app, "job-details").tap()
        type(app, "field-email", "pat")
        let first = element(app, "domain-brindlefalls.example")
        XCTAssertTrue(first.appears(), "the earlier domain is not offered")
        XCTAssertLessThan(first.frame.minX, element(app, "domain-gmail.com").frame.minX)
        XCTAssertFalse(element(app, "domain-outlook.com").exists, "more than four buttons")
    }

    // EDIT-05: the empty Address offers this customer's last address first, before typing.
    func testRecentAddressesBeforeTyping() {
        let app = launchApp(fixture: "documents")
        startNew(app, "New Estimate")
        type(app, "customer-name", "Rosa Kettering")
        element(app, "keyboard-done").tap()
        element(app, "job-details").tap()
        let address = element(app, "field-address")
        XCTAssertTrue(address.appears())
        address.tap()
        let card = element(app, "address-suggestions")
        XCTAssertTrue(card.appears(), "no recent addresses before typing")
        // The heading is spoken, never shown; each address is its own bubble.
        XCTAssertTrue(card.label.hasPrefix("Recent addresses"), card.label)
        XCTAssertFalse(app.staticTexts["Recent"].exists)
        XCTAssertFalse(app.staticTexts["Recent addresses"].exists)
        let first = element(app, "address-suggestion")
        XCTAssertTrue(first.label.contains("803 Sorrel Ct"), first.label)
        XCTAssertTrue(first.label.contains("Rosa Kettering, last job"), first.label)
        XCTAssertTrue(first.label.hasSuffix("from your documents"), first.label)
        let bubbles = app.buttons.matching(identifier: "address-suggestion")
        XCTAssertGreaterThanOrEqual(bubbles.count, 1)
        XCTAssertLessThanOrEqual(bubbles.count, 4)
        // Every bubble is above the keyboard.
        let keyboardTop = app.keyboards.firstMatch.frame.minY
        for index in 0..<bubbles.count {
            XCTAssertLessThanOrEqual(bubbles.element(boundBy: index).frame.maxY, keyboardTop + 1)
        }
        // An empty Address opens on the numbers keyboard (EDIT-05).
        XCTAssertTrue(app.keyboards.keys["8"].exists, "the empty Address did not open on numbers")

        // Typing replaces the list with the typed matches: here none.
        address.typeText("2")
        XCTAssertTrue(
            app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS 'last job'")).firstMatch
                .waitForNonExistence(timeout: 3))

        // Choosing one fills the field.
        address.typeText(XCUIKeyboardKey.delete.rawValue)
        XCTAssertTrue(element(app, "address-suggestion").appears())
        element(app, "address-suggestion").tap()
        XCTAssertEqual(address.value as? String, "803 Sorrel Ct, Brindle Falls")
    }

    // EDIT-05: a first document has no addresses to offer before typing.
    func testNoRecentAddressesOnAFirstDocument() {
        let app = launchApp(fixture: "empty")
        startNew(app, "New Estimate")
        element(app, "job-details").tap()
        element(app, "field-address").tap()
        XCTAssertTrue(app.keyboards.firstMatch.appears())
        XCTAssertFalse(element(app, "address-suggestions").waitForExistence(timeout: 2))
    }

    // LINE-02, LINE-03: the bar's helpers are neutral capsules at least 44 by 44, +½ adds at once,
    // Next is a helper on an unfinished line, and Add Another Line the one action on a complete one.
    func testKeyboardBarHelpers() {
        let app = launchApp(fixture: "empty")
        startNew(app, "New Estimate")
        element(app, "add-line").tap()
        type(app, "line-description", "Stair treads")
        XCTAssertTrue(element(app, "bar-next").appears(), "no Next on an unfinished line")
        XCTAssertEqual(element(app, "bar-next").label, "Next field")
        type(app, "line-quantity", "2")
        let helpers = [
            ("quick-quarter", "Add a quarter hour"), ("quick-half", "Add half an hour"), ("quick-one", "Add one hour"),
        ]
        for (id, spoken) in helpers {
            let button = element(app, id)
            XCTAssertTrue(button.appears(), "\(id) is missing")
            XCTAssertTrue(button.isHittable, "\(id) can't be tapped")
            XCTAssertEqual(button.label, spoken)
            XCTAssertGreaterThanOrEqual(button.frame.width, 44, "\(id) is narrower than 44")
            XCTAssertGreaterThanOrEqual(button.frame.height, 44, "\(id) is shorter than 44")
        }
        element(app, "quick-half").tap()
        XCTAssertEqual(element(app, "line-quantity").value as? String, "2.5")
        type(app, "line-price", "80")
        XCTAssertTrue(element(app, "keyboard-another-line").appears(), "no Add Another Line on a complete line")
        XCTAssertFalse(element(app, "bar-next").exists, "Next and Add Another Line together")
    }

    // EDIT-16: the domain helpers in Customer Email; the fourth is reached by scrolling the row.
    func testEmailDomainsScrollToTheFourth() {
        let app = launchApp(fixture: "empty")
        startNew(app, "New Estimate")
        element(app, "job-details").tap()
        type(app, "field-email", "rosa.k")
        let first = element(app, "domain-gmail.com")
        XCTAssertTrue(first.appears())
        XCTAssertEqual(first.label, "Add at gmail.com")
        XCTAssertGreaterThanOrEqual(first.frame.height, 44)
        // The keyboard's bar gives its buttons no visible frame to swipe on, so the drag is by
        // screen position, from the first domain leftwards.
        let fourth = element(app, "domain-outlook.com")
        let width = app.frame.width
        if fourth.frame.maxX > width {
            let origin = app.coordinate(withNormalizedOffset: .zero)
            let start = origin.withOffset(CGVector(dx: width * 0.8, dy: first.frame.midY))
            let end = origin.withOffset(CGVector(dx: width * 0.1, dy: first.frame.midY))
            start.press(forDuration: 0.05, thenDragTo: end)
        }
        XCTAssertLessThanOrEqual(fourth.frame.maxX, width, "the fourth domain can't be reached")
        fourth.tap()
        XCTAssertEqual(element(app, "field-email").value as? String, "rosa.k@outlook.com")
    }
}
