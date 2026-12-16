import Foundation
import OutLoudDomain
import OutLoudPersistence
import Testing

@testable import OutLoudServices

@Suite("Document layout")
struct LayoutEngineTests {
    // MARK: Content (PDF-03)

    @Test("A short invoice is one page with its number at the foot")
    func onePage() {
        let model = Samples.pages(Samples.invoice())
        #expect(model.pages.count == 1)
        #expect(model.text(.pageNumber) == ["Page 1 of 1"])
        #expect(model.text(.title) == ["Invoice"])
        #expect(model.text(.metaValue) == ["INV-0042", "Dec 8, 2026", "Dec 18, 2026"])
        #expect(model.text(.metaLabel) == ["Invoice no.", "Date", "Due"])
    }

    @Test("The company block keeps its order and drops empty items")
    func companyBlock() {
        let model = Samples.pages(Samples.invoice())
        #expect(
            model.text(.companyLine) == [
                "65 Millrace Ln, Brindle Falls, IA 51734",
                "(515) 555-0163 | hello@brindlefalls.example | brindlefalls.example",
                "Lic. 104-2231",
            ])
        let bare = Samples.invoice(company: CompanySnapshot(name: "Brindle Falls Woodworks"), logo: nil)
        #expect(Samples.pages(bare).text(.companyLine).isEmpty)
    }

    @Test("Only a customer name and one line prints no empty labels")
    func noEmptyLabels() {
        let input = Samples.invoice(
            lines: [Samples.stairLines[0]], notes: "  \n ", customer: CustomerBlock(name: "Rosa Kettering"), job: "",
            source: nil, company: CompanySnapshot(name: "Brindle Falls Woodworks"), logo: nil)
        for template in TemplateSpec.all {
            let model = Samples.pages(input, template)
            #expect(model.blocks(.jobLabel).isEmpty)
            #expect(model.blocks(.sectionLabel).isEmpty)
            #expect(model.blocks(.customerDetail).isEmpty)
            #expect(model.text(.customerLabel) == ["Billed to"])
        }
        let nobody = Samples.invoice(customer: CustomerBlock(), job: "", source: nil)
        #expect(Samples.pages(nobody).blocks(.customerLabel).isEmpty)
    }

    @Test("Every item of a full invoice prints once")
    func eachItemOnce() {
        let customer = CustomerBlock(
            name: "Rosa Kettering", address: "803 Sorrel Ct", phone: "(515) 555-0147", email: "rosa@kettering.example")
        let texts = Samples.pages(Samples.invoice(customer: customer)).allTexts.joined(separator: "\n")
        for item in [
            "65 Millrace Ln", "INV-0042", "Rosa Kettering", "803 Sorrel Ct", "(515) 555-0147",
            "rosa@kettering.example", "Back stair repair", "Re: EST-0017", "Lic. 104-2231", "Use the side gate.",
        ] {
            #expect(texts.components(separatedBy: item).count == 2, "\(item)")
        }
    }

    @Test("Payment prints before Notes, and only on invoices")
    func paymentThenNotes() {
        #expect(Samples.pages(Samples.invoice()).text(.sectionLabel) == ["Payment", "Notes"])
        #expect(Samples.pages(Samples.estimate()).text(.sectionLabel) == ["Notes"])
    }

    @Test("Due on receipt takes the due date's place")
    func dueOnReceipt() {
        let input = Samples.invoice(due: .onReceipt)
        func count(_ template: TemplateSpec) -> Int {
            Samples.pages(input, template).allTexts.filter { $0.contains("Due on receipt") }.count
        }
        #expect(count(.classic) == 1)
        #expect(count(.compact) == 1)
        #expect(count(.statement) == 2)
        #expect(!Samples.pages(input).text(.metaLabel).contains("Due"))
    }

    @Test("An estimate reads Prepared for, Valid until and Estimate total; a quote reads Quote")
    func estimateWords() {
        let estimate = Samples.pages(Samples.estimate())
        #expect(estimate.text(.customerLabel) == ["Prepared for"])
        #expect(estimate.text(.metaLabel) == ["Estimate no.", "Date", "Valid until"])
        #expect(estimate.text(.bandLabel) == ["Estimate total"])
        let quote = Samples.pages(Samples.estimate(term: .quote))
        #expect(quote.text(.title) == ["Quote"])
        #expect(quote.text(.metaLabel).first == "Quote no.")
        #expect(quote.text(.bandLabel) == ["Quote total"])
        #expect(quote.text(.metaValue).first == "QUO-0019")
    }

    @Test("A draft with no number reads Draft")
    func draftNumber() {
        var input = Samples.estimate()
        input.number = nil
        #expect(Samples.pages(input).text(.metaValue).first == "Draft")
    }

    // MARK: Totals (EDIT-11, PDF-09)

    @Test("With no tax the band holds the only total")
    func noTax() {
        let model = Samples.pages(Samples.invoice())
        #expect(model.blocks(.totalsLabel).isEmpty)
        #expect(model.text(.bandLabel) == ["Amount due"])
        #expect(model.text(.bandTotal) == ["$820.00"])
        #expect(model.allTexts.filter { $0 == "$820.00" }.count == 1)
    }

    @Test("With tax the page shows Subtotal, the tax line and the total")
    func withTax() {
        let model = Samples.pages(Samples.estimate())
        #expect(model.text(.totalsLabel) == ["Subtotal", "Sales tax (6.625%) on $1,400.00"])
        #expect(model.text(.totalsValue) == ["$2,950.00", "$92.75"])
        #expect(model.text(.bandTotal) == ["$3,042.75"])

        let allTaxed = Samples.stairLines.map { line in
            var copy = line
            copy.isTaxable = true
            return copy
        }
        let whole = Samples.pages(Samples.invoice(lines: allTaxed, taxRate: 7))
        #expect(whole.text(.totalsLabel) == ["Subtotal", "Sales tax (7%)"])

        // Tax on with nothing taxable still shows the row, as proof tax was considered (PDF-03).
        let none = Samples.pages(Samples.invoice(taxRate: 7))
        #expect(none.text(.totalsLabel) == ["Subtotal", "Sales tax (7%) on $0.00"])
        #expect(none.text(.totalsValue) == ["$820.00", "$0.00"])
    }

    @Test("The band is Stone with no rule above it")
    func band() throws {
        for template in TemplateSpec.all {
            let model = Samples.pages(Samples.estimate(), template)
            let band = try #require(model.blocks(.bandFill).first)
            guard case .fill(let fill) = band else { return }
            #expect(fill.color == InkColor(hex: 0xECEAE6))
            let lastRow = model.blocks(.rowRule).map(\.frame.maxY).max() ?? 0
            let rulesBetween = model.pages[0].blocks.filter {
                if case .fill(let other) = $0, other.role != .bandFill {
                    return other.frame.minY > lastRow && other.frame.maxY <= fill.frame.minY
                }
                return false
            }
            #expect(rulesBetween.isEmpty)
        }
    }

    @Test("The currency code follows the total when the document is not in the usual currency")
    func currencyCode() {
        var input = Samples.invoice()
        input.showsCurrencyCode = true
        #expect(Samples.pages(input).text(.bandTotal) == ["$820.00 USD"])
    }

    // MARK: Line table (PDF-04, EDIT-07)

    @Test("Classic shows quantity with its unit, the rate, and Flat rate for a flat item")
    func classicColumns() {
        let model = Samples.pages(Samples.estimate())
        #expect(model.text(.tableHeading) == ["Description", "Qty", "Rate", "Amount"])
        #expect(model.text(.lineQuantity(1)) == ["120 sq ft"])
        #expect(model.text(.lineQuantity(2)) == ["2 days"])
        #expect(model.text(.lineRate(1)) == ["$9.50"])
        #expect(model.blocks(.lineQuantity(3)).isEmpty)
        #expect(model.text(.lineRate(3)) == ["Flat rate"])
        #expect(model.text(.lineAmount(3)) == ["$260.00"])
    }

    @Test("Compact puts a detail line under each description")
    func compactDetail() {
        let model = Samples.pages(Samples.invoice(), .compact)
        #expect(model.text(.tableHeading) == ["Description", "Amount"])
        #expect(model.text(.lineDetail(0)) == ["Labor, 6 hr × $85.00"])
        #expect(model.text(.lineDetail(1)) == ["Materials, 4 ea × $62.50"])
        #expect(model.text(.lineDetail(2)) == ["Materials, Flat rate"])
        #expect(model.text(.title) == ["Invoice INV-0042"])

        var company = Samples.company
        company.laborWord = .time
        let timed = Samples.pages(Samples.invoice(company: company), .compact)
        #expect(timed.text(.lineDetail(0)) == ["Time, 6 hr × $85.00"])
    }

    @Test("Quantities drop trailing zeros and are never fractions")
    func quantities() {
        let lines = [
            LineValues(description: "Trim", unit: .hours, quantity: Decimal(string: "1.50"), price: 80),
            LineValues(description: "Caulk", unit: .hours, quantity: Decimal(string: ".25"), price: 80),
        ]
        let model = Samples.pages(Samples.invoice(lines: lines))
        #expect(model.text(.lineQuantity(0)) == ["1.5 hr"])
        #expect(model.text(.lineQuantity(1)) == ["0.25 hr"])
    }

    @Test("A 300-character description wraps beside a large amount without touching it")
    func longDescription() throws {
        let long = String(repeating: "Remove, haul and replace rotted sill plate. ", count: 7)
        #expect(long.count > 300)
        let line = LineValues(description: long, unit: .flat, price: Decimal(string: "12345.67"))
        for template in TemplateSpec.all {
            let model = Samples.pages(Samples.invoice(lines: [line]), template)
            let description = try #require(model.blocks(.lineDescription(0)).first)
            let amount = try #require(model.blocks(.lineAmount(0)).first)
            #expect(model.text(.lineAmount(0)) == ["$12,345.67"])
            #expect(description.frame.minY == amount.frame.minY)
            #expect(description.frame.height > amount.frame.height * 2)
            let others = model.pages[0].blocks.filter {
                switch $0.role {
                case .lineAmount, .lineRate, .lineQuantity: true
                default: false
                }
            }
            for other in others { #expect(description.frame.maxX <= other.frame.minX) }
        }
    }

    @Test("A very large amount widens its column instead of wrapping")
    func largeAmounts() throws {
        let line = LineValues(description: "Site work", unit: .each, quantity: 999, price: Decimal(string: "999999.99"))
        let model = Samples.pages(Samples.invoice(lines: [line]))
        let amount = try #require(model.blocks(.lineAmount(0)).first)
        let rate = try #require(model.blocks(.lineRate(0)).first)
        #expect(amount.frame.height < 16)
        #expect(rate.frame.maxX <= amount.frame.minX)
    }

    // MARK: Pages (PDF-05, PDF-10)

    @Test("A 60-line document continues with headings and Page X of Y on every page", arguments: TemplateSpec.all)
    func sixtyLines(template: TemplateSpec) {
        let model = Samples.pages(Samples.kitchen(60), template)
        #expect(model.pages.count > 1)
        for (index, page) in model.pages.enumerated() {
            #expect(page.texts(.pageNumber).map(\.text) == ["Page \(index + 1) of \(model.pages.count)"])
            // Headings repeat while the table continues, not on a page that holds only the totals.
            let hasLines = page.blocks.contains { if case .lineAmount = $0.role { true } else { false } }
            #expect((page.texts(.tableHeading).first?.text == "Description") == hasLines)
            let continuation = page.texts(.continuation).map(\.text)
            if index == 0 {
                #expect(continuation.isEmpty)
                #expect(!page.texts(.companyName).isEmpty)
            } else {
                #expect(
                    continuation == ["Brindle Falls Woodworks", "Invoice INV-0045 | Kitchen remodel | Dana Whitfield"])
                #expect(page.texts(.companyName).isEmpty)
                #expect(page.blocks.allSatisfy { $0.role != .logo })
            }
        }
        // Short lines are never split: each description is one block.
        for index in 0..<60 { #expect(model.blocks(.lineDescription(index)).count == 1) }
        #expect(model.blocks(.bandTotal).count == 1)
    }

    @Test("Nothing is drawn outside the margins or over the page number", arguments: TemplateSpec.all)
    func insideMargins(template: TemplateSpec) {
        for input in [Samples.kitchen(60), Samples.invoice(paper: .a4), Samples.estimate()] {
            let model = Samples.pages(input, template)
            let style = template.style
            for page in model.pages {
                let footer = page.texts(.pageNumber)[0].frame
                for block in page.blocks {
                    #expect(block.frame.minX >= style.sideMargin - 0.5)
                    #expect(block.frame.maxX <= model.pageSize.width - style.sideMargin + 0.5)
                    #expect(block.frame.minY >= style.topMargin - 0.5)
                    if block.role != .pageNumber { #expect(block.frame.maxY <= footer.minY) }
                }
            }
        }
    }

    @Test("The totals move to the next page together")
    func totalsStayTogether() throws {
        // Find a line count that fills page one so the totals cannot fit under the table.
        var moved = false
        for count in 10...40 {
            let lines = Samples.manyLines(count).map { line in
                var copy = line
                copy.isTaxable = true
                return copy
            }
            let model = Samples.pages(Samples.invoice(lines: lines, taxRate: 7, notes: ""))
            let band = try #require(model.pages.firstIndex { !$0.texts(.bandTotal).isEmpty })
            let subtotal = try #require(model.pages.firstIndex { !$0.texts(.totalsLabel).isEmpty })
            #expect(band == subtotal)
            let lastLine = try #require(
                model.pages.lastIndex { page in
                    page.blocks.contains { if case .lineAmount = $0.role { true } else { false } }
                })
            if band > lastLine {
                moved = true
                // The page the totals land on has no table headings: the table has ended.
                #expect(model.pages[band].texts(.tableHeading).isEmpty)
            }
        }
        #expect(moved)
    }

    @Test("A five-line estimate with the widest logo fits on page one")
    func pageOneShowsTheJob() {
        var lines = Samples.tileLines
        lines.append(LineValues(description: "Seal grout", unit: .flat, price: 90))
        for template in TemplateSpec.all {
            let model = Samples.pages(Samples.estimate(lines: lines, logo: Samples.logo(wide: true)), template)
            #expect(model.pages.count == 1)
            #expect(model.blocks(.logo).first?.frame.height == 36)
            #expect(model.blocks(.logo).first?.frame.width == 108)
        }
    }

    @Test("A line taller than a page is carried over by text lines, losing nothing")
    func oversizedRow() {
        let sentence = "Sister the joist, shim and fasten, then check for level. "
        let huge = String(repeating: sentence, count: 260)
        let line = LineValues(description: huge, unit: .flat, price: 400)
        let model = Samples.pages(Samples.invoice(lines: [line]))
        #expect(model.pages.count > 1)
        let pieces = model.text(.lineDescription(0))
        #expect(pieces.count == model.pages.count || pieces.count == model.pages.count - 1)
        let words = { (text: String) in text.split(whereSeparator: \.isWhitespace).count }
        #expect(pieces.map(words).reduce(0, +) == words(huge))
        #expect(model.blocks(.lineAmount(0)).count == 1)
    }

    @Test("Long notes continue onto another page")
    func longNotes() {
        let notes = String(
            repeating: "Deposit received with thanks. Balance is due when the work is complete. ", count: 150)
        let model = Samples.pages(Samples.invoice(notes: notes))
        #expect(model.pages.count > 1)
        let words = { (text: String) in text.split(whereSeparator: \.isWhitespace).count }
        let printed = model.text(.sectionBody).dropFirst().map(words).reduce(0, +)
        #expect(printed == words(notes))
    }

    // MARK: Templates and preview (PDF-01, SEND-01)

    @Test("Statement shows the total and due date at the top and the same total in the band")
    func statement() {
        let model = Samples.pages(Samples.invoice(), .statement)
        #expect(model.text(.summaryLabel) == ["Amount due"])
        #expect(model.text(.summaryTotal) == ["$820.00"])
        #expect(model.text(.summaryDue) == ["by Dec 18, 2026"])
        #expect(model.text(.bandTotal) == ["$820.00"])
        let estimate = Samples.pages(Samples.estimate(), .statement)
        #expect(estimate.text(.summaryLabel) == ["Estimate total"])
        #expect(estimate.text(.summaryDue) == ["Valid until Jan 7, 2027"])
    }

    @Test("Classic has no fill other than the total band")
    func classicFills() {
        let model = Samples.pages(Samples.invoice())
        let stone = model.pages[0].blocks.filter {
            if case .fill(let fill) = $0 { fill.color == model.fonts.stone } else { false }
        }
        #expect(stone.map(\.role) == [.bandFill])
    }

    @Test("Templates use only ink, gray, the hairline and Stone")
    func colors() {
        let style = DocumentStyle.standard
        let allowed: Set<InkColor> = [style.ink, style.secondary, style.hairline, style.stone]
        for template in TemplateSpec.all {
            for block in Samples.pages(Samples.kitchen(60), template).pages.flatMap(\.blocks) {
                switch block {
                case .text(let text): #expect(allowed.contains(text.style.color))
                case .fill(let fill): #expect(allowed.contains(fill.color))
                case .image: break
                }
            }
        }
    }

    @Test("The preview and the finalized page differ only in the provisional mark", arguments: TemplateSpec.all)
    func provisional(template: TemplateSpec) {
        let preview = Samples.pages(Samples.estimate(provisional: true), template)
        let final = Samples.pages(Samples.estimate(provisional: false), template)
        #expect(preview.text(.provisional) == ["Provisional number"])
        var stripped = preview
        stripped.pages[0].blocks.removeAll { $0.role == .provisional }
        #expect(stripped == final)
    }

    @Test("A4 pages are A4 and switching template keeps the content")
    func paperAndTemplates() {
        let a4 = Samples.pages(Samples.invoice(paper: .a4))
        #expect(a4.pageSize == CGSize(width: 595, height: 842))
        #expect(Samples.pages(Samples.invoice()).pageSize == CGSize(width: 612, height: 792))
        #expect(TemplateSpec.named("statement") == .statement)
        #expect(TemplateSpec.named("from-a-newer-version") == .classic)
    }

    @Test("Layout is repeatable")
    func repeatable() {
        #expect(Samples.pages(Samples.kitchen(60)) == Samples.pages(Samples.kitchen(60)))
    }

    // MARK: Hostile text

    @Test("Emoji, right-to-left names and unbroken words stay on the page", arguments: TemplateSpec.all)
    func hostileText(template: TemplateSpec) {
        let lines = [
            LineValues(description: "Deck boards 🌲🔨 (cedar)", unit: .each, quantity: 40, price: 12),
            LineValues(description: String(repeating: "W", count: 400), unit: .flat, price: 75),
            LineValues(description: "תיקון מדרגות אחוריות", unit: .hours, quantity: 3, price: 85),
            LineValues(description: "", unit: .flat, price: 20),
        ]
        let input = Samples.invoice(
            lines: lines, customer: CustomerBlock(name: "رزا كترينغ", address: "803 Sorrel Ct"),
            company: CompanySnapshot(name: String(repeating: "Brindle Falls Woodworks ", count: 6), website: "http://"))
        let model = Samples.pages(input, template)
        let width = model.pageSize.width
        for block in model.pages.flatMap(\.blocks) {
            #expect(block.frame.minX >= 43.5 && block.frame.maxX <= width - 43.5)
        }
        #expect(model.blocks(.lineAmount(3)).count == 1)
    }

    @Test("PDF-04: unfinished lines print blanks, count as 0, and keep what they have")
    func unfinishedLines() {
        let input = SnapshotTests.unfinished
        let classic = Samples.pages(input)
        #expect(classic.text(.lineAmount(1)).joined().isEmpty)
        #expect(classic.text(.lineAmount(2)).joined().isEmpty)
        #expect(classic.text(.lineAmount(3)).joined().isEmpty)
        #expect(classic.text(.lineAmount(5)) == ["$0.00"])
        #expect(classic.text(.lineQuantity(2)).joined().isEmpty)
        #expect(classic.text(.lineRate(1)).joined().isEmpty)
        // No description: the category word prints in its place.
        #expect(classic.text(.lineDescription(4)) == ["Materials"])
        #expect(input.totals.total.amount == 760)
        let compact = Samples.pages(input, .compact)
        #expect(compact.text(.lineDetail(1)) == ["Labor, 2 hr"])
        #expect(compact.text(.lineDetail(2)) == ["Labor, $85.00 per hr"])
        #expect(compact.text(.lineDetail(3)) == ["Materials"])
    }
}
