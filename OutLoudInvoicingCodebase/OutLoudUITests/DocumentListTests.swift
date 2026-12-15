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

    // LIST-13
    func testTopButtonReturnsToTheTopOfTheList() {
        let app = launchApp(fixture: "documents")
        let top = app.buttons["list-top-button"]
        let gear = app.buttons["settings-button"]
        XCTAssertTrue(gear.appears())
        XCTAssertFalse(top.exists)

        app.buttons["Invoices"].tap()
        XCTAssertTrue(row(app, "INV-0042").appears())
        app.buttons["All"].tap()
        app.swipeUp()
        XCTAssertTrue(top.appears())
        XCTAssertEqual(top.label, "Scroll to top")
        XCTAssertFalse(gear.isHittable)

        top.tap()
        XCTAssertTrue(top.waitForNonExistence(timeout: 5))
        // The scroll is animated, so the gear may still be arriving.
        let arrived = XCTNSPredicateExpectation(predicate: NSPredicate(format: "isHittable == true"), object: gear)
        XCTAssertEqual(XCTWaiter().wait(for: [arrived], timeout: 5), .completed)
        XCTAssertTrue(app.staticTexts["owed-total"].isHittable)
        // Only the scroll changed.
        XCTAssertTrue(app.buttons["All"].isSelected)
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
        app.buttons["View Sample Invoice"].tap()
        XCTAssertTrue(app.navigationBars["Sample Invoice"].appears())
        app.buttons["Done"].tap()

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

    // NEW-04: the picker names an estimate's invoice and asks before making a second one.
    func testEstimatePickerAsksWhenAlreadyInvoiced() {
        let app = launchApp(fixture: "documents")
        app.buttons["New"].tap()
        app.staticTexts["Invoice from an Estimate"].tap()
        XCTAssertTrue(app.navigationBars["Choose an Estimate"].appears())

        let estimate = row(app, "EST-0017")
        XCTAssertTrue(estimate.hasLabel("EST-0017, Rosa Kettering, Back stair repair, $820.00, Accepted, INV-0042"))
        estimate.tap()
        XCTAssertTrue(shows(app, "EST-0017 already has INV-0042. Start another invoice from it?"))
        XCTAssertTrue(app.buttons["Open INV-0042"].exists)
        XCTAssertTrue(app.buttons["Start Another Invoice"].exists)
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
    }
}
