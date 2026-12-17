import XCTest

/// The list's requirement scenarios on the golden-screen fixture, dated December 12, 2026.
@MainActor
final class DocumentListTests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    /// True once anything on screen reads exactly this.
    private func shows(_ app: XCUIApplication, _ label: String) -> Bool {
        app.descendants(matching: .any).matching(NSPredicate(format: "label == %@", label)).firstMatch.appears()
    }

    private func owedCount(_ app: XCUIApplication) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: "owed-count").firstMatch
    }

    private func row(_ app: XCUIApplication, _ number: String) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: "row-\(number)").firstMatch
    }

    // LIST-01, LIST-02, LIST-04, LIST-06
    func testListShowsOwedTotalAndRows() {
        let app = launchApp(fixture: "documents")
        XCTAssertTrue(shows(app, "$1,460.00"))
        XCTAssertTrue(owedCount(app).hasLabel("2 unpaid invoices · 1 overdue"))
        XCTAssertTrue(app.buttons["New"].exists)

        let invoice = row(app, "INV-0042")
        XCTAssertTrue(invoice.appears())
        XCTAssertTrue(
            invoice.hasLabel("INV-0042, Rosa Kettering, Back stair repair, $820.00, Unpaid, due December 18, 2026"))
        XCTAssertTrue(
            row(app, "draft-José Ortega").hasLabel(
                "Estimate draft, José Ortega, Bathroom tile, $2,950.00, Draft, edited Today"))
    }

    // LIST-05, LIST-06
    func testMarkPaid() {
        let app = launchApp(fixture: "documents")
        let invoice = row(app, "INV-0042")
        XCTAssertTrue(invoice.appears())
        invoice.press(forDuration: 1.2)
        app.buttons["Mark Paid"].tap()

        XCTAssertTrue(shows(app, "INV-0042 marked paid"))
        XCTAssertTrue(shows(app, "$640.00"))
        XCTAssertTrue(owedCount(app).hasLabel("1 unpaid invoice · 1 overdue"))
        XCTAssertTrue(
            invoice.hasLabel("INV-0042, Rosa Kettering, Back stair repair, $820.00, Paid"))
        // LIST-09: the invoice the user just acted on is at the top.
        XCTAssertLessThan(invoice.frame.minY, row(app, "draft-José Ortega").frame.minY)
    }

    // LIST-05, LIST-09: Undo restores the status, the total and the row's place. The message
    // stays about five seconds, so the test goes straight to Undo.
    func testUndoAfterMarkPaid() {
        let app = launchApp(fixture: "documents")
        let invoice = row(app, "INV-0042")
        XCTAssertTrue(invoice.appears())
        invoice.press(forDuration: 1.2)
        app.buttons["Mark Paid"].tap()
        XCTAssertTrue(app.buttons["Undo"].appears(4))
        app.buttons["Undo"].tap()

        XCTAssertTrue(shows(app, "$1,460.00"))
        XCTAssertTrue(
            invoice.hasLabel("INV-0042, Rosa Kettering, Back stair repair, $820.00, Unpaid, due December 18, 2026"))
        XCTAssertGreaterThan(invoice.frame.minY, row(app, "draft-José Ortega").frame.minY)
    }

    // LIST-05: a paid invoice goes back to Overdue from its due date, with no question.
    func testMarkUnpaidWorksOutOverdue() {
        let app = launchApp(fixture: "documents")
        let invoice = row(app, "INV-0041")
        XCTAssertTrue(invoice.appears())
        invoice.press(forDuration: 1.2)
        app.buttons["Mark Unpaid"].tap()

        XCTAssertTrue(shows(app, "INV-0041 marked unpaid"))
        XCTAssertTrue(shows(app, "$2,725.50"))
        XCTAssertTrue(invoice.hasLabel("INV-0041, Hollis Property, Unit 3B drywall, $1,265.50, Overdue by 7 days"))
    }

    // LIFE-03
    func testMarkAcceptedThenUndo() {
        let app = launchApp(fixture: "documents")
        let estimate = row(app, "EST-0018")
        XCTAssertTrue(estimate.appears())
        estimate.press(forDuration: 1.2)
        XCTAssertFalse(app.buttons["Mark Paid"].exists)
        app.buttons["Mark Accepted"].tap()
        XCTAssertTrue(shows(app, "EST-0018 marked accepted"))
        app.buttons["Undo"].tap()
        XCTAssertTrue(
            estimate.hasLabel(
                "EST-0018, Dana Whitfield, Back deck rebuild, $4,310.00, Open, valid until December 31, 2026"))
    }

    // LIST-07
    func testFilters() {
        let app = launchApp(fixture: "documents")
        XCTAssertTrue(row(app, "INV-0042").appears())

        app.buttons["Estimates"].tap()
        XCTAssertTrue(row(app, "EST-0018").appears())
        XCTAssertTrue(row(app, "INV-0042").waitForNonExistence(timeout: 5))
        // An estimate draft shows under Estimates as well as under Drafts (LIST-07).
        XCTAssertTrue(row(app, "draft-José Ortega").appears())

        app.buttons["Invoices"].tap()
        XCTAssertTrue(row(app, "INV-0042").appears())
        XCTAssertTrue(row(app, "EST-0018").waitForNonExistence(timeout: 5))
        XCTAssertTrue(row(app, "draft-José Ortega").waitForNonExistence(timeout: 5))

        app.buttons["Drafts"].tap()
        XCTAssertTrue(row(app, "draft-José Ortega").appears())
        XCTAssertTrue(row(app, "INV-0042").waitForNonExistence(timeout: 5))
        XCTAssertFalse(app.staticTexts["Drafts get a number when you finalize them."].exists)
    }

    // LIST-06
    func testOwedViewShowsOnlyUnpaidOldestDueFirst() {
        let app = launchApp(fixture: "documents")
        XCTAssertTrue(shows(app, "$1,460.00"))
        app.staticTexts["$1,460.00"].tap()

        XCTAssertTrue(shows(app, "Showing 2 unpaid"))
        let overdue = row(app, "INV-0039")
        let unpaid = row(app, "INV-0042")
        XCTAssertTrue(overdue.exists && unpaid.exists)
        XCTAssertLessThan(overdue.frame.minY, unpaid.frame.minY)
        XCTAssertTrue(row(app, "INV-0041").waitForNonExistence(timeout: 5))

        app.buttons["Show All"].tap()
        XCTAssertTrue(row(app, "INV-0041").appears())
    }

    // LIST-06, MONEY-03: currencies are kept apart and never converted.
    func testTwoCurrenciesOwed() {
        let app = launchApp(fixture: "currencies")
        XCTAssertTrue(shows(app, "$1,460.00"))
        app.buttons["+1 Currency"].tap()
        XCTAssertTrue(shows(app, "MX$12,500.00, 1 unpaid invoice"))
        XCTAssertTrue(app.buttons["Show Less"].exists)
    }

    // LIST-08
    func testSearch() {
        let app = launchApp(fixture: "documents")
        let field = app.searchFields.firstMatch
        XCTAssertTrue(field.appears())
        field.tap()
        field.typeText("jose")
        XCTAssertTrue(row(app, "draft-José Ortega").appears())
        XCTAssertTrue(row(app, "INV-0042").waitForNonExistence(timeout: 5))

        field.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: 4))
        field.typeText("screws")
        XCTAssertTrue(
            row(app, "INV-0042").hasLabel(
                "INV-0042, Rosa Kettering, Back stair repair, $820.00, Line: Exterior screws and hardware"))
        XCTAssertTrue(row(app, "EST-0017").exists)

        field.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: 6))
        field.typeText("zzz")
        XCTAssertTrue(shows(app, "No documents match \"zzz\""))
    }

    /// Down the list past the header, in one swipe.
    private func scrollDown(_ app: XCUIApplication) {
        app.swipeUp(velocity: .default)
    }

    /// Back up a little, slowly, the way someone starts to look for the top.
    private func scrollBackUp(_ app: XCUIApplication) {
        let start = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.45))
        let end = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.6))
        start.press(forDuration: 0.05, thenDragTo: end, withVelocity: .slow, thenHoldForDuration: 0.2)
    }

    // LIST-13: no bubble going down or at the top; scrolling back up brings it above Search and
    // New; a tap takes the list to its top and changes nothing else.
    func testTopBubbleReturnsToTheTopOfTheList() {
        let app = launchApp(fixture: "documents")
        let top = app.buttons["list-top-button"]
        let gear = app.buttons["settings-button"]
        XCTAssertTrue(gear.appears())
        XCTAssertFalse(top.exists)

        app.buttons["Invoices"].tap()
        XCTAssertTrue(row(app, "INV-0042").appears())
        app.buttons["All"].tap()
        scrollDown(app)
        XCTAssertTrue(gear.waitForNonExistence(timeout: 5))
        XCTAssertFalse(top.exists)

        scrollBackUp(app)
        XCTAssertTrue(top.appears(2))
        XCTAssertTrue(top.isHittable)
        XCTAssertEqual(top.label, "Scroll to top")
        XCTAssertGreaterThan(top.frame.minY, app.frame.height * 0.7)
        XCTAssertLessThan(top.frame.maxY, app.searchFields.firstMatch.frame.minY)

        top.tap()
        XCTAssertTrue(top.waitForNonExistence(timeout: 5))
        XCTAssertTrue(gear.appears())
        XCTAssertTrue(app.staticTexts["owed-total"].isHittable)
        // Only the scroll changed.
        XCTAssertTrue(app.buttons["All"].isSelected)
        XCTAssertFalse(top.exists)
    }

    // LIST-13: partway down, short of the end, starting back up brings the bubble; reaching the
    // end and bouncing back on its own does not.
    func testTopBubbleMidListAndNotOnTheBounce() {
        let app = launchApp(fixture: "documents")
        let top = app.buttons["list-top-button"]
        XCTAssertTrue(app.buttons["settings-button"].appears())
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.75)).press(
            forDuration: 0.05, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.4)),
            withVelocity: .slow, thenHoldForDuration: 0.3)
        XCTAssertFalse(top.exists)
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.45)).press(
            forDuration: 0.05, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)),
            withVelocity: .slow, thenHoldForDuration: 0.2)
        XCTAssertTrue(top.appears(2))

        // Wait it out, then run into the end of the list.
        XCTAssertTrue(top.waitForNonExistence(timeout: 5))
        app.swipeUp(velocity: .fast)
        app.swipeUp(velocity: .fast)
        XCTAssertFalse(top.waitForExistence(timeout: 1.5))
    }

    // LIST-13: scrolling down again, or resting about 3 seconds, sends the bubble away.
    func testTopBubbleGoesOnScrollDownAndRest() {
        let app = launchApp(fixture: "documents")
        let top = app.buttons["list-top-button"]
        XCTAssertTrue(app.buttons["settings-button"].appears())
        scrollDown(app)
        scrollBackUp(app)
        XCTAssertTrue(top.appears(2))
        let start = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.6))
        start.press(
            forDuration: 0.05, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.45)),
            withVelocity: .slow, thenHoldForDuration: 0.2)
        XCTAssertTrue(top.waitForNonExistence(timeout: 2))

        scrollBackUp(app)
        XCTAssertTrue(top.appears(2))
        XCTAssertTrue(top.waitForNonExistence(timeout: 5))
    }

    // LIST-13: while an Undo message shows, the bubble does not.
    func testTopBubbleGivesWayToTheUndoMessage() {
        let app = launchApp(fixture: "documents")
        let invoice = row(app, "INV-0042")
        XCTAssertTrue(invoice.appears())
        invoice.press(forDuration: 1.2)
        app.buttons["Mark Paid"].tap()
        XCTAssertTrue(app.buttons["Undo"].appears(4))
        scrollDown(app)
        scrollBackUp(app)
        XCTAssertTrue(app.buttons["Undo"].exists)
        XCTAssertFalse(app.buttons["list-top-button"].exists)
    }

    // LIST-13: the bubble is the Documents list's own; Settings, pushed over it, has none.
    func testTopBubbleOnlyOnTheList() {
        let app = launchApp(fixture: "documents")
        let top = app.buttons["list-top-button"]
        XCTAssertTrue(app.buttons["settings-button"].appears())
        app.buttons["settings-button"].tap()
        XCTAssertTrue(app.navigationBars["Settings"].appears())
        app.swipeUp()
        scrollBackUp(app)
        XCTAssertFalse(top.waitForExistence(timeout: 1))
    }

    // LIST-11
    func testEmptyStatesOnEachFilter() {
        let app = launchApp(fixture: "empty")
        app.buttons["Estimates"].tap()
        XCTAssertTrue(shows(app, "No estimates yet"))
        XCTAssertTrue(shows(app, "Estimates appear here."))
        XCTAssertTrue(app.buttons["empty-new-estimate"].hasLabel("New Estimate"))
        XCTAssertTrue(app.buttons["View Sample Estimate"].exists)

        app.buttons["Invoices"].tap()
        XCTAssertTrue(shows(app, "Invoices appear here."))
        XCTAssertTrue(app.buttons["empty-new-invoice"].hasLabel("New Invoice"))
        // SAMPLE-01: the same job as an invoice.
        app.buttons["View Sample Invoice"].tap()
        XCTAssertTrue(app.navigationBars["Sample Invoice"].appears())
        XCTAssertTrue(app.staticTexts["sample-total"].hasLabel("$820.00"))
        XCTAssertTrue(app.buttons["Start Your First Invoice"].exists)
        app.buttons["Done"].tap()

        app.buttons["Drafts"].tap()
        XCTAssertTrue(shows(app, "No drafts"))
        XCTAssertTrue(app.buttons["New Estimate"].exists && app.buttons["New Invoice"].exists)
        XCTAssertFalse(app.buttons["View Sample Estimate"].exists)
        XCTAssertFalse(app.buttons["View Sample Invoice"].exists)

        app.buttons["Invoices"].tap()
        app.buttons["empty-new-invoice"].tap()
        XCTAssertTrue(app.navigationBars["New Invoice"].appears())
    }

    // LIST-11, SAMPLE-01
    func testFirstLaunchAndSampleInvoice() {
        let app = launchApp(fixture: "empty")
        XCTAssertTrue(shows(app, "No documents yet"))
        XCTAssertTrue(shows(app, "$0.00"))
        XCTAssertTrue(owedCount(app).hasLabel("No invoices yet"))
        XCTAssertTrue(app.buttons["New Estimate"].exists && app.buttons["New Invoice"].exists)

        XCTAssertFalse(app.buttons["View Sample Estimate"].exists)
        app.buttons["View Sample Invoice"].tap()
        XCTAssertTrue(app.navigationBars["Sample Invoice"].appears())
        XCTAssertTrue(app.staticTexts["sample-total"].hasLabel("$820.00"))
        XCTAssertTrue(app.descendants(matching: .any).matching(identifier: "sample-page").firstMatch.exists)
        XCTAssertTrue(app.buttons["Start Your First Invoice"].exists)
        app.buttons["Done"].tap()
        // The sample never joins the list.
        XCTAssertTrue(shows(app, "No documents yet"))
        // Its button starts a new invoice.
        app.buttons["View Sample Invoice"].tap()
        app.buttons["Start Your First Invoice"].tap()
        XCTAssertTrue(app.navigationBars["New Invoice"].appears())
    }

    // SEND-12, PDF-11: a finished document opens as its page.
    func testOpeningADocumentShowsItsPage() {
        let app = launchApp(fixture: "documents")
        let invoice = row(app, "INV-0041")
        XCTAssertTrue(invoice.appears())
        invoice.tap()
        XCTAssertTrue(
            app.descendants(matching: .any).matching(identifier: "issued-status").firstMatch.hasLabel(
                "Paid · Dec 1, 2026 · Was due Dec 5"))
        XCTAssertTrue(app.descendants(matching: .any).matching(identifier: "document-page").firstMatch.appears())
    }

    // NEW-01
    func testNewSheetOffersThreeChoicesAndCancelCreatesNothing() {
        let app = launchApp(fixture: "empty")
        app.buttons["New"].tap()
        XCTAssertTrue(shows(app, "Price a job before you start."))
        XCTAssertTrue(shows(app, "Bill for work you've done."))
        XCTAssertTrue(shows(app, "Copy an estimate's lines into a new invoice."))
        app.buttons["Cancel"].tap()
        XCTAssertTrue(shows(app, "No documents yet"))
    }

    private func openPicker(_ app: XCUIApplication, title: String = "Choose an Estimate") {
        app.buttons["New"].firstMatch.tap()
        app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH %@", "Invoice from a")).firstMatch.tap()
        XCTAssertTrue(app.navigationBars[title].appears())
    }

    /// The list under the sheet has rows of the same name; only the picker's are buttons.
    private func pickerRow(_ app: XCUIApplication, _ number: String) -> XCUIElement {
        app.buttons.matching(identifier: "row-\(number)").firstMatch
    }

    /// XCTest's own tap on a picker row does not reach its button; a tap at the row's middle does.
    private func tapMiddle(_ app: XCUIApplication, _ element: XCUIElement) {
        let frame = element.frame
        app.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: frame.midX, dy: frame.midY)).tap()
    }

    // NEW-04: an invoiced estimate waits behind Already Invoiced, which starts closed every time.
    func testEstimatePickerAsksWhenAlreadyInvoiced() {
        let app = launchApp(fixture: "documents")
        openPicker(app)
        XCTAssertTrue(pickerRow(app, "EST-0018").appears())
        XCTAssertFalse(pickerRow(app, "EST-0017").exists)

        let invoiced = app.buttons["picker-already-invoiced"]
        XCTAssertTrue(invoiced.hasLabel("Already Invoiced, 1"))
        invoiced.tap()
        let estimate = pickerRow(app, "EST-0017")
        XCTAssertTrue(estimate.hasLabel("EST-0017, Rosa Kettering, Back stair repair, $820.00, Accepted, INV-0042"))
        invoiced.tap()
        XCTAssertFalse(estimate.waitForExistence(timeout: 2))
        invoiced.tap()
        tapMiddle(app, estimate)
        XCTAssertTrue(shows(app, "EST-0017 already has INV-0042"))
        XCTAssertTrue(
            shows(
                app,
                "INV-0042 is Unpaid, $820.00. Another invoice would bill Rosa Kettering a second time for this job."))
        XCTAssertTrue(app.buttons["Open INV-0042"].exists)
        XCTAssertTrue(app.buttons["Start Another Invoice"].exists)
        app.buttons["Cancel"].firstMatch.tap()

        app.navigationBars["Choose an Estimate"].buttons["Cancel"].tap()
        openPicker(app)
        XCTAssertTrue(app.buttons["picker-already-invoiced"].appears())
        XCTAssertFalse(pickerRow(app, "EST-0017").exists)
    }

    // NEW-04: an estimate whose invoice is a draft stays in the main list and reopens that draft.
    func testEstimatePickerReopensAnInvoiceDraft() {
        let app = launchApp(fixture: "documents")
        openPicker(app)
        tapMiddle(app, pickerRow(app, "EST-0018"))
        XCTAssertTrue(app.navigationBars["Invoice"].appears())
        app.navigationBars.firstMatch.buttons.firstMatch.tap()

        openPicker(app)
        let estimate = pickerRow(app, "EST-0018")
        XCTAssertTrue(estimate.hasLabel("EST-0018, Dana Whitfield, Back deck rebuild, $4,310.00, Open, Invoice draft"))
        tapMiddle(app, estimate)
        XCTAssertTrue(app.navigationBars["Invoice"].appears())
        app.navigationBars.firstMatch.buttons.firstMatch.tap()

        app.buttons["Drafts"].tap()
        let drafts = app.descendants(matching: .any).matching(identifier: "row-draft-Dana Whitfield")
        XCTAssertTrue(drafts.firstMatch.appears())
        XCTAssertEqual(drafts.count, 1)
    }

    // NEW-04: search looks through both groups, with Already Invoiced under its own heading.
    func testEstimatePickerSearchesBothGroups() {
        let app = launchApp(fixture: "documents")
        openPicker(app)
        let search = app.searchFields.firstMatch
        search.tap()
        search.typeText("rosa")
        XCTAssertTrue(app.descendants(matching: .any)["picker-invoiced-heading"].appears())
        XCTAssertTrue(pickerRow(app, "EST-0017").appears())
        XCTAssertFalse(pickerRow(app, "EST-0018").exists)

        search.typeText("zzz")
        XCTAssertTrue(shows(app, "No documents match \"rosazzz\""))
    }

    // NEW-04, LIST-11: with no estimates at all the picker offers the two ways to start.
    func testEstimatePickerWithNoEstimates() {
        let app = launchApp(fixture: "empty")
        openPicker(app)
        XCTAssertTrue(shows(app, "No estimates yet"))
        XCTAssertTrue(shows(app, "Make an estimate first, or start an invoice from scratch."))
        XCTAssertTrue(app.buttons["picker-new-estimate"].hasLabel("New Estimate"))
        XCTAssertFalse(app.buttons["picker-already-invoiced"].exists)
        XCTAssertEqual(
            app.buttons["picker-new-estimate"].frame.width, app.buttons["picker-new-blank-invoice"].frame.width,
            accuracy: 1)
        app.buttons["picker-new-blank-invoice"].tap()
        XCTAssertTrue(app.navigationBars["New Invoice"].appears())
    }

    // NEW-04, LIST-11: with every estimate invoiced, the picker says so above Already Invoiced.
    func testEstimatePickerWithEveryEstimateInvoiced() {
        let app = launchApp(fixture: "invoiced")
        openPicker(app)
        XCTAssertTrue(shows(app, "No estimates without invoices"))
        XCTAssertTrue(shows(app, "Estimates you haven't invoiced appear here."))
        let newEstimate = app.buttons["picker-new-estimate"]
        let blankInvoice = app.buttons["picker-new-blank-invoice"]
        XCTAssertTrue(newEstimate.hasLabel("New Estimate"))
        XCTAssertTrue(blankInvoice.hasLabel("New Blank Invoice"))
        XCTAssertEqual(newEstimate.frame.width, blankInvoice.frame.width, accuracy: 1)
        let invoiced = app.buttons["picker-already-invoiced"]
        XCTAssertTrue(invoiced.hasLabel("Already Invoiced, 1"))
        XCTAssertGreaterThan(invoiced.frame.minY, blankInvoice.frame.maxY)
        invoiced.tap()
        XCTAssertTrue(pickerRow(app, "EST-0017").appears())
        app.buttons["picker-new-estimate"].tap()
        XCTAssertTrue(app.navigationBars["New Estimate"].appears())
    }

    // NEW-04, TERM-07: the picker's empty states take the user's word.
    func testEstimatePickerEmptyStatesInQuoteWording() {
        let app = launchApp(fixture: "invoicedQuotes")
        openPicker(app, title: "Choose a Quote")
        XCTAssertTrue(shows(app, "No quotes without invoices"))
        XCTAssertTrue(shows(app, "Quotes you haven't invoiced appear here."))
        XCTAssertTrue(app.buttons["picker-new-estimate"].hasLabel("New Quote"))
        app.terminate()

        let empty = launchApp(fixture: "emptyQuotes")
        openPicker(empty, title: "Choose a Quote")
        XCTAssertTrue(shows(empty, "No quotes yet"))
        XCTAssertTrue(shows(empty, "Make a quote first, or start an invoice from scratch."))
        XCTAssertTrue(empty.buttons["picker-new-estimate"].hasLabel("New Quote"))
        XCTAssertFalse(empty.buttons["picker-already-invoiced"].exists)
    }

    // TERM-06: after switching to Quote, the list and the New sheet use the word.
    func testQuoteWording() {
        let app = launchApp(fixture: "quotes")
        XCTAssertTrue(app.buttons["Quotes"].appears())
        XCTAssertTrue(
            row(app, "draft-José Ortega").hasLabel(
                "Quote draft, José Ortega, Bathroom tile, $2,950.00, Draft, edited Today"))
        app.buttons["New"].tap()
        XCTAssertTrue(shows(app, "New Quote"))
        XCTAssertTrue(shows(app, "Invoice from a Quote"))
        app.staticTexts["Invoice from a Quote"].tap()
        XCTAssertTrue(app.navigationBars["Choose a Quote"].appears())
        app.buttons["picker-already-invoiced"].tap()
        tapMiddle(app, pickerRow(app, "EST-0017"))
        XCTAssertTrue(shows(app, "EST-0017 already has INV-0042"))
    }

    // NEW-07: the menu names what it makes, in the user's word now, and the message says where from.
    func testDuplicateNamesItsResult() {
        func menu(_ app: XCUIApplication, _ row: String) {
            let target = app.descendants(matching: .any).matching(identifier: row).firstMatch
            XCTAssertTrue(target.appears())
            target.press(forDuration: 1.2)
        }
        func says(_ app: XCUIApplication, _ text: String) -> Bool {
            app.descendants(matching: .any).matching(NSPredicate(format: "label == %@", text)).firstMatch.appears()
        }
        var app = launchApp(fixture: "documents")
        menu(app, "row-draft-José Ortega")
        app.buttons["Duplicate as New Estimate"].tap()
        XCTAssertTrue(says(app, "Draft copied"))
        app.buttons["Undo"].tap()
        XCTAssertTrue(app.navigationBars["Documents"].appears())
        menu(app, "row-INV-0042")
        app.buttons["Duplicate as New Invoice"].tap()
        XCTAssertTrue(says(app, "New draft copied from INV-0042"))
        XCTAssertTrue(app.navigationBars["Invoice"].exists)
        app.terminate()

        app = launchApp(fixture: "quotes")
        menu(app, "row-EST-0018")
        XCTAssertTrue(app.buttons["Duplicate as New Quote"].appears())
        XCTAssertFalse(app.buttons["Duplicate as New Estimate"].exists)
    }
}
