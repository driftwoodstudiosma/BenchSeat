import CoreText
import Foundation
import OutLoudDomain
import PDFKit
import Testing
import UIKit

@testable import OutLoudServices

/// Round C of the app-wide edge cases: checks written first, fixed only where they failed.
@Suite("App-wide edge cases on the page")
struct RoundCTests {
    static let otherScripts: LayoutInput = Samples.invoice(
        lines: [
            LineValues(description: "Deck boards 🌲🔨 (cedar)", unit: .each, quantity: 40, price: 12),
            LineValues(description: "后楼梯维修 木材", category: .materials, unit: .each, quantity: 4, price: 62),
            LineValues(description: "إصلاح الدرج الخلفي", unit: .hours, quantity: 3, price: 85),
            LineValues(description: "תיקון מדרגות אחוריות", unit: .hours, quantity: 3, price: 85),
        ],
        customer: CustomerBlock(name: "罗莎 Kettering 🌲 رزا רוזה", address: "803 Sorrel Ct"))

    @Test("E3: emoji, Chinese, Arabic and Hebrew print as characters, never as empty boxes")
    func glyphs() throws {
        // The page draws with Arimo, which has none of these; the system supplies another font
        // per run. A glyph number of 0 is the empty box.
        let font = DocumentFonts.font(bold: false, size: 10, style: .standard)
        for text in ["🌲🔨", "后楼梯维修 木材", "إصلاح الدرج الخلفي", "תיקון מדרגות אחוריות", "罗莎 Kettering 🌲 رزا רוזה"] {
            let line = CTLineCreateWithAttributedString(NSAttributedString(string: text, attributes: [.font: font]))
            let runs = try #require(CTLineGetGlyphRuns(line) as? [CTRun])
            for run in runs {
                var glyphs = [CGGlyph](repeating: 0, count: CTRunGetGlyphCount(run))
                CTRunGetGlyphs(run, CFRange(location: 0, length: 0), &glyphs)
                #expect(!glyphs.contains(0), "\(text) has a missing glyph")
            }
        }
        let data = PDFRendererService().render(Samples.pages(Self.otherScripts))
        let printed = try #require(PDFDocument(data: data)?.string)
        for word in ["后楼梯维修", "木材", "罗莎"] { #expect(printed.contains(word), "\(word) is not in the PDF") }
        // Right-to-left text comes back in either order; its letters are what matters here.
        for letter in "מדרגות" + "الدرج" { #expect(printed.contains(letter), "\(letter) is not in the PDF") }
    }

    @Test(
        "E4: 200 characters with no space break inside the word, in a description and in notes",
        arguments: TemplateSpec.all)
    func unbrokenRuns(template: TemplateSpec) throws {
        let run = String(repeating: "Brindlefalls", count: 17)
        #expect(run.count >= 200)
        let input = Samples.invoice(
            lines: [LineValues(description: run, unit: .flat, price: 75)], notes: run)
        let model = Samples.pages(input, template)
        let width = model.pageSize.width
        for block in model.pages.flatMap(\.blocks) {
            #expect(block.frame.minX >= 43.5 && block.frame.maxX <= width - 43.5)
        }
        // Nothing is lost: every character is on the page, on more than one text line.
        let notes = model.blocks(.sectionBody)
        // Another section prints under the notes; the run is whole among them.
        let printed = model.text(.sectionBody).joined().filter { !$0.isWhitespace }
        let height = notes.map(\.frame.height).reduce(0, +)
        #expect(printed.contains(run))
        #expect(height > 20, "notes are \(height) pt tall")
    }

    @Test(
        "P2: PAID and VOID sit on both pages of a two-page document, on Letter and on A4",
        arguments: [PaperSize.letter, .a4])
    func stampOnTwoPages(paper: PaperSize) throws {
        let input = Samples.invoice(lines: Samples.manyLines(30), paper: paper)
        let model = Samples.pages(input)
        #expect(model.pages.count == 2)
        let stored = PDFRendererService().render(model)
        for (stamp, word) in [(StatusStamp.paid, "PAID"), (.void, "VOID")] {
            let document = try #require(PDFDocument(data: StatusStamper().stamped(stored, with: stamp)))
            #expect(document.pageCount == 2)
            for index in 0..<2 {
                let page = try #require(document.page(at: index))
                #expect(page.bounds(for: .mediaBox).size == model.pageSize)
                #expect(page.string?.contains(word) == true)
                // The word is found inside the page, in from every edge, whatever the paper.
                let selection = try #require(page.selection(for: page.bounds(for: .mediaBox)))
                let found = try #require(
                    selection.selectionsByLine().first { $0.string?.contains(word) == true })
                let box = found.bounds(for: page)
                #expect(box.minX > 36 && box.maxX < model.pageSize.width - 36)
                #expect(box.minY > 36 && box.maxY < model.pageSize.height - 36)
            }
        }
    }

    /// The largest amount, in a currency whose symbol is long.
    static let largestPesos: LayoutInput = {
        let mxn = CurrencyCode(identifier: "MXN")
        let lines = [
            LineValues(description: "Site work", unit: .flat, price: Decimal(string: "999999999.99"))
        ]
        var input = Samples.invoice(lines: lines)
        input.totals = Totals.compute(lines, currency: mxn, taxRate: nil)
        return input
    }()

    @Test("P3: the total band holds MX$999,999,999.99 on one line with nothing cut off", arguments: TemplateSpec.all)
    func largestAmount(template: TemplateSpec) throws {
        let model = Samples.pages(Self.largestPesos, template)
        #expect(model.text(.bandTotal) == ["MX$999,999,999.99"])
        let total = try #require(model.blocks(.bandTotal).first)
        let label = try #require(model.blocks(.bandLabel).first)
        let band = try #require(model.blocks(.bandFill).first)
        #expect(total.frame.minX >= band.frame.minX && total.frame.maxX <= band.frame.maxX)
        #expect(label.frame.maxX <= total.frame.minX)
        #expect(total.frame.height < 40)
        #expect(model.text(.lineAmount(0)) == ["MX$999,999,999.99"])
    }
}
