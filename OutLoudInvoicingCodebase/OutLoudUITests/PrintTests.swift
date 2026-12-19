import XCTest

/// Print (SEND-07, ADAPT-04) on the fixtures dated December 12, 2026. The system print
/// panel cannot be driven, so these tests stop at seeing it appear and cancelling it.
@MainActor
final class PrintTests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    private func element(_ app: XCUIApplication, _ identifier: String) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: identifier).firstMatch
    }

    private func shows(_ app: XCUIApplication, _ label: String) -> Bool {
        app.descendants(matching: .any).matching(NSPredicate(format: "label == %@", label)).firstMatch.appears()
    }

    private func row(_ app: XCUIApplication, _ number: String) -> XCUIElement {
        element(app, "row-\(number)")
    }

    private func button(_ app: XCUIApplication, _ label: String) -> XCUIElement {
        app.buttons.matching(NSPredicate(format: "label == %@", label)).firstMatch
    }

    /// The panel's page preview is the part of it a test can see.
    private func panelShows(_ app: XCUIApplication, timeout: TimeInterval = 10) -> Bool {
        app.cells.matching(NSPredicate(format: "label BEGINSWITH %@", "Page 1 of")).firstMatch.appears(timeout)
    }

    private func cancelPanel(_ app: XCUIApplication) {
        button(app, "Cancel").tap()
        XCTAssertTrue(
            app.cells.matching(NSPredicate(format: "label BEGINSWITH %@", "Page 1 of")).firstMatch
                .waitForNonExistence(timeout: 5))
    }

    // SEND-07, LIST-10, SEND-06: Print is first in the More menu and right after Share in the row
    // menu; it asks nothing and changes nothing.
    func testPrintFromTheMoreMenuAndTheRowMenu() {
        let app = launchApp(fixture: "documents")
        row(app, "INV-0042").tap()
        element(app, "more-menu").tap()
        let print = button(app, "Print")
        XCTAssertTrue(print.appears())
        let save = button(app, "Save to Files")
        XCTAssertLessThan(print.frame.minY, save.frame.minY)
        XCTAssertLessThan(save.frame.minY, button(app, "Replace with New Version").frame.minY)
        print.tap()
        XCTAssertTrue(panelShows(app))
        cancelPanel(app)
        XCTAssertTrue(element(app, "issued-status").hasLabel("Unpaid · Due Dec 18, 2026"))
        XCTAssertFalse(element(app, "toast").exists)

        app.navigationBars.firstMatch.buttons.firstMatch.tap()
        let invoice = row(app, "INV-0042")
        XCTAssertTrue(invoice.appears())
        let above = row(app, "draft-José Ortega").frame.minY < invoice.frame.minY
        invoice.press(forDuration: 1.2)
        let share = button(app, "Share")
        XCTAssertTrue(share.appears())
        XCTAssertLessThan(share.frame.minY, button(app, "Print").frame.minY)
        XCTAssertLessThan(button(app, "Print").frame.minY, button(app, "Save to Files").frame.minY)
        XCTAssertLessThan(button(app, "Save to Files").frame.minY, button(app, "Mark Paid").frame.minY)
        button(app, "Print").tap()
        XCTAssertTrue(panelShows(app))
        cancelPanel(app)
        // LIST-09: printing is not activity, so the row keeps its place.
        XCTAssertEqual(row(app, "draft-José Ortega").frame.minY < row(app, "INV-0042").frame.minY, above)
        XCTAssertTrue(
            row(app, "INV-0042").hasLabel(
                "INV-0042, Rosa Kettering, Back stair repair, $820.00, Unpaid, due December 18, 2026"))
    }

    // SEND-07: a draft never prints: not from its row, Preview, the editor or Command-P.
    func testDraftsHaveNoPrint() {
        let app = launchApp(fixture: "documents")
        let draft = row(app, "draft-José Ortega")
        XCTAssertTrue(draft.appears())
        draft.press(forDuration: 1.2)
        XCTAssertTrue(button(app, "Finalize").appears())
        XCTAssertFalse(button(app, "Print").exists)
        XCTAssertFalse(button(app, "Save to Files").exists)
        XCTAssertTrue(button(app, "Duplicate as New Estimate").exists)
        button(app, "Finalize").tap()
        XCTAssertTrue(app.navigationBars["Preview"].appears())

        element(app, "preview-more").tap()
        XCTAssertTrue(button(app, "Delete Draft").appears())
        XCTAssertFalse(button(app, "Print").exists || button(app, "Print Draft").exists)
        // Away from the menu, on the page, closes it.
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.55)).tap()
        XCTAssertTrue(button(app, "Delete Draft").waitForNonExistence(timeout: 5))
        app.typeKey("p", modifierFlags: .command)
        XCTAssertFalse(panelShows(app, timeout: 2))

        app.navigationBars.firstMatch.buttons.firstMatch.tap()
        XCTAssertTrue(app.navigationBars["Estimate"].appears())
        app.typeKey("p", modifierFlags: .command)
        XCTAssertFalse(panelShows(app, timeout: 2))
        app.typeKey("s", modifierFlags: .command)
        XCTAssertFalse(saveScreenShows(app, timeout: 2))
        XCTAssertTrue(app.navigationBars["Estimate"].exists)
        app.navigationBars["Estimate"].buttons["More"].tap()
        XCTAssertTrue(button(app, "Delete Draft").appears())
        XCTAssertFalse(button(app, "Print").exists || button(app, "Print Draft").exists)
    }

    func testTheSampleHasNoPrint() {
        let app = launchApp(fixture: "empty")
        app.segmentedControls.buttons["Invoices"].tap()
        app.buttons["View Sample Invoice"].tap()
        XCTAssertTrue(app.navigationBars["Sample Invoice"].appears())
        XCTAssertFalse(button(app, "Save to Files").exists)
        app.typeKey("s", modifierFlags: .command)
        XCTAssertFalse(saveScreenShows(app, timeout: 2))
        XCTAssertFalse(button(app, "Print").exists || button(app, "Print Draft").exists)
    }

    // SEND-09, SEND-07: printing is not sending, so the finalized card stays.
    func testPrintingLeavesTheFinalizedCard() {
        let app = launchApp(fixture: "documents")
        row(app, "draft-José Ortega").tap()
        XCTAssertTrue(element(app, "preview-button").appears())
        element(app, "preview-button").tap()
        XCTAssertTrue(element(app, "finalize-button").appears())
        element(app, "finalize-button").tap()
        XCTAssertTrue(shows(app, "Finalize EST-0019?"))
        let confirm = app.buttons.matching(NSPredicate(format: "label == %@", "Finalize")).allElementsBoundByIndex
            .first { $0.identifier != "finalize-button" }
        confirm?.tap()
        XCTAssertTrue(element(app, "finalized-card").appears())
        element(app, "more-menu").tap()
        XCTAssertTrue(button(app, "Print").appears())
        button(app, "Print").tap()
        XCTAssertTrue(panelShows(app))
        cancelPanel(app)
        XCTAssertTrue(element(app, "finalized-card").exists)
    }

    // ADAPT-04: a document finalized straight after New prints with Command-P too.
    func testCommandPPrintsADocumentJustFinalized() {
        let app = launchApp(fixture: "documents")
        app.buttons["New"].firstMatch.tap()
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "New Invoice")).firstMatch.tap()
        let customer = element(app, "customer-name")
        XCTAssertTrue(customer.appears())
        customer.tap()
        customer.typeText("Rosa Kettering")
        element(app, "keyboard-done").tap()
        element(app, "add-line").tap()
        XCTAssertTrue(button(app, "Flat").appears())
        button(app, "Flat").tap()
        for (field, text) in [("line-description", "Back stair repair"), ("line-price", "820")] {
            element(app, field).tap()
            element(app, field).typeText(text)
        }
        closeLineSheet(app)
        element(app, "preview-button").tap()
        XCTAssertTrue(element(app, "finalize-button").appears())
        element(app, "finalize-button").tap()
        XCTAssertTrue(shows(app, "Finalize INV-0043?"))
        let confirm = app.buttons.matching(NSPredicate(format: "label == %@", "Finalize")).allElementsBoundByIndex
            .first { $0.identifier != "finalize-button" }
        confirm?.tap()
        XCTAssertTrue(element(app, "finalized-card").appears())
        app.typeKey("p", modifierFlags: .command)
        XCTAssertTrue(panelShows(app))
    }

    // ERR-05: the same question as Share, and Try Again prints.
    func testPrintThatCannotBePreparedThenTryAgain() {
        let app = XCUIApplication()
        app.launchArguments = ["-fixture", "documents", "-failFirstShare"]
        app.launch()
        row(app, "INV-0042").tap()
        element(app, "more-menu").tap()
        button(app, "Print").tap()
        XCTAssertTrue(shows(app, "Couldn't Prepare the PDF"))
        XCTAssertTrue(shows(app, "Nothing was changed. Check that your iPhone has free space, then try again."))
        button(app, "Try Again").tap()
        XCTAssertTrue(panelShows(app))
    }

    // ADAPT-04: Command-P prints the document on screen.
    func testCommandPPrints() {
        let app = launchApp(fixture: "documents")
        row(app, "INV-0042").tap()
        XCTAssertTrue(element(app, "issued-status").appears())
        app.typeKey("p", modifierFlags: .command)
        XCTAssertTrue(panelShows(app))
    }

    /// The system's save screen, by the file it is about to save.
    private func saveScreenShows(
        _ app: XCUIApplication, _ name: String = "INV-0042 Rosa Kettering", timeout: TimeInterval = 15
    ) -> Bool {
        app.descendants(matching: .any).matching(
            NSPredicate(format: "label CONTAINS %@ OR value CONTAINS %@", "\(name).pdf", name)
        ).firstMatch.appears(timeout) && app.buttons["Save"].firstMatch.appears(timeout)
    }

    // SEND-15: the system's save screen with the shared file's name, from both menus and Command-S;
    // it asks nothing and leaves no message.
    func testSaveToFiles() {
        let app = launchApp(fixture: "documents")
        row(app, "INV-0042").press(forDuration: 1.2)
        XCTAssertTrue(button(app, "Save to Files").appears())
        button(app, "Save to Files").tap()
        XCTAssertTrue(saveScreenShows(app))
        button(app, "Cancel").tap()
        XCTAssertTrue(app.buttons["Save"].waitForNonExistence(timeout: 5))

        row(app, "INV-0042").tap()
        element(app, "more-menu").tap()
        button(app, "Save to Files").tap()
        XCTAssertTrue(saveScreenShows(app))
        button(app, "Cancel").tap()
        XCTAssertTrue(app.buttons["Save"].waitForNonExistence(timeout: 5))
        XCTAssertFalse(element(app, "toast").exists)
        XCTAssertFalse(button(app, "Try Again").exists)

        app.typeKey("s", modifierFlags: .command)
        XCTAssertTrue(saveScreenShows(app))
    }

    // SEND-15, ERR-05: the same question as Share, and Try Again opens the save screen.
    func testSaveThatCannotBePreparedThenTryAgain() {
        let app = XCUIApplication()
        app.launchArguments = ["-fixture", "documents", "-failFirstShare"]
        app.launch()
        row(app, "INV-0042").tap()
        element(app, "more-menu").tap()
        button(app, "Save to Files").tap()
        XCTAssertTrue(shows(app, "Couldn't Prepare the PDF"))
        button(app, "Try Again").tap()
        XCTAssertTrue(saveScreenShows(app))
    }
}
