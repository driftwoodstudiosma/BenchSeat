import XCTest

/// Settings and the company profile (Requirements sections 7, 8, 13 and 14, scenario F) on
/// the fixtures dated December 12, 2026.
@MainActor
final class SettingsTests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    private func element(_ app: XCUIApplication, _ identifier: String) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: identifier).firstMatch
    }

    private func shows(_ app: XCUIApplication, _ label: String) -> Bool {
        app.descendants(matching: .any).matching(NSPredicate(format: "label == %@", label)).firstMatch.appears()
    }

    private func showsNow(_ app: XCUIApplication, _ label: String) -> Bool {
        app.descendants(matching: .any).matching(NSPredicate(format: "label == %@", label)).firstMatch.exists
    }

    private func showsText(_ app: XCUIApplication, containing text: String) -> Bool {
        app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS %@", text)).firstMatch.appears()
    }

    /// Waits for an element to mention this, in its label or its value.
    private func reads(_ app: XCUIApplication, _ identifier: String, _ text: String) -> Bool {
        let predicate = NSPredicate(
            format: "identifier == %@ AND (label CONTAINS %@ OR value CONTAINS %@)", identifier, text, text)
        return app.descendants(matching: .any).matching(predicate).firstMatch.appears()
    }

    /// Waits for an element to no longer mention this.
    private func stopsReading(_ app: XCUIApplication, _ identifier: String, _ text: String) -> Bool {
        let target = element(app, identifier)
        let gone = XCTNSPredicateExpectation(
            predicate: NSPredicate(format: "NOT (label CONTAINS %@)", text), object: target)
        return target.appears() && XCTWaiter().wait(for: [gone], timeout: 10) == .completed
    }

    private func type(_ app: XCUIApplication, _ identifier: String, _ text: String, replacing: Bool = false) {
        let field = element(app, identifier)
        XCTAssertTrue(field.appears(), "\(identifier) is missing")
        field.tap()
        if (field.value(forKey: "hasKeyboardFocus") as? Bool) != true { field.tap() }
        if replacing, let old = field.value as? String, !old.isEmpty, old != field.placeholderValue {
            // These fields are right aligned: a tap at the right end puts the cursor after the text.
            field.coordinate(withNormalizedOffset: CGVector(dx: 1, dy: 0.5)).withOffset(CGVector(dx: -1, dy: 0)).tap()
            field.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: old.count))
        }
        if !text.isEmpty { field.typeText(text) }
    }

    private func back(_ app: XCUIApplication) {
        app.navigationBars.firstMatch.buttons.firstMatch.tap()
    }

    private func openSettings(_ app: XCUIApplication, _ row: String? = nil) {
        element(app, "settings-button").tap()
        XCTAssertTrue(app.navigationBars["Settings"].appears())
        if let row { open(app, row) }
    }

    /// Scrolls to a Settings row. Rows below the screen do not exist until they are reached.
    @discardableResult private func reveal(_ app: XCUIApplication, _ row: String) -> XCUIElement {
        let target = element(app, row)
        var swipes = 0
        while !(target.exists && target.isHittable), swipes < 8 {
            app.swipeUp(velocity: .slow)
            swipes += 1
        }
        XCTAssertTrue(target.exists, "\(row) is missing")
        return target
    }

    private func open(_ app: XCUIApplication, _ row: String) {
        reveal(app, row).tap()
    }

    /// The rows exist and run top to bottom in this order.
    private func assertOrder(
        _ app: XCUIApplication, _ rows: [String], file: StaticString = #filePath, line: UInt = #line
    ) {
        var previous: (id: String, y: CGFloat)?
        for row in rows {
            let target = element(app, row)
            XCTAssertTrue(target.appears(), "\(row) is missing", file: file, line: line)
            let y = target.frame.minY
            if let previous {
                XCTAssertGreaterThan(y, previous.y, "\(row) is not below \(previous.id)", file: file, line: line)
            }
            previous = (row, y)
        }
    }

    /// Back to the document list from anywhere in Settings.
    private func closeSettings(_ app: XCUIApplication) {
        var steps = 0
        while !documentsBar(app).exists, steps < 5 {
            back(app)
            steps += 1
        }
        XCTAssertTrue(documentsBar(app).appears())
    }

    /// The company profile over a document closes with Done.
    private func closeProfile(_ app: XCUIApplication) {
        app.navigationBars["Company"].buttons["Done"].tap()
    }

    private func startInvoice(_ app: XCUIApplication, for customer: String) {
        app.buttons["New"].firstMatch.tap()
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "New Invoice")).firstMatch.tap()
        type(app, "customer-name", customer)
        element(app, "keyboard-done").tap()
    }

    private func addMaterials(_ app: XCUIApplication, closing: Bool = true) {
        // A tap while the line sheet is still rising can be lost, and Labor offers Flat too, so
        // the line would quietly stay Labor: tap until Materials is the selected segment.
        let materials = app.buttons["Materials"].firstMatch
        XCTAssertTrue(materials.waitForExistence(timeout: 5))
        var taps = 0
        while !materials.isSelected, taps < 3 {
            materials.tap()
            taps += 1
            let selected = XCTNSPredicateExpectation(
                predicate: NSPredicate(format: "isSelected == true"), object: materials)
            _ = XCTWaiter().wait(for: [selected], timeout: 1)
        }
        XCTAssertTrue(materials.isSelected, "Materials is not selected")
        app.buttons["Flat"].tap()
        type(app, "line-description", "Lumber")
        type(app, "line-price", "500")
        if closing { closeLineSheet(app) }
    }

    // LINE-02: the line sheet's total is the page band's figure, tax included.
    func testLineSheetTotalIncludesTax() {
        let app = launchApp(fixture: "empty")
        openSettings(app, "settings-tax")
        element(app, "tax-switch").switches.firstMatch.tap()
        XCTAssertTrue(element(app, "tax-example").appears())
        setRate(app, "6.625")
        closeSettings(app)

        startInvoice(app, for: "Rosa Kettering")
        element(app, "add-line").tap()
        addMaterials(app, closing: false)
        XCTAssertTrue(app.buttons["Add Another Line"].firstMatch.appears())
        app.buttons["Add Another Line"].firstMatch.tap()
        let total = element(app, "line-document-total")
        XCTAssertTrue(total.hasLabel("Invoice total $533.13"))
        type(app, "line-description", "Trim")
        type(app, "line-price", "100")
        XCTAssertTrue(total.hasLabel("Invoice total $639.75"))
        XCTAssertTrue(element(app, "document-total").hasLabel("Invoice total, $639.75"))
    }

    private func setRate(_ app: XCUIApplication, _ rate: String) {
        type(app, "tax-rate", rate, replacing: true)
        app.buttons["Done"].firstMatch.tap()
    }

    // TAX-02: on with no rate adds no tax and says so; the label stops at 24 characters.
    func testTaxOnWithNoRateAddsNoTax() {
        let app = launchApp(fixture: "empty")
        openSettings(app, "settings-tax")
        element(app, "tax-switch").switches.firstMatch.tap()
        XCTAssertTrue(showsText(app, containing: "Tax is added to documents once a rate is entered."))
        type(app, "tax-label", "State and county sales tax combined")
        XCTAssertEqual((element(app, "tax-label").value as? String)?.count, 24)
        app.buttons["Done"].firstMatch.tap()
        closeSettings(app)

        startInvoice(app, for: "Rosa Kettering")
        element(app, "add-line").tap()
        addMaterials(app)
        XCTAssertTrue(element(app, "document-total").hasLabel("Invoice total, $500.00"))
        XCTAssertFalse(showsNow(app, "Subtotal, $500.00"))
        XCTAssertFalse(
            app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS[c] %@", "sales tax"))
                .firstMatch.exists)
    }

    // TAX-07: the example shows its two lines, taxed or not as the switches say, and reads as one element.
    func testTaxExampleShowsItsLines() {
        let app = launchApp(fixture: "empty")
        openSettings(app, "settings-tax")
        XCTAssertFalse(element(app, "tax-example").exists)
        element(app, "tax-switch").switches.firstMatch.tap()
        XCTAssertTrue(element(app, "tax-example").appears())
        setRate(app, "6.625")
        // Section headers can be drawn in capitals; the words are what is checked.
        let header = app.staticTexts.matching(NSPredicate(format: "label ==[c] %@", "Example with your settings"))
        XCTAssertTrue(header.firstMatch.appears())
        // The footer is below the screen until the form scrolls.
        app.swipeUp()
        XCTAssertTrue(showsText(app, containing: "A made-up job, so you can see how your switches work."))
        XCTAssertTrue(
            element(app, "tax-example").hasLabel(
                "Example, labor not taxed, $280.00; materials taxed, $500.00; total $813.13"))
        element(app, "tax-default-labor").switches.firstMatch.tap()
        XCTAssertTrue(
            element(app, "tax-example").hasLabel(
                "Example, labor taxed, $280.00; materials taxed, $500.00; total $831.68"))
        // Off hides the example with the rate rows.
        element(app, "tax-switch").switches.firstMatch.tap()
        XCTAssertTrue(element(app, "tax-example").waitForNonExistence(timeout: 3))
    }

    // Scenario F: TAX-01 to TAX-05, SET-01
    func testSalesTaxScenario() {
        let app = launchApp(fixture: "empty")
        openSettings(app, "settings-tax")
        XCTAssertFalse(element(app, "tax-rate").exists)
        element(app, "tax-switch").switches.firstMatch.tap()
        XCTAssertTrue(element(app, "tax-example").appears())
        setRate(app, "6.625")
        // TAX-03: Materials only, until the user says otherwise.
        XCTAssertEqual(element(app, "tax-default-materials").switches.firstMatch.value as? String, "1")
        XCTAssertEqual(element(app, "tax-default-labor").switches.firstMatch.value as? String, "0")
        XCTAssertTrue(reads(app, "tax-example", "materials taxed, $500.00"))
        XCTAssertTrue(reads(app, "tax-example", "$813.13"))
        closeSettings(app)

        startInvoice(app, for: "Rosa Kettering")
        element(app, "add-line").tap()
        type(app, "line-description", "Cabinet install")
        type(app, "line-quantity", "3.5")
        type(app, "line-price", "80")
        app.buttons["Add Another Line"].firstMatch.tap()
        addMaterials(app)
        XCTAssertTrue(shows(app, "Subtotal, $780.00"))
        XCTAssertTrue(shows(app, "Sales tax (6.625%) on $500.00, $33.13"))
        XCTAssertTrue(element(app, "document-total").hasLabel("Invoice total, $813.13"))

        element(app, "preview-button").tap()
        element(app, "finalize-button").tap()
        XCTAssertTrue(shows(app, "Finalize INV-0001?"))
        app.buttons.matching(NSPredicate(format: "label == %@ AND identifier != %@", "Finalize", "finalize-button"))
            .firstMatch.tap()
        XCTAssertTrue(
            element(app, "finalized-card").hasLabel("Finalized as INV-0001. Ready to send to Rosa Kettering."))
        back(app)
        XCTAssertTrue(reads(app, "row-INV-0001", "$813.13"))

        startInvoice(app, for: "Dana Whitfield")
        element(app, "add-line").tap()
        addMaterials(app)
        XCTAssertTrue(element(app, "document-total").hasLabel("Invoice total, $533.13"))
        back(app)
        XCTAssertTrue(reads(app, "row-draft-Dana Whitfield", "$533.13"))

        // TAX-05: the draft follows the new rate; the finalized invoice keeps its own.
        openSettings(app, "settings-tax")
        setRate(app, "7")
        closeSettings(app)
        XCTAssertTrue(reads(app, "row-draft-Dana Whitfield", "$535.00"))
        XCTAssertTrue(reads(app, "row-INV-0001", "$813.13"))

        // TAX-01: off removes tax from drafts at once, with nothing to confirm.
        openSettings(app, "settings-tax")
        element(app, "tax-switch").switches.firstMatch.tap()
        closeSettings(app)
        XCTAssertTrue(reads(app, "row-draft-Dana Whitfield", "$500.00"))
        XCTAssertTrue(reads(app, "row-INV-0001", "$813.13"))
        element(app, "row-draft-Dana Whitfield").tap()
        XCTAssertTrue(element(app, "document-total").hasLabel("Invoice total, $500.00"))
        XCTAssertFalse(showsText(app, containing: "Sales tax"))
    }

    // EDIT-06, TD-08: the editor's company header shows the contact line the PDF prints.
    func testEditorHeaderShowsTheContactLine() {
        let app = launchApp(fixture: "documents")
        element(app, "row-draft-José Ortega").tap()
        XCTAssertTrue(reads(app, "company-header", "555-0163"))
    }

    // LIFE-08, TERM-07: Recently Deleted's explanation uses the user's word.
    func testRecentlyDeletedSaysQuotes() {
        let app = launchApp(fixture: "quotes")
        openSettings(app, "recently-deleted")
        XCTAssertTrue(showsText(app, containing: "Deleted drafts and quotes stay here"))
    }

    // TAX-01, TAX-02: turning tax off while a rate is still being typed leaves it off.
    func testTaxOffWhileTypingTheRate() {
        let app = launchApp(fixture: "empty")
        openSettings(app, "settings-tax")
        element(app, "tax-switch").switches.firstMatch.tap()
        type(app, "tax-rate", "7")
        element(app, "tax-switch").switches.firstMatch.tap()
        XCTAssertFalse(element(app, "tax-rate").waitForExistence(timeout: 1))
        back(app)
        XCTAssertTrue(reads(app, "settings-tax", "Off"))
    }

    // TERM-03: switching back describes the finished estimates by their own word and prefix.
    func testSwitchingBackNamesFinishedEstimatesAsTheyAre() {
        let app = launchApp(fixture: "documents")
        openSettings(app, "settings-term")
        element(app, "choice-Quotes").tap()
        XCTAssertTrue(showsText(app, containing: "finished estimates keep EST numbers"))
        app.buttons["Call Them Quotes"].tap()
        element(app, "choice-Estimates").tap()
        XCTAssertTrue(showsText(app, containing: "finished estimates keep EST numbers"))
        XCTAssertFalse(showsText(app, containing: "finished quotes"))
    }

    // MARK: Numbering (NUM-03, NUM-04, NUM-06, NUM-07; scenario G, the part in Settings)

    /// Settings › Numbering, with both rows on screen.
    private func openNumbering(_ app: XCUIApplication) {
        openSettings(app)
        reveal(app, "settings-next-invoice")
        open(app, "settings-next-invoice")
        XCTAssertTrue(element(app, "numbering-row-invoice").appears())
    }

    private func saveNumbering(_ app: XCUIApplication) {
        let save = element(app, "numbering-save")
        XCTAssertTrue(save.isEnabled, "Save is disabled")
        save.tap()
        XCTAssertTrue(element(app, "numbering-save").disappears())
    }

    func testNumbering() {
        let app = launchApp(fixture: "documents")
        openSettings(app)
        reveal(app, "settings-next-invoice")
        XCTAssertTrue(reads(app, "settings-next-invoice", "INV-0043"))
        XCTAssertTrue(reads(app, "settings-next-estimate", "EST-0019"))
        open(app, "settings-next-invoice")
        XCTAssertTrue(reads(app, "numbering-row-invoice", "INV-0043"))
        XCTAssertTrue(reads(app, "numbering-row-estimate", "EST-0019"))

        // A good save: the row shows what was saved, here and on Settings.
        element(app, "numbering-row-invoice").tap()
        XCTAssertTrue(app.navigationBars["Invoice Numbering"].appears())
        XCTAssertTrue(reads(app, "numbering-preview-invoice", "INV-0043"))
        XCTAssertEqual(element(app, "next-invoice").value as? String, "0043")
        XCTAssertFalse(element(app, "numbering-save").isEnabled)
        type(app, "next-invoice", "100", replacing: true)
        XCTAssertTrue(reads(app, "numbering-preview-invoice", "INV-0100"))
        XCTAssertTrue(reads(app, "numbering-note-invoice", "Skips 57 numbers."))
        saveNumbering(app)
        XCTAssertTrue(reads(app, "numbering-row-invoice", "INV-0100"))

        // A used number is turned away and stays in the field; the free one is offered.
        element(app, "numbering-row-invoice").tap()
        type(app, "next-invoice", "42", replacing: true)
        XCTAssertTrue(
            reads(app, "numbering-problem-next-invoice", "INV-0042 is already used. The next free number is 0043."))
        XCTAssertFalse(element(app, "numbering-save").isEnabled)
        XCTAssertEqual(element(app, "next-invoice").value as? String, "42")
        XCTAssertTrue(reads(app, "numbering-preview-invoice", "INV-0100"))
        element(app, "numbering-use-invoice").tap()
        XCTAssertEqual(element(app, "next-invoice").value as? String, "0043")
        saveNumbering(app)
        XCTAssertTrue(reads(app, "numbering-row-invoice", "INV-0043"))

        // Lower than numbers already used, to one that is free: saved, with the note.
        element(app, "numbering-row-invoice").tap()
        type(app, "next-invoice", "12", replacing: true)
        XCTAssertTrue(reads(app, "numbering-note-invoice", "Lower than INV-0042, which keeps its number."))
        saveNumbering(app)
        XCTAssertTrue(reads(app, "numbering-row-invoice", "INV-0012"))
        back(app)
        reveal(app, "settings-next-invoice")
        XCTAssertTrue(reads(app, "settings-next-invoice", "INV-0012"))
    }

    func testNumberingCancelAndBack() {
        let app = launchApp(fixture: "documents")
        openNumbering(app)
        element(app, "numbering-row-invoice").tap()
        // Nothing typed: Cancel closes at once.
        element(app, "numbering-cancel").tap()
        XCTAssertTrue(element(app, "numbering-save").disappears())

        element(app, "numbering-row-invoice").tap()
        type(app, "next-invoice", "100", replacing: true)
        element(app, "numbering-cancel").tap()
        XCTAssertTrue(app.buttons["Keep Editing"].appears() || app.buttons["Discard Changes"].appears())
        // iOS shows the question without its cancel button where a tap outside closes it.
        if app.buttons["Keep Editing"].exists {
            app.buttons["Keep Editing"].tap()
        } else {
            app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.1)).tap()
        }
        XCTAssertEqual(element(app, "next-invoice").value as? String, "100")

        // A value typed back is not a change.
        type(app, "next-invoice", "43", replacing: true)
        XCTAssertFalse(element(app, "numbering-save").isEnabled)
        type(app, "next-invoice", "100", replacing: true)
        element(app, "numbering-cancel").tap()
        app.buttons["Discard Changes"].tap()
        XCTAssertTrue(element(app, "numbering-save").disappears())
        XCTAssertTrue(reads(app, "numbering-row-invoice", "INV-0043"))

        // The screen holds no edits, so Back changes nothing.
        back(app)
        reveal(app, "settings-next-invoice")
        XCTAssertTrue(reads(app, "settings-next-invoice", "INV-0043"))
        XCTAssertTrue(reads(app, "settings-next-estimate", "EST-0019"))
    }

    func testNumberingPrefix() {
        let app = launchApp(fixture: "documents")
        openNumbering(app)
        element(app, "numbering-row-invoice").tap()

        // Capitals as typed; a hyphen and a seventh character never go in.
        type(app, "prefix-invoice", "fa-cturas", replacing: true)
        XCTAssertEqual(element(app, "prefix-invoice").value as? String, "FACTUR")
        XCTAssertTrue(reads(app, "numbering-preview-invoice", "FACTUR-0043"))

        type(app, "prefix-invoice", "est", replacing: true)
        XCTAssertTrue(
            reads(app, "numbering-problem-prefix-invoice", "Invoices need a different prefix from estimates."))
        XCTAssertEqual(element(app, "prefix-invoice").value as? String, "EST")
        XCTAssertFalse(element(app, "numbering-save").isEnabled)
        XCTAssertTrue(reads(app, "numbering-preview-invoice", "INV-0043"))

        // An eighth digit does not go in, and the field says so.
        type(app, "next-invoice", "12345678", replacing: true)
        XCTAssertEqual(element(app, "next-invoice").value as? String, "1234567")
        XCTAssertTrue(reads(app, "numbering-problem-next-invoice", "A number can have up to 7 digits."))
        type(app, "next-invoice", "43", replacing: true)

        type(app, "prefix-invoice", "fac", replacing: true)
        XCTAssertEqual(element(app, "prefix-invoice").value as? String, "FAC")
        XCTAssertTrue(reads(app, "numbering-preview-invoice", "FAC-0043"))
        saveNumbering(app)
        XCTAssertTrue(reads(app, "numbering-row-invoice", "FAC-0043"))
        back(app)
        reveal(app, "settings-next-invoice")
        XCTAssertTrue(reads(app, "settings-next-invoice", "FAC-0043"))
    }

    func testNumberingSaysQuotes() {
        let app = launchApp(fixture: "quotes")
        openNumbering(app)
        XCTAssertTrue(reads(app, "numbering-row-estimate", "QUO-0019"))
        element(app, "numbering-row-estimate").tap()
        XCTAssertTrue(app.navigationBars["Quote Numbering"].appears())
        XCTAssertTrue(shows(app, "Next quote"))
        type(app, "prefix-estimate", "inv", replacing: true)
        XCTAssertTrue(
            reads(app, "numbering-problem-prefix-estimate", "Quotes need a different prefix from invoices."))
        type(app, "prefix-estimate", "quo", replacing: true)
        element(app, "numbering-cancel").tap()
        XCTAssertTrue(element(app, "numbering-save").disappears())

        // Quotes were finalized as EST before the switch, so invoices can never take EST or QUO.
        element(app, "numbering-row-invoice").tap()
        type(app, "prefix-invoice", "quo", replacing: true)
        XCTAssertTrue(reads(app, "numbering-problem-prefix-invoice", "Invoices need a different prefix from quotes."))
        type(app, "prefix-invoice", "est", replacing: true)
        XCTAssertTrue(reads(app, "numbering-problem-prefix-invoice", "Quotes already used EST, so invoices can't."))
    }

    // TERM-02 to TERM-04, TERM-10, TERM-12
    func testEstimateOrQuoteAndLaborOrTime() {
        let app = launchApp(fixture: "documents")
        openSettings(app, "settings-term")
        XCTAssertTrue(reads(app, "choice-Quotes", "QUO-0019 · Quote total"))
        element(app, "choice-Quotes").tap()
        XCTAssertTrue(shows(app, "Call them quotes?"))
        XCTAssertTrue(showsText(app, containing: "will say Quote, numbered from QUO-0019."))
        // iOS shows the question without a Cancel button where a tap outside closes it.
        if app.buttons["Cancel"].exists {
            app.buttons["Cancel"].tap()
        } else {
            app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.9)).tap()
        }
        XCTAssertFalse(app.buttons["Call Them Quotes"].waitForExistence(timeout: 2))
        XCTAssertTrue(element(app, "choice-Estimates").isSelected)

        element(app, "choice-Quotes").tap()
        app.buttons["Call Them Quotes"].tap()
        back(app)
        XCTAssertTrue(reads(app, "settings-term", "Quotes"))
        XCTAssertTrue(shows(app, "Quotes Valid For"))

        open(app, "settings-labor-word")
        XCTAssertTrue(reads(app, "choice-Time", "Time · 6 hr × $85.00"))
        element(app, "choice-Time").tap()
        back(app)
        XCTAssertTrue(reads(app, "settings-labor-word", "Time"))
        reveal(app, "settings-next-estimate")
        XCTAssertTrue(reads(app, "settings-next-estimate", "QUO-0019"))
        closeSettings(app)
        XCTAssertTrue(app.segmentedControls.buttons["Quotes"].appears())
    }

    // SET-03: the choice that is not a number of days first and Custom last, in both lists.
    func testDueAndValidForOrder() {
        let app = launchApp(fixture: "documents")
        openSettings(app, "settings-invoices-due")
        assertOrder(
            app, ["choice-Due on receipt", "choice-7 days", "choice-15 days", "choice-30 days", "choice-Custom"])
        back(app)
        open(app, "settings-valid-for")
        XCTAssertTrue(app.navigationBars["Estimates Valid For"].appears())
        assertOrder(app, ["choice-No end date", "choice-15 days", "choice-30 days", "choice-60 days", "choice-Custom"])
    }

    // SET-03, TERM: Quotes Valid For reads the same way.
    func testQuotesValidForOrder() {
        let app = launchApp(fixture: "quotes")
        openSettings(app, "settings-valid-for")
        XCTAssertTrue(app.navigationBars["Quotes Valid For"].appears())
        assertOrder(app, ["choice-No end date", "choice-15 days", "choice-30 days", "choice-60 days", "choice-Custom"])
    }

    // SET-03, MONEY-03, PDF-01, PDF-02
    func testDocumentDefaults() {
        let app = launchApp(fixture: "documents")
        openSettings(app, "settings-invoices-due")
        element(app, "choice-30 days").tap()
        XCTAssertTrue(element(app, "choice-30 days").isSelected)
        element(app, "choice-Custom").tap()
        type(app, "custom-days", "45", replacing: true)
        app.buttons["Save"].tap()
        XCTAssertTrue(reads(app, "choice-Custom", "45 days"))
        back(app)
        XCTAssertTrue(reads(app, "settings-invoices-due", "45 days"))

        open(app, "settings-valid-for")
        element(app, "choice-No end date").tap()
        back(app)
        XCTAssertTrue(reads(app, "settings-valid-for", "No end date"))

        open(app, "settings-currency")
        XCTAssertTrue(reads(app, "choice-US dollar", "USD · $"))
        app.searchFields.firstMatch.tap()
        app.searchFields.firstMatch.typeText("eur")
        element(app, "choice-Euro").tap()
        XCTAssertTrue(element(app, "choice-Euro").isSelected)
        back(app)
        XCTAssertTrue(reads(app, "settings-currency", "Euro"))

        open(app, "settings-paper")
        element(app, "choice-A4").tap()
        XCTAssertTrue(element(app, "paper-page-a4").isSelected)
        // The pictures choose too.
        element(app, "paper-page-letter").tap()
        XCTAssertTrue(element(app, "choice-US Letter").isSelected)
        element(app, "paper-page-a4").tap()
        XCTAssertTrue(element(app, "choice-A4").isSelected)
        back(app)
        XCTAssertTrue(reads(app, "settings-paper", "A4"))

        // PDF-01: nothing changes until Use is tapped.
        open(app, "settings-template")
        element(app, "template-statement").tap()
        XCTAssertTrue(app.navigationBars["Statement"].appears())
        XCTAssertTrue(element(app, "template-page").appears())
        XCTAssertFalse(showsNow(app, "Pinch to zoom"))
        back(app)
        XCTAssertTrue(element(app, "template-classic").isSelected)
        element(app, "template-statement").tap()
        app.buttons["Use Statement"].tap()
        XCTAssertTrue(element(app, "template-statement").isSelected)
        back(app)
        XCTAssertTrue(reads(app, "settings-template", "Statement"))
    }

    // PROF-05: Remove Logo shows Undo, which puts back the same logo.
    func testRemoveLogoThenUndo() {
        let app = launchApp(fixture: "documents")
        openSettings(app, "settings-profile")
        XCTAssertTrue(app.navigationBars["Company"].appears())
        XCTAssertTrue(reads(app, "company-letterhead", "Your logo, Brindle Falls Woodworks"))
        element(app, "profile-logo-menu").tap()
        app.buttons["Remove Logo"].tap()
        XCTAssertTrue(shows(app, "Logo removed"))
        // Nothing slow before Undo: the message stays about five seconds.
        XCTAssertTrue(app.buttons["Add Logo"].exists)
        app.buttons["Undo"].tap()
        XCTAssertTrue(reads(app, "company-letterhead", "Your logo"))
        XCTAssertTrue(app.buttons["Change Logo"].exists)
    }

    // PROF-05, SET-05: the toast shows over the company sheet opened from a document, and its
    // Undo can be tapped there; the sheet's own controls still take touches while it shows.
    // PROF-07: the sheet has the letterhead and its full page too.
    func testRemoveLogoThenUndoInTheCompanySheet() {
        let app = launchApp(fixture: "documents")
        element(app, "row-draft-José Ortega").tap()
        element(app, "company-header").tap()
        XCTAssertTrue(app.navigationBars["Company"].appears())
        XCTAssertTrue(reads(app, "company-letterhead", "Your logo"))
        element(app, "profile-logo-menu").tap()
        app.buttons["Remove Logo"].tap()
        XCTAssertTrue(shows(app, "Logo removed"))
        XCTAssertTrue(app.buttons["Add Logo"].isHittable)
        XCTAssertTrue(app.buttons["Undo"].isHittable)
        app.buttons["Undo"].tap()
        XCTAssertTrue(reads(app, "company-letterhead", "Your logo"))
        XCTAssertTrue(app.navigationBars["Company"].exists)

        element(app, "company-letterhead").tap()
        XCTAssertTrue(element(app, "company-page").appears())
        app.navigationBars["Preview"].buttons.firstMatch.tap()
        XCTAssertTrue(element(app, "company-letterhead").appears())
        closeProfile(app)
        XCTAssertTrue(reads(app, "company-header", "Brindle Falls Woodworks"))
    }

    // PROF-02: the company phone is shaped as it is typed, digits past a full number are the
    // extension, and an email with no @ shows the same quiet check as the customer's.
    func testCompanyPhoneAndEmailLikeTheCustomers() {
        let app = launchApp(fixture: "documents")
        openSettings(app, "settings-profile")
        type(app, "profile-phone", "515555016312", replacing: true)
        XCTAssertEqual(element(app, "profile-phone").value as? String, "(515) 555-0163 ext. 12")
        XCTAssertTrue(reads(app, "company-letterhead", "(515) 555-0163 ext. 12"))
        XCTAssertFalse(element(app, "profile-email-check").exists)
        type(app, "profile-email", "hello.brindlefalls.example", replacing: true)
        XCTAssertTrue(element(app, "profile-email-check").appears())
        XCTAssertTrue(element(app, "profile-email-check").hasLabel("Check this email"))
        type(app, "profile-email", "hello@brindlefalls.example", replacing: true)
        XCTAssertTrue(element(app, "profile-email-check").waitForNonExistence(timeout: 3))
    }

    // PROF-07: typing shows on the letterhead after the save pause, with no tap, and the full
    // page is the latest invoice with nothing to do on it but go back.
    func testLetterheadAndFullPage() {
        let app = launchApp(fixture: "documents")
        openSettings(app, "settings-profile")
        XCTAssertTrue(reads(app, "company-letterhead", "Lic. 104-2231"))
        XCTAssertFalse(element(app, "company-letterhead").label.contains("Tax ID"))
        XCTAssertTrue(shows(app, "As it prints. Tap for the full page."))
        type(app, "profile-phone", "5155550147", replacing: true)
        XCTAssertTrue(reads(app, "company-letterhead", "(515) 555-0147"))

        element(app, "company-letterhead").tap()
        XCTAssertTrue(app.navigationBars["Preview"].appears())
        XCTAssertTrue(
            element(app, "company-page-note").hasLabel(
                "Your latest invoice, drawn with the details on Company. Finished documents keep their original look."))
        XCTAssertEqual(app.navigationBars["Preview"].buttons.count, 1)
        for action in ["More", "Finalize", "Share", "Print"] {
            XCTAssertFalse(app.buttons[action].exists, "\(action) is offered")
        }
        back(app)
        XCTAssertTrue(app.navigationBars["Company"].appears())
    }

    // PROF-07: with nothing finalized the full page is the sample job under the user's own header.
    func testFullPageFromCompanyWithNoDocuments() {
        let app = launchApp(fixture: "empty")
        openSettings(app, "settings-profile")
        element(app, "company-letterhead").tap()
        XCTAssertTrue(
            element(app, "company-page-note").hasLabel("A sample invoice, drawn with the details on Company."))
    }

    // PROF-02: a number shaped like a Social Security number is pointed out in either row, and
    // nothing else about the group changes.
    func testSocialSecurityNote() {
        let app = launchApp(fixture: "empty")
        openSettings(app, "settings-profile")
        reveal(app, "profile-id-2-number")
        app.swipeUp()
        XCTAssertTrue(shows(app, "Printed under your contact details. Tap a label to change it."))
        let note = element(app, "ssn-note")
        XCTAssertFalse(note.exists)
        type(app, "profile-id-2-number", "000-00-0000")
        XCTAssertTrue(note.hasLabel("This looks like a Social Security number. It prints on every document."))
        XCTAssertTrue(shows(app, "Printed under your contact details. Tap a label to change it."))
        type(app, "profile-id-2-label", "EIN", replacing: true)
        XCTAssertTrue(note.exists)
        type(app, "profile-id-2-number", "12-3456789", replacing: true)
        XCTAssertTrue(note.waitForNonExistence(timeout: 5))
        type(app, "profile-id-1-number", "000000000", replacing: true)
        XCTAssertTrue(note.appears())
    }

    // SET-05: the first row is the business, in its three states, and the gear is as it was.
    func testIdentityRowLeadsSettings() {
        let app = launchApp(fixture: "documents")
        openSettings(app)
        let row = element(app, "settings-profile")
        XCTAssertTrue(reads(app, "settings-profile", "Your logo"))
        XCTAssertTrue(reads(app, "settings-profile", "Brindle Falls Woodworks"))
        XCTAssertTrue(reads(app, "settings-profile", "Logo, address, ID numbers, payment"))
        XCTAssertLessThan(row.frame.maxY, element(app, "settings-template").frame.minY)

        row.tap()
        element(app, "profile-logo-menu").tap()
        app.buttons["Remove Logo"].tap()
        XCTAssertTrue(app.buttons["Add Logo"].appears())
        back(app)
        XCTAssertTrue(stopsReading(app, "settings-profile", "Your logo"))
        XCTAssertTrue(reads(app, "settings-profile", "Brindle Falls Woodworks"))

        row.tap()
        type(app, "profile-name", "", replacing: true)
        back(app)
        XCTAssertTrue(reads(app, "settings-profile", "Add Your Business Name"))
    }

    private func launch(fixture: String, profile: String) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-fixture", fixture, "-profile", profile]
        app.launch()
        return app
    }

    // PROF-02, PROF-05, EDIT-06, SEND-10. With no address, phone or email, removing the name and
    // logo leaves nothing that says who sent it; the website and ID number don't count.
    func testCompanyProfileFromTheEditorAndAtFinalize() {
        let app = launch(fixture: "documents", profile: "noContact")
        element(app, "row-draft-José Ortega").tap()
        XCTAssertTrue(reads(app, "company-header", "Brindle Falls Woodworks"))
        element(app, "company-header").tap()
        XCTAssertTrue(app.navigationBars["Company"].appears())

        element(app, "profile-logo-menu").tap()
        app.buttons["Remove Logo"].tap()
        XCTAssertTrue(app.buttons["Add Logo"].appears())
        XCTAssertTrue(stopsReading(app, "company-letterhead", "Your logo"))

        type(app, "profile-name", "", replacing: true)
        closeProfile(app)
        XCTAssertTrue(reads(app, "company-header", "Add Your Business Name"))

        // SEND-10: the question offers the profile and finalizes nothing.
        element(app, "preview-button").tap()
        element(app, "finalize-button").tap()
        XCTAssertTrue(element(app, "name-question").hasLabel("Finalize EST-0019 without your business details?"))
        XCTAssertTrue(element(app, "name-add").hasLabel("Add Your Business Details"))
        element(app, "name-add").tap()
        XCTAssertTrue(app.navigationBars["Company"].appears())
        type(app, "profile-name", "Brindle Falls Joinery")
        closeProfile(app)
        XCTAssertTrue(app.navigationBars["Preview"].appears())
        XCTAssertTrue(element(app, "finalize-button").exists)
        back(app)
        XCTAssertTrue(reads(app, "company-header", "Brindle Falls Joinery"))
    }

    // SEND-10, EDIT-06: nothing says who sent it and no customer; Add Them First goes to the
    // profile, then to the customer name, and finalizes nothing.
    func testAddThemFirst() {
        let app = launch(fixture: "empty", profile: "noContact")
        app.buttons["New"].firstMatch.tap()
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "New Estimate")).firstMatch.tap()
        element(app, "company-header").tap()
        XCTAssertTrue(app.navigationBars["Company"].appears())
        element(app, "profile-logo-menu").tap()
        app.buttons["Remove Logo"].tap()
        type(app, "profile-name", "", replacing: true)
        closeProfile(app)
        element(app, "add-line").tap()
        app.buttons["Flat"].tap()
        type(app, "line-description", "Call-out")
        type(app, "line-price", "90")
        closeLineSheet(app)

        element(app, "preview-button").tap()
        element(app, "finalize-button").tap()
        XCTAssertTrue(
            element(app, "name-question").hasLabel("Finalize EST-0001 without your business details or a customer?"))
        XCTAssertTrue(element(app, "name-add").hasLabel("Add Them First"))
        element(app, "name-add").tap()
        XCTAssertTrue(app.navigationBars["Company"].appears())
        type(app, "profile-name", "Brindle Falls Woodworks")
        closeProfile(app)
        XCTAssertTrue(app.navigationBars["Estimate"].appears())
        XCTAssertTrue(element(app, "customer-name").hasFocus())
        app.typeText("Rosa Kettering")
        XCTAssertTrue(reads(app, "customer-name", "Rosa Kettering"))
    }

    // SEND-10, EDIT-06: a phone alone says who sent it, so there is no placeholder and no
    // business question; the usual confirmation follows.
    func testPhoneAloneIdentifiesTheSender() {
        let app = launch(fixture: "documents", profile: "phoneOnly")
        element(app, "row-draft-José Ortega").tap()
        XCTAssertTrue(reads(app, "company-header", "(515) 555-0163"))
        XCTAssertTrue(stopsReading(app, "company-header", "Add Your Business Name"))
        element(app, "preview-button").tap()
        element(app, "finalize-button").tap()
        XCTAssertTrue(
            app.descendants(matching: .any).matching(NSPredicate(format: "label == %@", "Finalize EST-0019?"))
                .firstMatch
                .appears())
        XCTAssertFalse(element(app, "name-question").exists)
    }

    // SEND-10, EDIT-06: a website alone doesn't say who you are, so the question still shows.
    func testWebsiteAloneStillAsks() {
        let app = launch(fixture: "documents", profile: "websiteOnly")
        element(app, "row-draft-José Ortega").tap()
        XCTAssertTrue(reads(app, "company-header", "Add Your Business Name"))
        element(app, "preview-button").tap()
        element(app, "finalize-button").tap()
        XCTAssertTrue(element(app, "name-question").hasLabel("Finalize EST-0019 without your business details?"))
    }

    // PROF-02: the name field says a personal name is fine; the others stay Optional.
    func testBusinessNameField() {
        let app = launch(fixture: "documents", profile: "websiteOnly")
        openSettings(app, "settings-profile")
        XCTAssertTrue(app.navigationBars["Company"].appears())
        XCTAssertTrue(app.staticTexts["Business Name"].exists)
        XCTAssertFalse(app.staticTexts["Company Name"].exists)
        XCTAssertEqual(element(app, "profile-name").placeholderValue, "Or your own name")
        XCTAssertEqual(element(app, "profile-email").placeholderValue, "Optional")
    }

    // SET-04, PRIV-05
    func testAbout() {
        let app = launchApp(fixture: "documents")
        openSettings(app)
        reveal(app, "settings-version")
        XCTAssertTrue(reads(app, "settings-version", "2.0 (1)"))
        assertOrder(
            app,
            [
                "settings-privacy", "settings-acknowledgements", "settings-help", "settings-diagnostics",
                "settings-version",
            ])
        // Privacy is one row, and it leaves for the website, so it is not tapped here.
        for (row, title) in [("settings-help", "Help and Support"), ("settings-privacy", "Privacy")] {
            XCTAssertTrue(element(app, row).exists, "\(row) is missing")
            XCTAssertTrue(showsText(app, containing: title), "\(title) is not shown")
        }
        XCTAssertFalse(showsText(app, containing: "Privacy policy"))
        // PRIV-05: no note about Require Face ID under About (owner, December 16).
        XCTAssertFalse(showsText(app, containing: "Require Face ID"))
        // SAMPLE-01: the sample is reached from the empty states only.
        XCTAssertFalse(element(app, "settings-sample").exists)
        XCTAssertFalse(showsText(app, containing: "View Sample Document"))
        open(app, "settings-acknowledgements")
        XCTAssertTrue(showsText(app, containing: "SIL Open Font License"))
        back(app)
        open(app, "settings-diagnostics")
        XCTAssertTrue(showsText(app, containing: "Out Loud Invoicing diagnostics"))
    }

    // PROF-02: the contact fields have their labels above full-width values.
    func testCompanyContactFieldsAreStacked() {
        let app = launchApp(fixture: "documents")
        openSettings(app, "settings-profile")
        for (label, id) in [
            ("Business Name", "profile-name"), ("Address", "profile-address"), ("Phone", "profile-phone"),
            ("Email", "profile-email"), ("Website", "profile-website"),
        ] {
            let field = element(app, id)
            XCTAssertTrue(field.appears(), "\(id) is missing")
            let title = app.staticTexts.matching(NSPredicate(format: "label == %@", label)).firstMatch
            XCTAssertTrue(title.exists, "\(label) is missing")
            XCTAssertLessThanOrEqual(title.frame.maxY, field.frame.minY + 1, "\(label) is not above its field")
            XCTAssertEqual(title.frame.minX, field.frame.minX, accuracy: 6, "\(label) and its value don't line up")
            XCTAssertGreaterThan(field.frame.width, app.windows.firstMatch.frame.width * 0.6, "\(id) is not full width")
        }
    }

    // EDIT-16 on Company: the business's own domain first; an @ hides the bar; Website keeps .com.
    func testCompanyEmailDomainButtons() {
        let app = launchApp(fixture: "documents")
        openSettings(app, "settings-profile")
        type(app, "profile-email", "stairs", replacing: true)
        XCTAssertTrue(element(app, "email-domains").appears(), "no domain buttons over the keyboard")
        let own = element(app, "domain-brindlefalls.example")
        XCTAssertTrue(own.exists)
        XCTAssertLessThan(own.frame.minX, element(app, "domain-gmail.com").frame.minX)
        own.tap()
        XCTAssertEqual(element(app, "profile-email").value as? String, "stairs@brindlefalls.example")
        XCTAssertTrue(element(app, "email-domains").waitForNonExistence(timeout: 3))
        type(app, "profile-website", "")
        XCTAssertFalse(element(app, "email-domains").exists)
        XCTAssertTrue(app.keyboards.buttons[".com"].exists || app.keyboards.keys[".com"].exists, "no .com key")
    }

    // PROF-02, EDIT-05: Apple's suggestions on Company come as the shared bubbles. They need a
    // network connection, so with none the test stops rather than fails.
    func testCompanyAddressSuggestionsCard() throws {
        let app = launchApp(fixture: "documents")
        openSettings(app, "settings-profile")
        type(app, "profile-address", "65 Mill", replacing: true)
        let card = element(app, "address-suggestions")
        try XCTSkipUnless(card.waitForExistence(timeout: 10), "Apple's address search gave no results here")
        // Spoken, with no heading on screen.
        XCTAssertTrue(card.label.hasPrefix("Suggested addresses"), card.label)
        XCTAssertFalse(app.staticTexts["Suggested addresses"].exists)
        element(app, "address-suggestion").tap()
        XCTAssertTrue(card.waitForNonExistence(timeout: 3))
        XCTAssertNotEqual(element(app, "profile-address").value as? String, "65 Mill")
    }

    // TAX-01: an invoice from a finalized estimate says when its tax differs from the estimate's,
    // and one button takes the estimate's.
    func testInvoiceTaxAgainstItsEstimate() {
        let app = launchApp(fixture: "documents")
        openSettings(app, "settings-tax")
        element(app, "tax-switch").switches.firstMatch.tap()
        setRate(app, "7")
        closeSettings(app)

        reveal(app, "row-EST-0017").press(forDuration: 1.2)
        app.buttons["Start Invoice"].tap()
        app.buttons["Start Another Invoice"].tap()
        XCTAssertTrue(
            element(app, "use-source-tax-note").hasLabel(
                "EST-0017 was $820.00 with no tax. This invoice uses Sales tax (7%)."))
        XCTAssertTrue(element(app, "document-total").hasLabel("Invoice total, $841.70"))
        app.buttons["Remove Tax"].tap()
        XCTAssertTrue(element(app, "document-total").hasLabel("Invoice total, $820.00"))
        XCTAssertTrue(element(app, "use-source-tax").disappears())
        // The draft says where its tax came from and still offers the setting's.
        XCTAssertTrue(element(app, "use-current-tax-note").hasLabel("No tax, as on EST-0017."))
        XCTAssertTrue(app.buttons["Add Sales tax (7%)"].exists)
    }

    // TAX-02: Back while the rate still has the cursor keeps the typed rate.
    func testBackFromSalesTaxKeepsTheTypedRate() {
        let app = launchApp(fixture: "empty")
        openSettings(app, "settings-tax")
        element(app, "tax-switch").switches.firstMatch.tap()
        type(app, "tax-rate", "7.25", replacing: true)
        closeSettings(app)
        openSettings(app, "settings-tax")
        XCTAssertEqual(element(app, "tax-rate").value as? String, "7.25%")
    }
}
