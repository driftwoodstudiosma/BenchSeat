import XCTest

/// The list's requirement scenarios on the golden-screen fixture, dated December 12, 2026.
@MainActor
final class DocumentListTests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    // A test that turns the device leaves it upright for the next, even when it fails.
    override func tearDown() async throws {
        await MainActor.run { XCUIDevice.shared.orientation = .portrait }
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

        app.segmentedControls.buttons["Estimates"].tap()
        XCTAssertTrue(row(app, "EST-0018").appears())
        XCTAssertTrue(row(app, "INV-0042").waitForNonExistence(timeout: 5))
        // An estimate draft shows under Estimates as well as under Drafts (LIST-07).
        XCTAssertTrue(row(app, "draft-José Ortega").appears())

        app.segmentedControls.buttons["Invoices"].tap()
        XCTAssertTrue(row(app, "INV-0042").appears())
        XCTAssertTrue(row(app, "EST-0018").waitForNonExistence(timeout: 5))
        XCTAssertTrue(row(app, "draft-José Ortega").waitForNonExistence(timeout: 5))

        app.segmentedControls.buttons["Drafts"].tap()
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

    /// Back up a little, slowly, the way someone starts to look for the top. `hold` keeps the finger
    /// on the list afterwards, which holds the bubble.
    private func scrollBackUp(_ app: XCUIApplication, hold: TimeInterval = 0.2) {
        let start = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.45))
        let end = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.6))
        start.press(forDuration: 0.05, thenDragTo: end, withVelocity: .slow, thenHoldForDuration: hold)
    }

    /// Taps the bubble, bringing it back first if it has already gone after its rest.
    private func tapTop(_ app: XCUIApplication) {
        let top = app.buttons["list-top-button"]
        for _ in 0..<3 {
            if !top.exists {
                scrollBackUp(app)
                _ = top.waitForExistence(timeout: 2)
            }
            if top.exists {
                top.tap()
                return
            }
        }
        XCTFail("The Top bubble did not come back to be tapped")
    }

    // LIST-13: no bubble going down or at the top; scrolling back up brings it above Search and
    // New; a tap takes the list to its top and changes nothing else.
    func testTopBubbleReturnsToTheTopOfTheList() {
        let app = launchApp(fixture: "documents")
        let top = app.buttons["list-top-button"]
        let gear = app.buttons["settings-button"]
        XCTAssertTrue(gear.appears())
        XCTAssertFalse(top.exists)

        app.segmentedControls.buttons["Invoices"].tap()
        XCTAssertTrue(row(app, "INV-0042").appears())
        app.segmentedControls.buttons["All"].tap()
        scrollDown(app)
        XCTAssertTrue(gear.waitForNonExistence(timeout: 5))
        XCTAssertFalse(top.exists)

        // Read before the bubble shows: it leaves about 1.5 seconds after the list rests, so it is
        // looked at once, in one snapshot, the moment it appears.
        let searchTop = app.searchFields.firstMatch.frame.minY
        let windowHeight = app.frame.height
        scrollBackUp(app)
        XCTAssertTrue(top.appears(2))
        let bubble = try? top.snapshot()
        XCTAssertEqual(bubble?.label, "Scroll to top")
        XCTAssertGreaterThan(bubble?.frame.minY ?? 0, windowHeight * 0.7)
        XCTAssertLessThan(bubble?.frame.maxY ?? .infinity, searchTop)

        tapTop(app)
        XCTAssertTrue(top.waitForNonExistence(timeout: 5))
        XCTAssertTrue(gear.appears())
        XCTAssertTrue(app.staticTexts["owed-total"].isHittable)
        // Only the scroll changed.
        XCTAssertTrue(app.segmentedControls.buttons["All"].isSelected)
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

    // LIST-13: scrolling down again, or about 1.5 seconds after the list rests, sends the bubble away.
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
        XCTAssertTrue(top.waitForNonExistence(timeout: 4))
    }

    // LIST-13: a finger resting on the list holds the bubble; it goes about 1.5 seconds after a flick
    // back up has stopped coasting.
    func testTopBubbleHeldByAFingerAndGoneAfterAFlick() {
        let app = launchApp(fixture: "documents")
        let top = app.buttons["list-top-button"]
        XCTAssertTrue(app.buttons["settings-button"].appears())
        scrollDown(app)
        scrollDown(app)
        // Held well past the wait; the bubble is still there the moment the finger lifts.
        scrollBackUp(app, hold: 3)
        XCTAssertTrue(top.exists, "the bubble went while a finger was on the list")
        XCTAssertTrue(top.waitForNonExistence(timeout: 4))

        // A flick back up that stops short of the top: whatever showed on the way, the bubble is
        // gone a few seconds later. XCUITest waits for the list to settle before it looks, which
        // takes longer than the bubble stays, so the flick itself is not checked for a bubble.
        scrollDown(app)
        scrollDown(app)
        scrollDown(app)
        // Released while moving, so the list coasts a little after the finger lifts.
        scrollBackUp(app, hold: 0)
        sleep(3)
        XCTAssertFalse(top.exists, "the bubble stayed after the list came to rest")
        XCTAssertFalse(app.buttons["settings-button"].exists, "the flick reached the top")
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
        app.segmentedControls.buttons["Estimates"].tap()
        XCTAssertTrue(shows(app, "No estimates yet"))
        XCTAssertTrue(shows(app, "Estimates appear here."))
        XCTAssertTrue(app.buttons["empty-new-estimate"].hasLabel("New Estimate"))
        XCTAssertTrue(app.buttons["View Sample Estimate"].exists)

        app.segmentedControls.buttons["Invoices"].tap()
        XCTAssertTrue(shows(app, "Invoices appear here."))
        XCTAssertTrue(app.buttons["empty-new-invoice"].hasLabel("New Invoice"))
        // SAMPLE-01: the same job as an invoice.
        app.buttons["View Sample Invoice"].tap()
        XCTAssertTrue(app.navigationBars["Sample Invoice"].appears())
        XCTAssertTrue(app.staticTexts["sample-total"].hasLabel("$820.00"))
        XCTAssertTrue(app.buttons["Start Your First Invoice"].exists)
        app.buttons["Done"].tap()

        app.segmentedControls.buttons["Drafts"].tap()
        XCTAssertTrue(shows(app, "No drafts"))
        XCTAssertTrue(app.buttons["New Estimate"].exists && app.buttons["New Invoice"].exists)
        XCTAssertFalse(app.buttons["View Sample Estimate"].exists)
        XCTAssertFalse(app.buttons["View Sample Invoice"].exists)

        app.segmentedControls.buttons["Invoices"].tap()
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

        app.segmentedControls.buttons["Drafts"].tap()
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
        XCTAssertTrue(app.segmentedControls.buttons["Quotes"].appears())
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
        var app = launchApp(fixture: "documents")
        duplicateMenu(app, "row-draft-José Ortega", "Duplicate as New Estimate")
        app.buttons["For José Ortega"].tap()
        XCTAssertTrue(says(app, "Draft copied"))
        app.buttons["Undo"].tap()
        XCTAssertTrue(documentsBar(app).appears())
        duplicateMenu(app, "row-INV-0042", "Duplicate as New Invoice")
        app.buttons["For Rosa Kettering"].tap()
        XCTAssertTrue(says(app, "New draft copied from INV-0042"))
        XCTAssertTrue(app.navigationBars["Invoice"].exists)
        app.terminate()

        app = launchApp(fixture: "quotes")
        longPress(app, "row-EST-0018")
        XCTAssertTrue(app.buttons["Duplicate as New Quote"].appears())
        XCTAssertFalse(app.buttons["Duplicate as New Estimate"].exists)
    }

    // NEW-07: For Rosa Kettering keeps the customer; For a New Customer keeps the job and lines,
    // leaves the customer behind and puts the cursor in the name. Undo removes either copy.
    func testDuplicateForTheSameOrANewCustomer() {
        let app = launchApp(fixture: "documents")
        duplicateMenu(app, "row-INV-0042", "Duplicate as New Invoice")
        XCTAssertTrue(app.buttons["For a New Customer"].exists)
        app.buttons["For Rosa Kettering"].tap()
        XCTAssertTrue(says(app, "New draft copied from INV-0042"))
        let name = app.descendants(matching: .any).matching(identifier: "customer-name").firstMatch
        XCTAssertTrue(name.appears())
        XCTAssertEqual(name.value as? String, "Rosa Kettering")
        XCTAssertTrue(showsText(app, "803 Sorrel Ct"))
        app.buttons["Undo"].tap()
        XCTAssertTrue(documentsBar(app).appears())

        // Undo straight away removes the copy and returns to the list.
        duplicateMenu(app, "row-INV-0042", "Duplicate as New Invoice")
        app.buttons["For a New Customer"].tap()
        XCTAssertTrue(says(app, "New draft copied from INV-0042"))
        app.buttons["Undo"].tap()
        XCTAssertTrue(documentsBar(app).appears())
        XCTAssertFalse(
            app.descendants(matching: .any).matching(identifier: "row-draft-No customer yet").firstMatch
                .waitForExistence(timeout: 2))

        // Kept this time, to look at: the job and lines, no customer, the cursor in the name.
        duplicateMenu(app, "row-INV-0042", "Duplicate as New Invoice")
        app.buttons["For a New Customer"].tap()
        XCTAssertTrue(says(app, "New draft copied from INV-0042"))
        XCTAssertTrue(name.appears())
        XCTAssertTrue(name.hasFocus(), "the cursor is not in the customer name")
        XCTAssertNotEqual(name.value as? String, "Rosa Kettering")
        XCTAssertTrue(showsText(app, "Back stair repair"))
        XCTAssertFalse(showsText(app, "803 Sorrel Ct", timeout: 1))
        XCTAssertTrue(
            app.descendants(matching: .any).matching(identifier: "document-total").firstMatch
                .hasLabel("Invoice total, $820.00"))
        XCTAssertTrue(app.descendants(matching: .any).matching(identifier: "line-3").firstMatch.exists)
    }

    // NEW-07: with no customer to name there is one plain item, and no choice.
    func testDuplicateWithNoCustomerIsOneItem() {
        let app = launchApp(fixture: "documents")
        app.buttons["New"].firstMatch.tap()
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "New Invoice")).firstMatch.tap()
        let add = app.descendants(matching: .any).matching(identifier: "add-line").firstMatch
        XCTAssertTrue(add.appears())
        add.tap()
        let description = app.descendants(matching: .any).matching(identifier: "line-description").firstMatch
        XCTAssertTrue(description.hasFocus())
        app.typeText("Haul away")
        closeLineSheet(app)
        app.navigationBars.buttons.firstMatch.tap()
        longPress(app, "row-draft-No customer yet")
        let item = app.buttons["Duplicate as New Invoice"]
        XCTAssertTrue(item.appears())
        item.tap()
        XCTAssertTrue(says(app, "Draft copied"))
        XCTAssertFalse(app.buttons["For a New Customer"].exists)
    }

    private func longPress(_ app: XCUIApplication, _ row: String) {
        let target = app.descendants(matching: .any).matching(identifier: row).firstMatch
        XCTAssertTrue(target.appears())
        target.press(forDuration: 1.2)
    }

    /// Opens the row's menu and its Duplicate submenu.
    private func duplicateMenu(_ app: XCUIApplication, _ row: String, _ title: String) {
        longPress(app, row)
        let item = app.buttons[title]
        XCTAssertTrue(item.appears())
        item.tap()
        XCTAssertTrue(app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "For ")).firstMatch.appears())
    }

    private func says(_ app: XCUIApplication, _ text: String) -> Bool {
        app.descendants(matching: .any).matching(NSPredicate(format: "label == %@", text)).firstMatch.appears()
    }

    private func showsText(_ app: XCUIApplication, _ text: String, timeout: TimeInterval = 10) -> Bool {
        app.descendants(matching: .any).matching(
            NSPredicate(format: "label CONTAINS %@ OR value CONTAINS %@", text, text)
        )
        .firstMatch.waitForExistence(timeout: timeout)
    }

    // LIST-06, LIST-07: Documents is the large title with the owed total under it; the title's
    // menu and the segments are one state; scrolled, the subtitle names the filter and what is owed.
    func testTopOfDocumentsIsTheLargeTitle() {
        let app = launchApp(fixture: "documents")
        let bar = documentsBar(app)
        XCTAssertTrue(bar.appears(), "the bar doesn't read Documents")
        let title = bar.staticTexts["Documents"].firstMatch
        XCTAssertTrue(title.exists, "no Documents title")
        XCTAssertTrue(title.elementType == .staticText && bar.frame.height > 80, "the title isn't large at rest")
        let total = app.descendants(matching: .any).matching(identifier: "owed-total").firstMatch
        XCTAssertTrue(total.isHittable, "the owed total isn't on screen at rest")
        XCTAssertGreaterThan(total.frame.minY, title.frame.maxY - 1, "the owed total isn't under the title")
        XCTAssertFalse(bar.staticTexts["Owed to you $1,460.00 · 1 overdue"].exists, "a subtitle at rest")

        // Scrolled on All: Documents, with the owed line under it.
        scrollDown(app)
        XCTAssertTrue(
            bar.staticTexts["Owed to you $1,460.00 · 1 overdue"].appears(),
            "no owed line under the title once scrolled")

        // The title's menu: the four filters; Invoices filters the list and checks the segment.
        bar.buttons["Documents"].firstMatch.tap()
        for item in ["All Documents", "Estimates", "Invoices", "Drafts"] {
            XCTAssertTrue(app.buttons[item].firstMatch.appears(), "\(item) is not in the title menu")
        }
        app.buttons["Invoices"].firstMatch.tap()
        XCTAssertTrue(row(app, "INV-0042").appears())
        XCTAssertFalse(row(app, "EST-0018").exists)
        XCTAssertTrue(documentsBar(app).exists, "the title changed with the filter")
        // The fixture's four invoices fit the screen upright, so the list is turned to scroll them.
        XCUIDevice.shared.orientation = .landscapeLeft
        XCTAssertTrue(row(app, "INV-0042").appears())
        let subtitle = app.staticTexts["Invoices · Owed $1,460.00 · 1 overdue"]
        for _ in 0..<3 where !subtitle.exists {
            let from = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.65))
            from.press(forDuration: 0.05, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.15)))
            _ = subtitle.waitForExistence(timeout: 2)
        }
        XCTAssertTrue(subtitle.exists, "the subtitle doesn't start with the filter")
    }

    // LIST-07: the segments and the title menu are one state, and the owed view counts as Invoices.
    func testFilterSegmentsAndTitleStayDocuments() {
        let app = launchApp(fixture: "documents")
        app.segmentedControls.buttons["Drafts"].tap()
        XCTAssertTrue(row(app, "draft-José Ortega").appears())
        XCTAssertFalse(row(app, "INV-0042").exists)
        XCTAssertTrue(documentsBar(app).exists)
        app.segmentedControls.buttons["All"].tap()
        app.descendants(matching: .any).matching(identifier: "owed-total").firstMatch.tap()
        XCTAssertTrue(app.segmentedControls.buttons["Invoices"].isSelected)
        XCTAssertTrue(documentsBar(app).exists)
    }

    // LIST-07, TERM-07: with Quote chosen the title menu says Quotes.
    func testTopOfDocumentsSaysQuotes() {
        let app = launchApp(fixture: "quotes")
        let bar = documentsBar(app)
        XCTAssertTrue(bar.appears())
        scrollDown(app)
        XCTAssertTrue(bar.buttons["Documents"].firstMatch.appears())
        bar.buttons["Documents"].firstMatch.tap()
        XCTAssertTrue(app.buttons["Quotes"].firstMatch.appears())
        XCTAssertTrue(app.buttons["All Documents"].firstMatch.exists)
        XCTAssertFalse(app.buttons["Estimates"].exists)
    }

    // LIST-06: with nothing owed the bar never carries an owed line.
    func testNothingOwedNoOwedLine() {
        let app = launchApp(fixture: "empty")
        XCTAssertTrue(documentsBar(app).appears())
        let owed = documentsBar(app).staticTexts.matching(NSPredicate(format: "label CONTAINS 'Owed'"))
        XCTAssertEqual(owed.count, 0)
    }

    // LIST-08: the search field opens the keyboard, and a customer's name finds the job.
    func testSearchFindsTheSampleJob() {
        let app = launchApp(fixture: "documents")
        let field = app.searchFields.firstMatch
        XCTAssertTrue(field.appears())
        field.tap()
        XCTAssertTrue(app.keyboards.firstMatch.appears())
        field.typeText("Rosa")
        XCTAssertTrue(row(app, "INV-0042").appears())
        XCTAssertTrue(row(app, "INV-0042").label.contains("Back stair repair"))
        XCTAssertTrue(row(app, "draft-José Ortega").waitForNonExistence(timeout: 5))
    }
}
