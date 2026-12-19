import XCTest

/// Finalize, share, status, void, versions and delete (Requirements sections 9 and 10,
/// scenarios A to D) on the fixtures dated December 12, 2026.
@MainActor
final class LifecycleTests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    private func element(_ app: XCUIApplication, _ identifier: String) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: identifier).firstMatch
    }

    private func shows(_ app: XCUIApplication, _ label: String) -> Bool {
        app.descendants(matching: .any).matching(NSPredicate(format: "label == %@", label)).firstMatch.appears()
    }

    private func showsText(_ app: XCUIApplication, containing text: String) -> Bool {
        app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS %@", text)).firstMatch.appears()
    }

    private func row(_ app: XCUIApplication, _ number: String) -> XCUIElement {
        element(app, "row-\(number)")
    }

    /// Scrolls the list until the row can be touched. Rows below the screen are not loaded yet.
    @discardableResult private func reveal(_ app: XCUIApplication, _ number: String) -> XCUIElement {
        let target = row(app, number)
        var swipes = 0
        while !(target.exists && target.isHittable), swipes < 6 {
            app.swipeUp(velocity: .slow)
            swipes += 1
        }
        return target
    }

    private func type(_ app: XCUIApplication, _ identifier: String, _ text: String) {
        let field = element(app, identifier)
        XCTAssertTrue(field.appears(), "\(identifier) is missing")
        field.tap()
        if (field.value(forKey: "hasKeyboardFocus") as? Bool) != true { field.tap() }
        field.typeText(text)
    }

    private func back(_ app: XCUIApplication) {
        app.navigationBars.firstMatch.buttons.firstMatch.tap()
    }

    /// A button of the confirmation, which can share its label with the button that asked.
    private func confirm(_ app: XCUIApplication, _ label: String, not identifier: String = "") {
        let button =
            app.buttons.matching(NSPredicate(format: "label == %@", label)).allElementsBoundByIndex
            .first { $0.identifier != identifier || identifier.isEmpty } ?? app.buttons[label]
        XCTAssertTrue(button.appears(), "\(label) is missing")
        button.tap()
    }

    /// Cancel on a question. Where iOS shows it as a popover there is no Cancel button, and a tap
    /// outside it is the way out.
    private func cancelQuestion(_ app: XCUIApplication) {
        let cancel = app.buttons["Cancel"].firstMatch
        let outside = app.otherElements["PopoverDismissRegion"]
        if cancel.exists {
            cancel.tap()
        } else if outside.exists {
            // Its middle is under the popover itself, so tap near its corner.
            outside.coordinate(withNormalizedOffset: CGVector(dx: 0.1, dy: 0.2)).tap()
        }
    }

    private func menu(_ app: XCUIApplication, _ action: String) {
        element(app, "more-menu").tap()
        XCTAssertTrue(app.buttons[action].appears(), "\(action) is missing")
        app.buttons[action].tap()
    }

    /// Preview, Finalize and the one confirmation, up to the finished document with its card and
    /// no sheet (SEND-09).
    private func finalize(_ app: XCUIApplication, expecting number: String, with button: String = "Finalize") {
        element(app, "preview-button").tap()
        XCTAssertTrue(element(app, "finalize-button").appears())
        XCTAssertTrue(
            element(app, "provisional-note").hasLabel(
                "\(number) is the number this \(number.hasPrefix("INV") ? "invoice" : "estimate") will get when you finalize it."
            ))
        element(app, "finalize-button").tap()
        XCTAssertTrue(shows(app, "Finalize \(number)?"))
        confirm(app, button, not: "finalize-button")
        XCTAssertTrue(element(app, "finalized-card").appears())
        XCTAssertTrue(element(app, "finalized-card").label.hasPrefix("Finalized as \(number). Ready to send"))
    }

    // Scenarios A, B and D: SEND-01, SEND-02, SEND-08, SEND-09, SEND-11, LIFE-03 to LIFE-05, LIFE-09, LIFE-10, NUM-02
    func testWriteFinalizeInvoiceGetPaidAndReplace() {
        let app = launchApp(fixture: "empty")
        app.buttons["New"].firstMatch.tap()
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "New Estimate")).firstMatch.tap()
        type(app, "customer-name", "Rosa Kettering")
        element(app, "keyboard-done").tap()
        element(app, "add-line").tap()
        type(app, "line-description", "Cabinet install")
        type(app, "line-quantity", "3.5")
        type(app, "line-price", "80")
        app.buttons["Add Another Line"].firstMatch.tap()
        app.buttons["Materials"].tap()
        app.buttons["Flat"].tap()
        type(app, "line-description", "Lumber")
        type(app, "line-price", "500")
        closeLineSheet(app)

        // A: one confirmation reaches the finished document, with the card above its usual buttons.
        finalize(app, expecting: "EST-0001")
        XCTAssertEqual(
            element(app, "finalized-card").label, "Finalized as EST-0001. Ready to send to Rosa Kettering.")
        XCTAssertTrue(element(app, "issued-amount").hasLabel("$780.00"))
        XCTAssertTrue(element(app, "issued-status").hasLabel("Open · Valid until Jan 11, 2027"))
        XCTAssertTrue(element(app, "start-invoice").isHittable)
        XCTAssertTrue(element(app, "share-button").isHittable)
        XCTAssertFalse(element(app, "card-share").exists)
        XCTAssertFalse(element(app, "toast").exists)

        // SEND-11: Back goes to Documents, and the card does not come back.
        back(app)
        XCTAssertTrue(
            row(app, "EST-0001").hasLabel("EST-0001, Rosa Kettering, $780.00, Open, valid until January 11, 2027"))
        row(app, "EST-0001").tap()
        XCTAssertTrue(element(app, "share-button").appears())
        XCTAssertFalse(element(app, "finalized-card").exists)

        // B: accepted, then an invoice from it.
        menu(app, "Mark Accepted")
        XCTAssertTrue(element(app, "issued-status").hasLabel("Accepted · Dec 12, 2026"))
        element(app, "start-invoice").tap()
        XCTAssertTrue(app.navigationBars["Invoice"].appears())
        element(app, "line-1").tap()
        let hours = element(app, "line-quantity")
        XCTAssertTrue(hours.appears())
        hours.tap()
        hours.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: 4) + "4")
        closeLineSheet(app)
        XCTAssertTrue(element(app, "document-total").hasLabel("Invoice total, $820.00"))

        finalize(app, expecting: "INV-0001")
        XCTAssertTrue(element(app, "mark-paid").isHittable)
        XCTAssertTrue(element(app, "share-button").isHittable)
        XCTAssertTrue(element(app, "issued-status").hasLabel("Unpaid · Due Dec 27, 2026"))
        back(app)
        XCTAssertTrue(element(app, "owed-total").hasLabel("Owed to you, $820.00"))
        XCTAssertTrue(row(app, "EST-0001").hasLabel("EST-0001, Rosa Kettering, $780.00, Accepted on December 12, 2026"))

        row(app, "INV-0001").press(forDuration: 1.2)
        app.buttons["Mark Paid"].tap()
        XCTAssertTrue(row(app, "INV-0001").hasLabel("INV-0001, Rosa Kettering, $820.00, Paid"))
        XCTAssertTrue(element(app, "owed-total").hasLabel("Owed to you, $0.00"))

        // D: a paid invoice asks before its new version is made; the banner explains it, and the
        // new version starts Unpaid.
        row(app, "INV-0001").tap()
        XCTAssertTrue(element(app, "issued-status").hasLabel("Paid · Dec 12, 2026 · Was due Dec 27"))
        menu(app, "Replace with New Version")
        XCTAssertTrue(shows(app, "Replace INV-0001 with a new version?"))
        confirm(app, "Start New Version")
        XCTAssertTrue(app.navigationBars["Invoice"].appears())
        XCTAssertTrue(
            element(app, "version-banner").hasLabel(
                "New version of INV-0001. INV-0001 stays Paid until you finalize this one."))
        element(app, "preview-button").tap()
        element(app, "finalize-button").tap()
        XCTAssertTrue(shows(app, "Finalize INV-0001 v2?"))
        XCTAssertTrue(
            shows(
                app,
                "This replaces the current version of INV-0001, which was marked Paid. v2 will be Unpaid. The earlier version stays under Previous Versions."
            ))
        confirm(app, "Finalize", not: "finalize-button")
        XCTAssertTrue(
            element(app, "finalized-card").hasLabel("Finalized as INV-0001 v2. Ready to send to Rosa Kettering."))
        XCTAssertTrue(element(app, "issued-status").hasLabel("Unpaid · Due Dec 27, 2026"))

        menu(app, "Previous Versions")
        XCTAssertTrue(app.navigationBars["Previous Versions"].appears())
        XCTAssertTrue(
            row(app, "INV-0001 v2").hasLabel(
                "INV-0001 v2, Rosa Kettering, Current version, $820.00, Unpaid, due December 27, 2026"))
        XCTAssertTrue(row(app, "INV-0001").hasLabel("INV-0001, Rosa Kettering, Original, $820.00, Replaced Dec 12"))
        row(app, "INV-0001").tap()
        XCTAssertTrue(
            shows(app, "This is an earlier version. It can be shared, printed or duplicated, but not changed."))
        element(app, "more-menu").tap()
        XCTAssertTrue(app.buttons["Duplicate as New Invoice"].appears())
        XCTAssertTrue(app.buttons["Save to Files"].exists)
        // An earlier version offers the same two choices (LIFE-09, NEW-07).
        app.buttons["Duplicate as New Invoice"].tap()
        XCTAssertTrue(app.buttons["For Rosa Kettering"].appears())
        XCTAssertTrue(app.buttons["For a New Customer"].exists)
        XCTAssertFalse(app.buttons["Replace with New Version"].exists)
        XCTAssertFalse(app.buttons["Void Invoice"].exists)
    }

    // Scenario C: LIFE-06, SEND-04
    func testVoidAnOverdueInvoice() {
        let app = launchApp(fixture: "documents")
        XCTAssertTrue(element(app, "owed-total").hasLabel("Owed to you, $1,460.00"))
        // The sixth row starts under the bottom bar, which would take the tap.
        app.swipeUp(velocity: .slow)
        row(app, "INV-0039").tap()
        XCTAssertTrue(showsText(app, containing: "Overdue · "))
        XCTAssertTrue(element(app, "mark-paid").exists)
        XCTAssertTrue(element(app, "share-button").exists)

        menu(app, "Void Invoice")
        XCTAssertTrue(shows(app, "Void INV-0039?"))
        XCTAssertTrue(
            shows(
                app,
                "It stays in your records with its number, marked Void, and no longer counts as owed. This can't be undone."
            ))
        confirm(app, "Void Invoice")
        XCTAssertTrue(element(app, "issued-status").hasLabel("Void · Dec 12, 2026 · Not counted as owed"))
        XCTAssertTrue(element(app, "duplicate-button").exists)

        // Final, and never deleted.
        element(app, "more-menu").tap()
        // The menu's and the screen's own button read the same (NEW-07).
        let duplicates = app.buttons.matching(NSPredicate(format: "label == %@", "Duplicate as New Invoice"))
        XCTAssertTrue(app.buttons["Save to Files"].appears())
        XCTAssertTrue(duplicates.allElementsBoundByIndex.contains { $0.identifier != "duplicate-button" })
        XCTAssertFalse(app.buttons["Void Invoice"].exists)
        XCTAssertFalse(app.buttons["Mark Paid"].exists)
        XCTAssertFalse(app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Delete")).firstMatch.exists)
        duplicates.allElementsBoundByIndex.first { $0.identifier != "duplicate-button" }?.tap()
        let customer = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "For ")).element(
            matching: NSPredicate(format: "label != %@", "For a New Customer"))
        XCTAssertTrue(customer.appears())
        XCTAssertTrue(app.buttons["For a New Customer"].exists)
        customer.tap()
        XCTAssertTrue(app.navigationBars["Invoice"].appears())
        XCTAssertTrue(shows(app, "New draft copied from INV-0039"))

        // Undo returns to the invoice it was copied from, not the list (NEW-07).
        app.buttons["Undo"].tap()
        XCTAssertTrue(element(app, "issued-status").appears())
        XCTAssertTrue(element(app, "issued-status").hasLabel("Void · Dec 12, 2026 · Not counted as owed"))
    }

    // SEND-10: no customer asks one question; a swipe down and Add Customer finalize nothing.
    func testFinalizeWithoutACustomer() {
        let app = launchApp(fixture: "empty")
        app.buttons["New"].firstMatch.tap()
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "New Estimate")).firstMatch.tap()
        element(app, "add-line").tap()
        app.buttons["Flat"].tap()
        type(app, "line-description", "Call-out")
        type(app, "line-price", "90")
        closeLineSheet(app)
        element(app, "preview-button").tap()

        let question = element(app, "name-question")
        element(app, "finalize-button").tap()
        XCTAssertTrue(question.hasLabel("Finalize EST-0001 without a customer?"))
        XCTAssertTrue(element(app, "name-finalize").hasLabel("Finalize"))
        XCTAssertTrue(element(app, "name-add").hasLabel("Add Customer"))
        XCTAssertTrue(element(app, "name-stop-asking").hasLabel("Finalize and Don't Ask Again"))
        XCTAssertFalse(app.buttons["Cancel"].exists)
        // Down from the sheet's top edge, where a person takes hold of it.
        let top = question.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: -1.5))
        top.press(forDuration: 0.1, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 1.0)))
        XCTAssertTrue(question.waitForNonExistence(timeout: 5))
        XCTAssertTrue(element(app, "provisional-note").exists)

        element(app, "finalize-button").tap()
        element(app, "name-add").tap()
        XCTAssertTrue(app.navigationBars["Estimate"].appears())
        XCTAssertTrue(element(app, "customer-name").hasFocus())
        app.typeText("Rosa Kettering")
        element(app, "keyboard-done").tap()

        finalize(app, expecting: "EST-0001")
    }

    // SEND-09: closing the share sheet ends the card, whichever Share opened it, and the
    // screen's own buttons stay as they were.
    func testSharingEndsTheFinalizedCard() {
        for share in ["share-button", "toolbar-share"] {
            let app = launchApp(fixture: "documents")
            row(app, "draft-José Ortega").tap()
            XCTAssertTrue(element(app, "preview-button").appears())
            finalize(app, expecting: "EST-0019")
            let main = element(app, "start-invoice")
            let size = main.frame.size
            XCTAssertTrue(main.isHittable)
            element(app, share).tap()
            XCTAssertTrue(showsText(app, containing: "EST-0019 José Ortega"))
            let sheet = app.otherElements["ActivityListView"]
            XCTAssertTrue(sheet.appears())
            app.otherElements["PopoverDismissRegion"].firstMatch
                .coordinate(withNormalizedOffset: CGVector(dx: 0.1, dy: 0.2)).tap()
            XCTAssertTrue(sheet.waitForNonExistence(timeout: 5))
            XCTAssertTrue(element(app, "finalized-card").waitForNonExistence(timeout: 5))
            XCTAssertEqual(main.frame.size, size)
            XCTAssertTrue(element(app, "share-button").isHittable)
            app.terminate()
        }
    }

    // LIFE-05: the confirmation states what will change and what stays, never what to do, and
    // nothing about Previous Versions.
    func testNewVersionQuestionForEstimates() {
        let app = launchApp(fixture: "documents")
        reveal(app, "EST-0017").tap()
        menu(app, "Replace with New Version")
        XCTAssertTrue(
            shows(
                app,
                "EST-0017 stays Accepted until you finalize v2. v2 then starts as Open. Any copy you've already shared stays as it was."
            ))
        cancelQuestion(app)
        back(app)
        reveal(app, "EST-0016").tap()
        menu(app, "Replace with New Version")
        XCTAssertTrue(
            shows(
                app,
                "EST-0016 stays Declined until you finalize v2. v2 then starts as Open. Any copy you've already shared stays as it was."
            ))
        XCTAssertFalse(showsText(app, containing: "Previous Versions"))
    }

    /// A one-line flat-rate draft with no customer, finalized past the no-customer question.
    private func finalizeWithoutACustomer(_ app: XCUIApplication, _ newDocument: String, expecting number: String) {
        app.buttons["New"].firstMatch.tap()
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", newDocument)).firstMatch.tap()
        element(app, "add-line").tap()
        app.buttons["Flat"].tap()
        type(app, "line-description", "Call-out")
        type(app, "line-price", "90")
        closeLineSheet(app)
        finalizeThroughQuestions(app)
        XCTAssertTrue(element(app, "finalized-card").label.hasPrefix("Finalized as \(number). Ready to send"))
    }

    /// Preview, Finalize, then whichever confirmations come: no customer, and the finalize note.
    private func finalizeThroughQuestions(_ app: XCUIApplication) {
        element(app, "preview-button").tap()
        element(app, "finalize-button").tap()
        if element(app, "name-finalize").waitForExistence(timeout: 3) { element(app, "name-finalize").tap() }
        if !element(app, "finalized-card").waitForExistence(timeout: 3) {
            confirm(app, "Finalize", not: "finalize-button")
        }
        XCTAssertTrue(element(app, "finalized-card").appears())
    }

    // LIFE-05: the message never names the customer, so a paid invoice with none reads exactly
    // as one with a customer; a second new version names v3.
    func testNewVersionQuestionWithoutACustomerAndAThirdVersion() {
        let app = launchApp(fixture: "empty")
        finalizeWithoutACustomer(app, "New Invoice", expecting: "INV-0001")
        // Mark Paid is the invoice screen's own button, not in More.
        element(app, "mark-paid").tap()
        XCTAssertTrue(element(app, "issued-status").hasLabel("Paid · Dec 12, 2026 · Was due Dec 27"))
        menu(app, "Replace with New Version")
        XCTAssertTrue(
            shows(
                app,
                "INV-0001 stays Paid until you finalize v2. v2 then starts as Unpaid. Any copy you've already shared stays as it was."
            ))
        XCTAssertFalse(showsText(app, containing: "your customer"))
        confirm(app, "Start New Version")
        finalizeThroughQuestions(app)
        menu(app, "Replace with New Version")
        XCTAssertTrue(shows(app, "Replace INV-0001 v2 with a new version?"))
        XCTAssertTrue(
            shows(
                app, "INV-0001 v2 stays as it is until you finalize v3. Any copy you've already shared stays as it was."
            ))
    }

    // LIFE-05, TERM: with Quote chosen the message names the quote's own number.
    func testNewVersionQuestionNamesTheQuote() {
        let app = launchApp(fixture: "emptyQuotes")
        finalizeWithoutACustomer(app, "New Quote", expecting: "QUO-0001")
        menu(app, "Mark Accepted")
        menu(app, "Replace with New Version")
        XCTAssertTrue(
            shows(
                app,
                "QUO-0001 stays Accepted until you finalize v2. v2 then starts as Open. Any copy you've already shared stays as it was."
            ))
    }

    // TERM-05: after switching to Quote, a new version of an estimate is titled Estimate.
    func testVersionDraftKeepsItsWord() {
        let app = launchApp(fixture: "quotes")
        row(app, "EST-0018").tap()
        menu(app, "Replace with New Version")
        if app.buttons["Start New Version"].waitForExistence(timeout: 2) { confirm(app, "Start New Version") }
        XCTAssertTrue(app.navigationBars["Estimate"].appears())
        XCTAssertFalse(app.navigationBars["Quote"].exists)
    }

    // LIFE-05: Replace with New Version asks first, with what the paid original keeps; Cancel
    // makes nothing; a version draft that already exists opens with no question.
    func testReplaceWithNewVersionAsksFirst() {
        let app = launchApp(fixture: "documents")
        reveal(app, "INV-0041").tap()
        menu(app, "Replace with New Version")
        XCTAssertTrue(shows(app, "Replace INV-0041 with a new version?"))
        XCTAssertTrue(
            shows(
                app,
                "INV-0041 stays Paid until you finalize v2. v2 then starts as Unpaid. Any copy you've already shared stays as it was."
            ))
        cancelQuestion(app)
        XCTAssertTrue(element(app, "issued-status").appears())
        XCTAssertFalse(element(app, "version-banner").exists)
        // The popover takes a moment to go; the More button answers again once it has.
        let more = element(app, "more-menu")
        XCTAssertTrue(
            XCTWaiter().wait(
                for: [XCTNSPredicateExpectation(predicate: NSPredicate(format: "hittable == true"), object: more)],
                timeout: 5) == .completed)

        // Cancel left no draft, so the question comes again; this time the draft is made.
        menu(app, "Replace with New Version")
        XCTAssertTrue(shows(app, "Replace INV-0041 with a new version?"))
        confirm(app, "Start New Version")
        XCTAssertTrue(
            element(app, "version-banner").hasLabel(
                "New version of INV-0041. INV-0041 stays Paid until you finalize this one."))
        back(app)
        reveal(app, "INV-0041").tap()
        menu(app, "Replace with New Version")
        XCTAssertTrue(element(app, "version-banner").appears())
        XCTAssertFalse(app.staticTexts["Replace INV-0041 with a new version?"].exists)
    }

    // NEW-06: Start Invoice on an estimate that already has one says what a second would do.
    func testStartInvoiceWhenAlreadyInvoiced() {
        let app = launchApp(fixture: "documents")
        reveal(app, "EST-0017").press(forDuration: 1.2)
        app.buttons["Start Invoice"].tap()
        XCTAssertTrue(shows(app, "EST-0017 already has INV-0042"))
        XCTAssertTrue(
            shows(
                app,
                "INV-0042 is Unpaid, $820.00. Another invoice would bill Rosa Kettering a second time for this job."))
        XCTAssertTrue(app.buttons["Start Another Invoice"].exists)
        app.buttons["Open INV-0042"].tap()
        XCTAssertTrue(element(app, "issued-status").hasLabel("Unpaid · Due Dec 18, 2026"))
    }

    // NEW-06, LIFE-10: the declined question says the estimate will be marked Accepted.
    func testStartInvoiceFromADeclinedEstimate() {
        let app = launchApp(fixture: "documents")
        reveal(app, "EST-0016").press(forDuration: 1.2)
        app.buttons["Start Invoice"].tap()
        XCTAssertTrue(shows(app, "EST-0016 was declined. Start an invoice anyway?"))
        XCTAssertTrue(shows(app, "When you finalize the invoice, EST-0016 is marked Accepted."))
        cancelQuestion(app)
        XCTAssertTrue(documentsBar(app).appears())
    }

    // LIFE-03, LIST-09: Mark Open Again shows Undo, which puts back Declined with its date.
    func testMarkOpenAgainThenUndo() {
        let app = launchApp(fixture: "documents")
        reveal(app, "EST-0016").tap()
        XCTAssertTrue(element(app, "issued-status").hasLabel("Declined · Nov 30, 2026"))
        menu(app, "Mark Open Again")
        XCTAssertTrue(shows(app, "EST-0016 marked open"))
        app.buttons["Undo"].tap()
        XCTAssertTrue(element(app, "issued-status").hasLabel("Declined · Nov 30, 2026"))
    }

    // LIFE-05: Discard on the banner deletes the version draft, opens the original, and Undo brings it back.
    func testDiscardANewVersion() {
        let app = launchApp(fixture: "documents")
        row(app, "INV-0042").tap()
        menu(app, "Replace with New Version")
        XCTAssertTrue(
            shows(
                app,
                "INV-0042 stays as it is until you finalize v2. Any copy you've already shared stays as it was."
            ))
        confirm(app, "Start New Version")
        XCTAssertTrue(
            element(app, "version-banner").hasLabel(
                "New version of INV-0042. INV-0042 stays as it is until you finalize this one."))
        element(app, "version-discard").tap()
        XCTAssertTrue(element(app, "issued-status").appears())
        XCTAssertTrue(shows(app, "New version discarded"))
        app.buttons["Undo"].tap()
        XCTAssertTrue(element(app, "issued-status").exists)
        // Undone, so nothing is left in Recently Deleted.
        back(app)
        element(app, "settings-button").tap()
        let recentlyDeleted = element(app, "recently-deleted")
        XCTAssertTrue(recentlyDeleted.appears())
        app.swipeUp()
        recentlyDeleted.tap()
        XCTAssertTrue(shows(app, "Nothing deleted"))
    }

    // SEND-01: Finalize in the row menu slides straight to Preview, with the editor beneath it,
    // and assigns nothing.
    func testFinalizeFromTheRowOpensPreview() {
        let app = launchApp(fixture: "documents")
        row(app, "draft-José Ortega").press(forDuration: 1.2)
        app.buttons["Finalize"].tap()
        // No wait: Preview is there as soon as the slide ends. A glimpse of the editor inside the
        // slide is below what XCTest can see; it was checked on a screen recording.
        let preview = app.navigationBars["Preview"]
        let editor = app.navigationBars["Estimate"]
        XCTAssertTrue(preview.appears(1))
        XCTAssertTrue(shows(app, "EST-0019 is the number this estimate will get when you finalize it."))
        back(app)
        XCTAssertTrue(editor.appears())
        XCTAssertTrue(element(app, "customer-name").value as? String == "José Ortega")
    }

    // SEND-13: a draft that cannot be previewed yet opens in the editor from Finalize.
    func testFinalizeFromTheRowOfADraftWithNoLines() {
        let app = launchApp(fixture: "empty")
        app.buttons["New"].firstMatch.tap()
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "New Estimate")).firstMatch.tap()
        let customer = element(app, "customer-name")
        XCTAssertTrue(customer.appears())
        customer.tap()
        customer.typeText("Rosa Kettering")
        element(app, "keyboard-done").tap()
        back(app)
        let draft = row(app, "draft-Rosa Kettering")
        XCTAssertTrue(draft.appears())
        draft.press(forDuration: 1.2)
        app.buttons["Finalize"].tap()
        XCTAssertTrue(app.navigationBars["Estimate"].appears())
        XCTAssertFalse(app.navigationBars["Preview"].exists)
    }

    // LIST-10: the row's share button sends a finished PDF without opening it. A draft is never
    // sent, so its row has no Share. (Its amount lining up is checked by eye: with nothing to tap
    // inside it, a draft row is one accessibility element and its amount has no frame of its own.)
    func testRowShareButton() {
        let app = launchApp(fixture: "documents")
        let draft = row(app, "draft-José Ortega")
        XCTAssertTrue(draft.appears())
        XCTAssertFalse(element(app, "row-draft-José Ortega-share").exists)

        element(app, "row-INV-0042-share").tap()
        XCTAssertTrue(showsText(app, containing: "INV-0042 Rosa Kettering"))
        XCTAssertFalse(app.navigationBars["Invoice"].exists)
        app.swipeDown(velocity: .fast)
        XCTAssertTrue(documentsBar(app).appears())
    }

    // NEW-04, LIFE-10: a draft estimate is finalized and accepted on the way, with Undo.
    func testInvoiceFromADraftEstimate() {
        let app = launchApp(fixture: "documents")
        app.buttons["New"].firstMatch.tap()
        app.staticTexts["Invoice from an Estimate"].tap()
        // The list under the sheet has a row of the same name; only the picker's is a button.
        XCTAssertTrue(app.navigationBars["Choose an Estimate"].appears())
        let draft = app.buttons.matching(identifier: "row-draft-José Ortega").firstMatch
        XCTAssertTrue(draft.appears())
        // XCTest's own tap on this row does not reach its button; a tap at the row's middle does.
        let frame = draft.frame
        app.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: frame.midX, dy: frame.midY)).tap()
        XCTAssertTrue(shows(app, "Finalize and accept this estimate?"))
        XCTAssertTrue(
            shows(
                app,
                "Starting an invoice from a draft finalizes José Ortega's estimate as EST-0019 and marks it Accepted. You can still make a new version of it later."
            ))
        confirm(app, "Finalize, Accept and Start Invoice")
        XCTAssertTrue(app.navigationBars["Invoice"].appears())
        XCTAssertTrue(shows(app, "EST-0019 finalized and accepted"))
        app.buttons["Undo"].tap()
        XCTAssertTrue(app.navigationBars["Choose an Estimate"].appears())
        XCTAssertTrue(row(app, "draft-José Ortega").appears())

        // Undo freed the number and put Next Number back: asked again, it is still EST-0019 (NUM-06).
        let again = app.buttons.matching(identifier: "row-draft-José Ortega").firstMatch.frame
        app.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: again.midX, dy: again.midY)).tap()
        XCTAssertTrue(showsText(app, containing: "finalizes José Ortega's estimate as EST-0019"))
    }

    // LIFE-07, LIST-09: a finalized estimate goes at once, with no question; Undo puts its row back.
    func testDeleteAnEstimateWithUndo() {
        let app = launchApp(fixture: "documents")
        let label = "EST-0018, Dana Whitfield, Back deck rebuild, $4,310.00, Open, valid until December 31, 2026"
        XCTAssertTrue(row(app, "EST-0018").hasLabel(label))
        row(app, "EST-0018").press(forDuration: 1.2)
        app.buttons["Delete Estimate"].tap()
        XCTAssertTrue(shows(app, "EST-0018 deleted"))
        XCTAssertFalse(app.staticTexts["Delete EST-0018?"].exists)
        XCTAssertFalse(row(app, "EST-0018").exists)
        app.buttons["Undo"].tap()
        XCTAssertTrue(row(app, "EST-0018").hasLabel(label))
        XCTAssertFalse(app.navigationBars["Estimate"].exists)
    }

    // LIFE-07, LIFE-08
    // LIFE-04, LIFE-08: a discarded new version can't come back while another one is open, and
    // Recently Deleted says why.
    func testRestoreRefusedWhileAnotherVersionIsOpen() {
        let app = launchApp(fixture: "documents")
        row(app, "INV-0042").tap()
        menu(app, "Replace with New Version")
        confirm(app, "Start New Version")
        element(app, "version-discard").tap()
        XCTAssertTrue(element(app, "issued-status").appears())
        menu(app, "Replace with New Version")
        confirm(app, "Start New Version")
        XCTAssertTrue(element(app, "version-banner").appears())
        back(app)
        XCTAssertTrue(documentsBar(app).appears())

        element(app, "settings-button").tap()
        let recentlyDeleted = element(app, "recently-deleted")
        XCTAssertTrue(recentlyDeleted.appears())
        app.swipeUp()
        recentlyDeleted.tap()
        let deleted = app.descendants(matching: .any).matching(NSPredicate(format: "identifier BEGINSWITH 'row-'"))
            .firstMatch
        XCTAssertTrue(deleted.appears())
        deleted.press(forDuration: 1.2)
        app.buttons["Restore"].tap()
        XCTAssertTrue(shows(app, "INV-0042 v2 can't be restored"))
        XCTAssertTrue(
            shows(app, "INV-0042 already has a new version in progress. Keep working on that one, or delete this one."))
        app.buttons["OK"].tap()
        XCTAssertTrue(deleted.exists)
    }

    func testDeleteAnEstimateAndRestoreIt() {
        let app = launchApp(fixture: "documents")
        row(app, "EST-0018").press(forDuration: 1.2)
        app.buttons["Delete Estimate"].tap()
        XCTAssertTrue(shows(app, "EST-0018 deleted"))
        XCTAssertFalse(row(app, "EST-0018").waitForExistence(timeout: 2))

        element(app, "settings-button").tap()
        // The row is last in Settings and can sit under the home indicator; scroll it clear first.
        let recentlyDeleted = element(app, "recently-deleted")
        XCTAssertTrue(recentlyDeleted.appears())
        app.swipeUp()
        recentlyDeleted.tap()
        XCTAssertTrue(
            row(app, "EST-0018").hasLabel(
                "EST-0018, Dana Whitfield, Back deck rebuild, $4,310.00, Open, Deletes in 30 days"))
        row(app, "EST-0018").press(forDuration: 1.2)
        app.buttons["Restore"].tap()
        XCTAssertTrue(shows(app, "Nothing deleted"))
        // Recently deleted, then Settings, are pushed from the list (SET-05). Each Back waits for
        // the screen under it, so a tap is not lost while the menu is still closing.
        back(app)
        XCTAssertTrue(app.navigationBars["Settings"].appears())
        back(app)
        XCTAssertTrue(row(app, "EST-0018").appears())
    }

    /// Deletes EST-0018 and the José Ortega draft from their row menus, then opens Recently Deleted.
    private func openRecentlyDeletedWithTwo(_ app: XCUIApplication) {
        row(app, "EST-0018").press(forDuration: 1.2)
        app.buttons["Delete Estimate"].tap()
        XCTAssertTrue(shows(app, "EST-0018 deleted"))
        row(app, "draft-José Ortega").press(forDuration: 1.2)
        app.buttons["Delete Draft"].tap()
        XCTAssertTrue(row(app, "draft-José Ortega").waitForNonExistence(timeout: 3))
        element(app, "settings-button").tap()
        let recentlyDeleted = element(app, "recently-deleted")
        XCTAssertTrue(recentlyDeleted.appears())
        app.swipeUp()
        recentlyDeleted.tap()
        XCTAssertTrue(row(app, "EST-0018").appears())
    }

    // LIFE-08: a tap opens the sheet with the page, Restore and Delete Now; Restore brings it
    // back with EST-0018 restored and Show, which opens it.
    func testRecentlyDeletedSheetRestoresAndShows() {
        let app = launchApp(fixture: "documents")
        openRecentlyDeletedWithTwo(app)
        XCTAssertTrue(showsText(app, containing: "Tap one to restore it or delete it now."))
        XCTAssertFalse(showsText(app, containing: "only voided. Tap"))
        XCTAssertTrue(
            element(app, "recently-deleted-footer").hasLabel("Finished invoices can't be deleted, only voided."))

        row(app, "EST-0018").tap()
        XCTAssertTrue(element(app, "deleted-heading").hasLabel("EST-0018 · Dana Whitfield"))
        XCTAssertTrue(element(app, "deleted-when").hasLabel("Deleted Dec 12 · Deletes in 30 days"))
        XCTAssertTrue(element(app, "deleted-delete-now").exists)
        element(app, "deleted-restore").tap()
        XCTAssertTrue(shows(app, "EST-0018 restored"))
        XCTAssertFalse(row(app, "EST-0018").waitForExistence(timeout: 1))
        app.buttons["Show"].tap()
        XCTAssertTrue(element(app, "issued-status").hasLabel("Open · Valid until Dec 31, 2026"))
        XCTAssertTrue(showsText(app, containing: "EST-0018 · Dana Whitfield"))
    }

    // LIFE-08: Restore is the swipe right, alone and by a full swipe; the swipe left shows only
    // Delete Now, which asks first, as Delete Now in the sheet does.
    func testRecentlyDeletedSwipesAndDeleteNow() {
        let app = launchApp(fixture: "documents")
        openRecentlyDeletedWithTwo(app)
        let estimate = row(app, "EST-0018")
        estimate.swipeLeft()
        XCTAssertTrue(app.buttons["Delete Now"].appears())
        XCTAssertFalse(app.buttons["Restore"].exists)
        app.buttons["Delete Now"].tap()
        XCTAssertTrue(shows(app, "Delete now?"))
        // iOS shows the question without a Cancel button where a tap outside closes it; here it
        // hangs from the swipe button near the top, so outside is low on the screen.
        if app.buttons["Cancel"].exists {
            app.buttons["Cancel"].tap()
        } else {
            app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.9)).tap()
        }
        XCTAssertFalse(app.staticTexts["Delete now?"].waitForExistence(timeout: 2))
        XCTAssertTrue(estimate.exists)

        // A full swipe right restores with no button to tap.
        estimate.coordinate(withNormalizedOffset: CGVector(dx: 0.05, dy: 0.5)).press(
            forDuration: 0.05, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.98, dy: 0.3)),
            withVelocity: .fast, thenHoldForDuration: 0)
        XCTAssertTrue(shows(app, "EST-0018 restored"))
        XCTAssertTrue(estimate.waitForNonExistence(timeout: 3))

        row(app, "draft-José Ortega").tap()
        XCTAssertTrue(element(app, "deleted-heading").hasLabel("Estimate draft · José Ortega"))
        element(app, "deleted-delete-now").tap()
        XCTAssertTrue(shows(app, "Delete now?"))
        confirm(app, "Delete Now", not: "deleted-delete-now")
        XCTAssertTrue(shows(app, "Nothing deleted"))
    }

    // ERR-05, SEND-04, SEND-05
    func testShareThatCannotBePreparedThenTryAgain() {
        let app = XCUIApplication()
        app.launchArguments = ["-fixture", "documents", "-failFirstShare"]
        app.launch()
        row(app, "INV-0042").tap()
        element(app, "share-button").tap()
        XCTAssertTrue(shows(app, "Couldn't Prepare the PDF"))
        XCTAssertTrue(shows(app, "Nothing was changed. Check that your iPhone has free space, then try again."))
        confirm(app, "Try Again")
        XCTAssertTrue(showsText(app, containing: "INV-0042 Rosa Kettering"))
    }

    // LIFE-11: Paid On… changes the paid day to any day up to today, with Undo.
    func testPaidOnChangesThePaidDayWithUndo() {
        let app = launchApp(fixture: "documents")
        reveal(app, "INV-0041").tap()
        XCTAssertTrue(element(app, "issued-status").hasLabel("Paid · Dec 1, 2026 · Was due Dec 5"))
        menu(app, "Paid On…")
        XCTAssertTrue(app.navigationBars["Paid On"].appears())
        let day = app.buttons.matching(NSPredicate(format: "label CONTAINS %@", "December 5")).firstMatch
        XCTAssertTrue(day.appears(), "December 5 is missing from the calendar")
        // Tomorrow is past today, so the calendar does not offer it.
        let tomorrow = app.buttons.matching(NSPredicate(format: "label CONTAINS %@", "December 13")).firstMatch
        XCTAssertFalse(tomorrow.exists && tomorrow.isEnabled)
        day.tap()
        XCTAssertTrue(shows(app, "Paid date changed"))
        XCTAssertTrue(element(app, "issued-status").hasLabel("Paid · Dec 5, 2026 · Was due Dec 5"))
        app.buttons["Undo"].tap()
        XCTAssertTrue(element(app, "issued-status").hasLabel("Paid · Dec 1, 2026 · Was due Dec 5"))
        // A day before the invoice's own date (November 20) can be chosen too.
        menu(app, "Paid On…")
        app.buttons["Previous Month"].firstMatch.tap()
        let early = app.buttons.matching(NSPredicate(format: "label ENDSWITH %@", "November 13")).firstMatch
        XCTAssertTrue(early.appears(), "November 13 is missing from the calendar")
        early.tap()
        XCTAssertTrue(element(app, "issued-status").hasLabel("Paid · Nov 13, 2026 · Was due Dec 5"))
        // An unpaid invoice has no paid day to change.
        back(app)
        reveal(app, "INV-0042").tap()
        element(app, "more-menu").tap()
        XCTAssertTrue(app.buttons["Print"].appears())
        XCTAssertFalse(app.buttons["Paid On…"].exists)
    }

    // LIFE-02, ERR-05: a finished document whose PDF is not here says so; nothing offers a retry.
    func testFinishedDocumentWithoutItsPDF() {
        let app = XCUIApplication()
        app.launchArguments = ["-fixture", "documents", "-withoutPDFs"]
        app.launch()
        row(app, "INV-0042").tap()
        XCTAssertTrue(element(app, "pdf-missing").hasLabel("This document's PDF isn't on this iPhone yet."))
        XCTAssertFalse(element(app, "document-page").exists)
        XCTAssertFalse(element(app, "share-button").isEnabled)
        XCTAssertFalse(element(app, "toolbar-share").isEnabled)
        XCTAssertTrue(element(app, "mark-paid").isEnabled)
        element(app, "more-menu").tap()
        XCTAssertTrue(app.buttons["Save to Files"].appears())
        XCTAssertFalse(app.buttons["Save to Files"].isEnabled)
        XCTAssertFalse(app.buttons["Print"].isEnabled)
    }

    // SYNC-06: a draft deleted behind the open editor closes it and says so.
    func testEditorClosesWhenItsDraftIsDeleted() {
        let app = XCUIApplication()
        app.launchArguments = ["-fixture", "documents", "-loseDraft"]
        app.launch()
        element(app, "row-draft-José Ortega").tap()
        type(app, "customer-name", " Jr")
        XCTAssertTrue(shows(app, "This draft was deleted."))
        XCTAssertTrue(documentsBar(app).appears())
        XCTAssertFalse(element(app, "row-draft-José Ortega").exists)
    }

    // ERR-06: Try Again makes the store again and the app carries on.
    func testStoreThatDidNotOpenThenTryAgain() {
        let app = XCUIApplication()
        app.launchArguments = ["-fixture", "documents", "-failStoreOpen"]
        app.launch()
        XCTAssertTrue(shows(app, "Couldn't Open Your Documents"))
        element(app, "store-more-menu").tap()
        XCTAssertTrue(app.buttons["Share Diagnostics"].appears())
        app.buttons["Share Diagnostics"].tap()
        XCTAssertTrue(
            app.otherElements["ActivityListView"].appears() || app.navigationBars["UIActivityContentView"].appears())
        app.terminate()
        app.launch()
        element(app, "store-try-again").tap()
        XCTAssertTrue(row(app, "INV-0042").appears())
    }

    /// A new estimate with one line and no customer, on Preview.
    private func previewAnEstimateWithoutACustomer(_ app: XCUIApplication) {
        app.buttons["New"].firstMatch.tap()
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "New Estimate")).firstMatch.tap()
        element(app, "add-line").tap()
        app.buttons["Flat"].tap()
        type(app, "line-description", "Call-out")
        type(app, "line-price", "90")
        closeLineSheet(app)
    }

    private func remindSwitchValue(_ app: XCUIApplication) -> String? {
        element(app, "settings-button").tap()
        let row = element(app, "settings-remind")
        var swipes = 0
        while !(row.exists && row.isHittable), swipes < 6 {
            app.swipeUp(velocity: .slow)
            swipes += 1
        }
        let value = (row.value as? String) ?? (row.switches.firstMatch.value as? String)
        back(app)
        return value
    }

    // SEND-10, SET-03: the third button finalizes and turns the reminder off; the next
    // document with no customer asks nothing.
    func testFinalizeAndDontAskAgain() {
        let app = launchApp(fixture: "empty")
        previewAnEstimateWithoutACustomer(app)
        element(app, "preview-button").tap()
        element(app, "finalize-button").tap()
        XCTAssertTrue(element(app, "name-question").hasLabel("Finalize EST-0001 without a customer?"))
        element(app, "name-stop-asking").tap()
        XCTAssertTrue(element(app, "finalized-card").appears())
        XCTAssertTrue(shows(app, "Won't ask again. Change it in Settings › Documents."))
        XCTAssertFalse(app.buttons["Undo"].exists)
        back(app)
        XCTAssertEqual(remindSwitchValue(app), "0")

        previewAnEstimateWithoutACustomer(app)
        element(app, "preview-button").tap()
        element(app, "finalize-button").tap()
        XCTAssertTrue(shows(app, "Finalize EST-0002?"))
        XCTAssertFalse(element(app, "name-question").exists)
    }

    // SEND-10: the reminder goes off when the button is tapped, even when a later question is
    // cancelled and the document stays a draft.
    func testDontAskAgainHoldsWhenTheDateQuestionIsCancelled() {
        let app = launchApp(fixture: "empty")
        previewAnEstimateWithoutACustomer(app)
        // A valid-until date already past: December 5, a week before the sample's today.
        element(app, "end-date").tap()
        // The calendar opens on the default, in January.
        app.buttons["Previous Month"].firstMatch.tap()
        let day = app.buttons.matching(NSPredicate(format: "label ENDSWITH %@", "December 5")).firstMatch
        XCTAssertTrue(day.appears(), "December 5 is missing from the calendar")
        day.tap()
        if app.buttons["No End Date"].exists {
            app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.08)).tap()
        }
        XCTAssertTrue(element(app, "end-date").label.contains("Dec 5"), element(app, "end-date").label)
        element(app, "preview-button").tap()
        element(app, "finalize-button").tap()
        element(app, "name-stop-asking").tap()
        let keep = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Keep Dec 5")).firstMatch
        XCTAssertTrue(keep.appears(), "the date question did not follow")
        cancelQuestion(app)
        XCTAssertTrue(keep.waitForNonExistence(timeout: 5))
        // Still a draft on Preview, and nothing said about not asking: nothing was finalized.
        XCTAssertTrue(element(app, "provisional-note").exists)
        XCTAssertFalse(element(app, "finalized-card").exists)
        // Asked again, the customer question is gone and the date question comes straight away.
        element(app, "finalize-button").tap()
        XCTAssertTrue(keep.appears())
        XCTAssertFalse(element(app, "name-question").exists)
        cancelQuestion(app)
        back(app)
        back(app)
        XCTAssertEqual(remindSwitchValue(app), "0")
    }
}
